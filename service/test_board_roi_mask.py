import unittest
import numpy as np
import cv2
from unittest.mock import MagicMock

try:
    from service import service_pb2, settings
    from service.board_camera import DartCamera
except ImportError:
    import service_pb2
    import settings
    from board_camera import DartCamera


class TestBoardRoiMask(unittest.TestCase):
    def setUp(self):
        self.logger = MagicMock()

    def create_mock_camera(self, slot_id="0"):
        # Instantiate DartCamera without calling cv2.VideoCapture real stream
        cam = DartCamera.__new__(DartCamera)
        cam.slot_id = str(slot_id)
        cam.cam_id = str(slot_id)
        cam.v4l2_device = slot_id
        cam.logger = self.logger
        cam.stream = None
        cam.grabbed = False
        cam.h = 480
        cam.w = 640
        cam.data = {
            "frame_delta": np.zeros((cam.h, cam.w), dtype=np.uint8),
            "frame": None,
            "motion_detected": False,
            "ref_frame_float": None,
            "total_pixels": cam.h * cam.w,
        }
        cam.safe_slot = str(slot_id)
        cam.camera_matrix = None
        cam.dist_coeffs = None
        cam.tvec = None
        cam.rvec = None
        cam.current_dart_line = None
        cam.line_finder = MagicMock()
        cam.line_finder.find_line.return_value = MagicMock(
            failed=True, inlier_ratio=0.0, confidence=0.0, details={}
        )
        cam.configured = False
        cam.camera_config = None
        cam.roi_mask = None
        cam.worker = None
        cam._lock = None
        cam._projected_wires = []
        return cam

    def test_uncalibrated_camera_roi_mask_is_none(self):
        cam = self.create_mock_camera()
        cam._update_roi_mask()
        self.assertIsNone(cam.roi_mask)

        dummy_frame = np.ones((cam.h, cam.w, 3), dtype=np.uint8) * 128
        masked_frame = cam._get_masked_frame(dummy_frame)
        np.testing.assert_array_equal(masked_frame, dummy_frame)

    def test_fewer_than_3_corners_roi_mask_is_none(self):
        cam = self.create_mock_camera()
        corners = [
            service_pb2.Corner(name="outside20to1", image_coord=service_pb2.Coordinate(x=100, y=100)),
            service_pb2.Corner(name="outside1to18", image_coord=service_pb2.Coordinate(x=200, y=100)),
        ]
        cam.camera_config = service_pb2.CameraConfig(cam_id=cam.cam_id, corners=corners)
        cam._update_roi_mask()
        self.assertIsNone(cam.roi_mask)

    def test_calibrated_camera_roi_mask_generation(self):
        cam = self.create_mock_camera()
        corners = [
            service_pb2.Corner(name="c1", image_coord=service_pb2.Coordinate(x=200, y=150)),
            service_pb2.Corner(name="c2", image_coord=service_pb2.Coordinate(x=400, y=150)),
            service_pb2.Corner(name="c3", image_coord=service_pb2.Coordinate(x=400, y=350)),
            service_pb2.Corner(name="c4", image_coord=service_pb2.Coordinate(x=200, y=350)),
        ]
        cam.camera_config = service_pb2.CameraConfig(cam_id=cam.cam_id, corners=corners)
        cam._update_roi_mask()

        self.assertIsNotNone(cam.roi_mask)
        self.assertEqual(cam.roi_mask.shape, (cam.h, cam.w))

        # Center of polygon (300, 250) must be 255 (white)
        self.assertEqual(cam.roi_mask[250, 300], 255)
        # Point far outside polygon (10, 10) must be 0 (black)
        self.assertEqual(cam.roi_mask[10, 10], 0)

    def test_roi_mask_buffer_expansion(self):
        cam = self.create_mock_camera()
        corners = [
            service_pb2.Corner(name="c1", image_coord=service_pb2.Coordinate(x=200, y=150)),
            service_pb2.Corner(name="c2", image_coord=service_pb2.Coordinate(x=400, y=150)),
            service_pb2.Corner(name="c3", image_coord=service_pb2.Coordinate(x=400, y=350)),
            service_pb2.Corner(name="c4", image_coord=service_pb2.Coordinate(x=200, y=350)),
        ]
        cam.camera_config = service_pb2.CameraConfig(cam_id=cam.cam_id, corners=corners)

        # Point (175, 150) is 25px outside the polygon boundary (x=200).
        # With default buffer (40px), it should be covered (255).
        cam._update_roi_mask()
        self.assertEqual(cam.roi_mask[150, 175], 255)


if __name__ == "__main__":
    unittest.main()
