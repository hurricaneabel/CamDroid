import socket
import sys
import time
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from audio_bridge import (
    AudioBridgePacket,
    ObsAudioBridge,
    PCM_CHANNELS,
    PCM_SAMPLE_RATE,
    decode_packet,
    encode_packet,
)


class AudioBridgeTests(unittest.TestCase):
    def test_packet_roundtrip(self):
        frames = 8
        pcm = bytes(range(frames * PCM_CHANNELS * 2))
        source = AudioBridgePacket(
            sequence=123,
            timestamp_ns=987654321,
            sample_rate=PCM_SAMPLE_RATE,
            channels=PCM_CHANNELS,
            frame_count=frames,
            payload=pcm,
            media_timestamp=True,
        )
        decoded = decode_packet(encode_packet(source))
        self.assertEqual(decoded.sequence, 123)
        self.assertEqual(decoded.timestamp_ns, 987654321)
        self.assertEqual(decoded.sample_rate, PCM_SAMPLE_RATE)
        self.assertEqual(decoded.channels, PCM_CHANNELS)
        self.assertEqual(decoded.frame_count, frames)
        self.assertEqual(decoded.payload, pcm)
        self.assertTrue(decoded.media_timestamp)

    def test_rejects_wrong_pcm_size(self):
        with self.assertRaises(ValueError):
            encode_packet(
                AudioBridgePacket(
                    sequence=0,
                    timestamp_ns=0,
                    sample_rate=48000,
                    channels=2,
                    frame_count=10,
                    payload=b"too short",
                )
            )

    def test_udp_loopback(self):
        receiver = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        receiver.bind(("127.0.0.1", 0))
        receiver.settimeout(1.0)
        port = receiver.getsockname()[1]

        bridge = ObsAudioBridge(port=port)
        bridge.set_enabled(True)
        frames = 16
        pcm = b"\x01\x00\x02\x00" * frames
        try:
            ok = bridge.submit_pcm(
                pcm,
                frame_count=frames,
                timestamp_ns=time.monotonic_ns(),
                media_timestamp=False,
            )
            self.assertTrue(ok)
            datagram, _addr = receiver.recvfrom(65535)
            packet = decode_packet(datagram)
            self.assertEqual(packet.sequence, 0)
            self.assertEqual(packet.frame_count, frames)
            self.assertEqual(packet.payload, pcm)
            self.assertEqual(bridge.stats.packets_sent, 1)
            self.assertEqual(bridge.stats.frames_sent, frames)
        finally:
            bridge.close()
            receiver.close()


if __name__ == "__main__":
    unittest.main()
