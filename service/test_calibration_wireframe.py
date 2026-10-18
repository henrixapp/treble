import unittest
import numpy as np
from service import service_pb2
from service.board_camera import DartCamera
from service.board_manager import BoardManager
from service.server import TrebleServer
from service.utils import darts


class TestCalibrationWireframe(unittest.TestCase):
    def setUp(self):
        # 8 valid corners projected roughly onto a 640x480 canvas
        self.corner_names = [
            "outside1to20", "outside20to5", "outside5to12", "outside12to9",
            "outside9to14", "outside14to11", "outside11to8", "outside8to16"
        ]
        self.corners = []
        center_x, center_y, radius = 320.0, 240.0, 180.0
        for name in self.corner_names:
            p3d = darts.corner_positions[name]
            # p3d is [sin(a), cos(a), 0]
            # Map to image coordinates
            img_x = center_x + p3d[0] * radius
            img_y = center_y + p3d[1] * radius
            self.corners.append(
                service_pb2.Corner(
                    name=name,
                    image_coord=service_pb2.Coordinate(x=float(img_x), y=float(img_y))
                )
            )

    def test_fewer_than_6_corners_is_invalid(self):
        few_corners = self.corners[:4]
        res = DartCamera.estimate_wireframe_standalone(few_corners)
        self.assertFalse(res.valid)
        self.assertIn("at least 6 corners", res.error_message)

    def test_valid_corners_generates_wireframe(self):
        res = DartCamera.estimate_wireframe_standalone(self.corners)
        self.assertTrue(res.valid, f"Failed with: {res.error_message}")
        self.assertEqual(len(res.radial_lines), 10)
        self.assertEqual(len(res.outer_ring), 64)
        self.assertEqual(len(res.treble_outer_ring), 64)
        self.assertEqual(len(res.treble_inner_ring), 64)

        # Treble ring should be inside outer ring
        outer_first = res.outer_ring[0]
        treble_out_first = res.treble_outer_ring[0]
        treble_in_first = res.treble_inner_ring[0]

        dist_outer = np.hypot(outer_first.x - 320, outer_first.y - 240)
        dist_treble_out = np.hypot(treble_out_first.x - 320, treble_out_first.y - 240)
        dist_treble_in = np.hypot(treble_in_first.x - 320, treble_in_first.y - 240)

        self.assertGreater(dist_outer, dist_treble_out)
        self.assertGreater(dist_treble_out, dist_treble_in)

    def test_server_endpoint(self):
        class DummyBM:
            def get_calibration_wireframe(self, config):
                return DartCamera.estimate_wireframe_standalone(config.corners)

        server = TrebleServer(DummyBM())
        cfg = service_pb2.CameraConfig(cam_id="test-cam", corners=self.corners)
        wireframe = server.GetCalibrationWireframe(cfg, None)
        self.assertTrue(wireframe.valid)
        self.assertEqual(len(wireframe.radial_lines), 10)


if __name__ == "__main__":
    unittest.main()
