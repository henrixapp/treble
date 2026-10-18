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

    def test_rotate_corner_labels_shifts_both_rings_in_lockstep(self):
        all_corners = []
        for i, name in enumerate(darts.OUTSIDE_CORNER_NAMES):
            all_corners.append(
                service_pb2.Corner(
                    name=name,
                    image_coord=service_pb2.Coordinate(x=float(100 + i), y=float(200 + i)),
                )
            )
        for i, name in enumerate(darts.TREBLE_CORNER_NAMES):
            all_corners.append(
                service_pb2.Corner(
                    name=name,
                    image_coord=service_pb2.Coordinate(x=float(300 + i), y=float(400 + i)),
                )
            )

        rotated_cw = darts.rotate_corner_labels(all_corners, steps=1)
        by_name = {c.name: c.image_coord for c in rotated_cw}
        self.assertEqual(by_name["outside1to20"].x, 101.0)
        self.assertEqual(by_name["treble1to20"].x, 301.0)

        rotated_back = darts.rotate_corner_labels(rotated_cw, steps=-1)
        by_name_back = {c.name: c.image_coord for c in rotated_back}
        self.assertEqual(by_name_back["outside1to20"].x, 100.0)
        self.assertEqual(by_name_back["treble1to20"].x, 300.0)

    def test_auto_detect_corners_on_cam_png_and_constrained_calibration(self):
        import os
        import cv2
        from service.calibration_detector import auto_detect_corners

        cam_path = os.path.join(
            os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "cam.png"
        )
        if not os.path.exists(cam_path):
            self.skipTest("cam.png not found")

        frame = cv2.imread(cam_path)
        self.assertIsNotNone(frame)
        h, w = frame.shape[:2]

        detected = auto_detect_corners(frame)
        self.assertEqual(len(detected), 40)

        names = {c.name for c in detected}
        for name in darts.ALL_CORNER_NAMES:
            self.assertIn(name, names)

        by_name = {c.name: c.image_coord for c in detected}
        # Sector 20 is at the top of cam.png (smaller y than Sector 3 at the bottom)
        self.assertLess(by_name["outside1to20"].y, by_name["outside19to3"].y)
        self.assertLess(by_name["outside20to5"].y, by_name["outside3to17"].y)
        # outside1to20 is to the right of outside20to5
        self.assertGreater(by_name["outside1to20"].x, by_name["outside20to5"].x)

        ok, mtx, dist, rvec, tvec = darts.solve_constrained_planar_calibration(
            detected, width=w, height=h
        )
        self.assertTrue(ok)
        self.assertAlmostEqual(float(mtx[0, 2]), w / 2.0, places=3)
        self.assertAlmostEqual(float(mtx[1, 2]), h / 2.0, places=3)
        self.assertAlmostEqual(float(mtx[0, 0]), float(mtx[1, 1]), places=3)

        wf = DartCamera.estimate_wireframe_standalone(detected, width=w, height=h)
        self.assertTrue(wf.valid)
        self.assertEqual(len(wf.radial_lines), 10)

    def test_auto_detect_corners_server_endpoint(self):
        class DummyBM:
            cameras = {"cam-1": object()}

            def auto_detect_corners(self, cam_id):
                return service_pb2.CameraConfig(cam_id=cam_id, corners=self.corners_out)

        bm = DummyBM()
        bm.corners_out = self.corners
        server = TrebleServer(bm)
        res = server.AutoDetectCorners(
            service_pb2.CameraImageRequest(cam_id="cam-1"), None
        )
        self.assertEqual(res.cam_id, "cam-1")
        self.assertEqual(len(res.corners), len(self.corners))


if __name__ == "__main__":
    unittest.main()

