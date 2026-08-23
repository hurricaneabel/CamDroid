import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import unittest
from receiver_core import LatestFrameSlot, ReceiverConfig


class ReceiverCoreTests(unittest.TestCase):
    def test_url_normalization(self):
        c = ReceiverConfig("192.168.0.5:8554/")
        self.assertEqual(c.normalized_url, "rtsp://192.168.0.5:8554/")
        c.validate()

    def test_invalid_url(self):
        with self.assertRaises(ValueError):
            ReceiverConfig("rtsp://").validate()

    def test_latest_frame_overwrites(self):
        slot = LatestFrameSlot()
        slot.publish("a")
        slot.publish("b")
        seq, frame, _, overwritten = slot.take_if_new(0)
        self.assertEqual(seq, 2)
        self.assertEqual(frame, "b")
        self.assertEqual(overwritten, 1)


if __name__ == "__main__":
    unittest.main()
