from __future__ import annotations

import argparse
import math
import socket
import struct
import time

from audio_bridge import DEFAULT_HOST, DEFAULT_PORT, decode_packet


def pcm_rms_dbfs(payload: bytes) -> float:
    if len(payload) < 2:
        return -120.0
    count = len(payload) // 2
    samples = struct.unpack("<" + "h" * count, payload[: count * 2])
    if not samples:
        return -120.0
    mean_square = sum(float(v) * float(v) for v in samples) / len(samples)
    if mean_square <= 0.0:
        return -120.0
    rms = math.sqrt(mean_square) / 32768.0
    return max(-120.0, 20.0 * math.log10(max(rms, 1e-6)))


def main() -> int:
    parser = argparse.ArgumentParser(description="Probe local do bridge de áudio do CamDroid")
    parser.add_argument("--host", default=DEFAULT_HOST)
    parser.add_argument("--port", type=int, default=DEFAULT_PORT)
    args = parser.parse_args()

    sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    sock.bind((args.host, args.port))
    sock.settimeout(0.25)

    print(f"CamDroid Audio Probe ouvindo UDP {args.host}:{args.port}")
    print("No receiver, deixe 'Enviar OBS' ligado. Ctrl+C para sair.\n")

    packets = 0
    frames = 0
    bytes_pcm = 0
    gaps = 0
    bad = 0
    window_packets = 0
    window_frames = 0
    window_bytes = 0
    last_sequence = None
    last_db = -120.0
    last_format = "-"
    started = time.monotonic()
    report_at = started

    try:
        while True:
            try:
                data, _addr = sock.recvfrom(65535)
            except socket.timeout:
                data = None
            if data:
                try:
                    packet = decode_packet(data)
                    packets += 1
                    frames += packet.frame_count
                    bytes_pcm += len(packet.payload)
                    window_packets += 1
                    window_frames += packet.frame_count
                    window_bytes += len(packet.payload)
                    if last_sequence is not None:
                        expected = (last_sequence + 1) & 0xFFFFFFFF
                        if packet.sequence != expected:
                            gaps += (packet.sequence - expected) & 0xFFFFFFFF
                    last_sequence = packet.sequence
                    last_db = pcm_rms_dbfs(packet.payload)
                    ts = "PTS" if packet.media_timestamp else "MONO"
                    last_format = f"{packet.sample_rate} Hz · {packet.channels} ch · s16le · ts={ts}"
                except Exception:
                    bad += 1

            now = time.monotonic()
            if now - report_at >= 1.0:
                elapsed = max(0.001, now - report_at)
                fps = window_frames / elapsed
                pps = window_packets / elapsed
                kbps = (window_bytes * 8.0 / 1000.0) / elapsed
                print(
                    f"OK · {last_format} · áudio {fps:,.0f} frames/s · "
                    f"{pps:.1f} pkt/s · PCM {kbps:.0f} kb/s · "
                    f"RMS {last_db:.1f} dBFS · gaps {gaps} · inválidos {bad}"
                )
                window_packets = 0
                window_frames = 0
                window_bytes = 0
                report_at = now
    except KeyboardInterrupt:
        pass
    finally:
        sock.close()

    print(f"\nFim: pacotes={packets}, frames={frames}, gaps={gaps}, inválidos={bad}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
