import unittest
import numpy as np
import cv2
from service.utils.geometry import (
    points_to_line,
    reprojection_error_2d,
    compute_3d_line_robust,
)


class TestGeometryRobust(unittest.TestCase):
    def setUp(self):
        # 3D line from P1 to P2
        self.p1_3d = np.array([0.0, 0.0, 0.0])
        self.p2_3d = np.array([0.1, 0.2, 0.5])

        # Define 3 camera projection matrices with focal length 1000 and principal point (640, 360)
        K = np.array([[1000.0, 0.0, 640.0], [0.0, 1000.0, 360.0], [0.0, 0.0, 1.0]])

        # Cam 0 (offset in X, depth Z = 2.0)
        rvec0 = np.array([0.0, 0.1, 0.0])
        tvec0 = np.array([-0.2, 0.0, 2.0])
        R0, _ = cv2.Rodrigues(rvec0)
        self.P0 = K @ np.hstack((R0, tvec0.reshape(3, 1)))

        # Cam 1 (offset in Y, depth Z = 2.0)
        rvec1 = np.array([0.1, 0.0, 0.0])
        tvec1 = np.array([0.0, -0.2, 2.0])
        R1, _ = cv2.Rodrigues(rvec1)
        self.P1 = K @ np.hstack((R1, tvec1.reshape(3, 1)))

        # Cam 2 (offset in X & Y, depth Z = 2.0)
        rvec2 = np.array([-0.1, -0.1, 0.0])
        tvec2 = np.array([0.2, 0.2, 2.0])
        R2, _ = cv2.Rodrigues(rvec2)
        self.P2 = K @ np.hstack((R2, tvec2.reshape(3, 1)))

        # Project 3D points to 2D for each camera
        def project_line(P):
            hom1 = P @ np.append(self.p1_3d, 1.0)
            hom2 = P @ np.append(self.p2_3d, 1.0)
            p1_2d = hom1[:2] / hom1[2]
            p2_2d = hom2[:2] / hom2[2]
            return points_to_line([p1_2d, p2_2d])

        self.line_params0 = project_line(self.P0)
        self.line_params1 = project_line(self.P1)
        self.line_params2 = project_line(self.P2)

    def test_single_camera_rejection(self):
        lines_0 = []
        p1, p2, indices = compute_3d_line_robust(lines_0)
        self.assertIsNone(p1)
        self.assertIsNone(p2)
        self.assertEqual(indices, [])

        lines_1 = [(self.line_params0, self.P0)]
        p1, p2, indices = compute_3d_line_robust(lines_1)
        self.assertIsNone(p1)
        self.assertIsNone(p2)
        self.assertEqual(indices, [])

    def test_clean_triangulation(self):
        lines = [
            (self.line_params0, self.P0),
            (self.line_params1, self.P1),
            (self.line_params2, self.P2),
        ]
        p1, p2, indices = compute_3d_line_robust(lines)

        self.assertIsNotNone(p1)
        self.assertIsNotNone(p2)
        self.assertEqual(indices, [0, 1, 2])

        # Verify reprojection error on all clean lines is near zero (< 1 px)
        for line_params, P in lines:
            err = reprojection_error_2d(line_params, P, p1, p2)
            self.assertLess(err, 1.0)

    def test_outlier_camera_rejection(self):
        # Corrupt camera 1 line with a large offset
        bad_line_params1 = self.line_params1.copy()
        bad_line_params1[2] += 100.0  # 100px shift

        lines = [
            (self.line_params0, self.P0),
            (bad_line_params1, self.P1),
            (self.line_params2, self.P2),
        ]

        p1, p2, indices = compute_3d_line_robust(lines, max_reprojection_error_px=12.0)

        self.assertIsNotNone(p1)
        self.assertIsNotNone(p2)
        # Verify corrupted view (index 1) was dropped
        self.assertEqual(indices, [0, 2])

        # Verify reprojection error on kept lines is near zero
        err0 = reprojection_error_2d(self.line_params0, self.P0, p1, p2)
        err2 = reprojection_error_2d(self.line_params2, self.P2, p1, p2)
        self.assertLess(err0, 1.0)
        self.assertLess(err2, 1.0)


if __name__ == "__main__":
    unittest.main()
