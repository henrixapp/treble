import time
import unittest
import urllib.request
import numpy as np
import cv2
from unittest.mock import MagicMock

from service.mjpeg_server import start_mjpeg_server


class TestMJPEGServer(unittest.TestCase):
    def setUp(self):
        self.mock_board_manager = MagicMock()
        mock_cam = MagicMock()
        # Create a small 100x100 dummy image
        img = np.zeros((100, 100, 3), dtype=np.uint8)
        img[20:80, 20:80] = [0, 255, 0]
        mock_cam.data = {"frame": img}
        self.mock_board_manager.cameras = {"0": mock_cam}
        
        # Dummy hit zoom image
        _, enc = cv2.imencode(".jpg", img)
        self.mock_board_manager.latest_hit_zoom = enc.tobytes()

        self.port = 18082
        self.server = start_mjpeg_server(
            self.mock_board_manager, host="127.0.0.1", port=self.port
        )
        time.sleep(0.1)

    def tearDown(self):
        self.server.shutdown()
        self.server.server_close()

    def test_snapshot_endpoint(self):
        url = f"http://127.0.0.1:{self.port}/snapshot?cam_id=0"
        with urllib.request.urlopen(url, timeout=2.0) as resp:
            self.assertEqual(resp.status, 200)
            self.assertEqual(resp.headers.get("Content-Type"), "image/jpeg")
            data = resp.read()
            self.assertTrue(len(data) > 0)
            self.assertTrue(data.startswith(b"\xff\xd8"))  # JPEG SOI marker

    def test_hit_zoom_endpoint(self):
        url = f"http://127.0.0.1:{self.port}/hit_zoom"
        with urllib.request.urlopen(url, timeout=2.0) as resp:
            self.assertEqual(resp.status, 200)
            self.assertEqual(resp.headers.get("Content-Type"), "image/jpeg")
            data = resp.read()
            self.assertEqual(data, self.mock_board_manager.latest_hit_zoom)

    def test_stream_boundary(self):
        url = f"http://127.0.0.1:{self.port}/stream?cam_id=0"
        req = urllib.request.Request(url)
        with urllib.request.urlopen(req, timeout=2.0) as resp:
            self.assertEqual(resp.status, 200)
            self.assertIn("multipart/x-mixed-replace", resp.headers.get("Content-Type"))
            chunk = resp.read(256)
            self.assertIn(b"--frame", chunk)


if __name__ == "__main__":
    unittest.main()
