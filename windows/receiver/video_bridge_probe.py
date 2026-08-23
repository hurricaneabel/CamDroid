from __future__ import annotations

import struct
import time
from multiprocessing import shared_memory

from video_bridge import (
    GLOBAL_HEADER_SIZE,
    MAGIC,
    MAX_PAYLOAD,
    PIXEL_FORMAT_I420,
    SHM_NAME,
    SLOT_COUNT,
    SLOT_HEADER_SIZE,
    VERSION,
)

_GLOBAL = struct.Struct("<4sIIIIIIIQQQII")
_SLOT = struct.Struct("<QQQIIIIIIIIQ")


def slot_offset(slot: int) -> int:
    return GLOBAL_HEADER_SIZE + slot * (SLOT_HEADER_SIZE + MAX_PAYLOAD)


def wait_mapping():
    while True:
        try:
            return shared_memory.SharedMemory(name=SHM_NAME, create=False)
        except FileNotFoundError:
            print(f"Aguardando CamDroid receiver criar shm:{SHM_NAME}...", end="\r", flush=True)
            time.sleep(0.5)


def main() -> int:
    print(f"CamDroid Video Probe aguardando shm:{SHM_NAME}")
    print("Abra o receiver e conecte ao celular. Ctrl+C para sair.\n")
    shm = wait_mapping()
    try:
        buf = shm.buf
        last_seq = 0
        torn = 0
        invalid = 0
        last_w = last_h = 0
        last_ts = 0

        # FPS is intentionally measured over the most recent print window.
        # The previous probe divided all received frames by the time since the
        # probe was launched, which included the period before the camera was
        # started and made a real 60 FPS stream appear as 5/10/20 FPS for a long time.
        last_print = time.monotonic()
        last_pub = 0
        last_packets = 0
        last_submitted = 0
        last_observed_frames = 0
        observed_frames = 0
        last_frame_wall = 0.0

        while True:
            (
                magic,
                version,
                hsize,
                slots,
                shsize,
                max_payload,
                latest_slot,
                packets_seen,
                latest_seq,
                pub,
                drop,
                _pid,
                submitted,
            ) = _GLOBAL.unpack_from(buf, 0)

            if (
                magic != MAGIC
                or version != VERSION
                or hsize != GLOBAL_HEADER_SIZE
                or slots != SLOT_COUNT
                or shsize != SLOT_HEADER_SIZE
            ):
                invalid += 1
                time.sleep(0.05)
                continue

            if latest_seq and latest_seq != last_seq and latest_slot < SLOT_COUNT:
                off = slot_offset(latest_slot)
                token1 = struct.unpack_from("<Q", buf, off)[0]
                if token1 and (token1 & 1) == 0:
                    values = _SLOT.unpack_from(buf, off)
                    (
                        token_begin,
                        seq,
                        ts,
                        width,
                        height,
                        fmt,
                        payload_bytes,
                        sy,
                        su,
                        sv,
                        _res,
                        token_end,
                    ) = values
                    token2 = struct.unpack_from("<Q", buf, off)[0]
                    expected = width * height + 2 * (((width + 1) // 2) * ((height + 1) // 2))
                    if token_begin != token_end or token1 != token2 or token1 != token_begin:
                        torn += 1
                    elif (
                        seq != latest_seq
                        or fmt != PIXEL_FORMAT_I420
                        or payload_bytes != expected
                        or payload_bytes > max_payload
                    ):
                        invalid += 1
                    else:
                        last_seq = seq
                        last_w, last_h, last_ts = width, height, ts
                        observed_frames += 1
                        last_frame_wall = time.monotonic()

            now = time.monotonic()
            elapsed = now - last_print
            if elapsed >= 1.0:
                packet_delta = (int(packets_seen) - int(last_packets)) & 0xFFFFFFFF
                submitted_delta = (int(submitted) - int(last_submitted)) & 0xFFFFFFFF
                pub_delta = max(0, int(pub) - int(last_pub))
                observed_delta = max(0, observed_frames - last_observed_frames)
                packet_fps = packet_delta / elapsed if elapsed > 0 else 0.0
                decode_fps = submitted_delta / elapsed if elapsed > 0 else 0.0
                publish_fps = pub_delta / elapsed if elapsed > 0 else 0.0
                probe_fps = observed_delta / elapsed if elapsed > 0 else 0.0
                stalled = bool(last_frame_wall and (now - last_frame_wall) > 1.5)
                if stalled:
                    if packet_fps < 0.5:
                        state = "PAUSA RTSP"
                    elif decode_fps < 0.5:
                        state = "PAUSA DECODE"
                    elif publish_fps < 0.5:
                        state = "PAUSA BRIDGE"
                    else:
                        state = "SEM LEITURA"
                else:
                    state = "OK"

                print(
                    f"{state} · {last_w or '-'}x{last_h or '-'} · "
                    f"pkt {packet_fps:5.1f}/s · decode {decode_fps:5.1f} FPS · "
                    f"shm {publish_fps:5.1f} FPS · leitura {probe_fps:5.1f} FPS · "
                    f"seq {last_seq} · drops {drop} · torn {torn} · inválidos {invalid}"
                )

                last_packets = int(packets_seen)
                last_submitted = int(submitted)
                last_pub = int(pub)
                last_observed_frames = observed_frames
                last_print = now
    except KeyboardInterrupt:
        print("\nProbe encerrado.")
    finally:
        shm.close()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
