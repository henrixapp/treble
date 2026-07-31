import unittest
import numpy as np
import cv2
from service.line_finder import (
    SkeletonPcaLineFinder,
    TipFirstLineFinder,
    BaselinePcaLineFinder,
    RansacLineFinder,
    ContourPcaLineFinder,
    EnsembleLineFinder,
    LineCandidateResult,
    LineFinderStrategy,
    get_line_finder_strategy,
)


class TestBaselinePcaLineFinder(unittest.TestCase):
    def setUp(self):
        self.finder = BaselinePcaLineFinder(grid_size=4, distance_threshold=3.0)

    def test_synthetic_line_points(self):
        # Line from (100, 100) to (200, 300)
        t = np.linspace(0, 1, 50)
        x = 100 + 100 * t
        y = 100 + 200 * t
        points = np.column_stack((x, y))

        result = self.finder.find_line(points=points)

        self.assertIsNotNone(result)
        self.assertIsInstance(result, LineCandidateResult)
        self.assertEqual(result.strategy_name, "baseline_pca")
        self.assertAlmostEqual(result.inlier_ratio, 1.0, places=2)
        self.assertAlmostEqual(result.confidence, 1.0, places=2)

        # Check endpoints roughly span (100, 100) and (200, 300)
        endpoints = np.array([result.p1, result.p2])
        min_x = np.min(endpoints[:, 0])
        max_x = np.max(endpoints[:, 0])
        self.assertAlmostEqual(min_x, 100.0, delta=5.0)
        self.assertAlmostEqual(max_x, 200.0, delta=5.0)

    def test_synthetic_delta_image(self):
        img = np.zeros((720, 1280), dtype=np.uint8)
        cv2.line(img, (200, 150), (400, 500), 255, thickness=3)

        result = self.finder.find_line(delta_image=img)

        self.assertIsNotNone(result)
        self.assertEqual(result.strategy_name, "baseline_pca")
        self.assertGreater(result.inlier_ratio, 0.8)

    def test_empty_or_insufficient_points(self):
        blank_img = np.zeros((100, 100), dtype=np.uint8)
        result = self.finder.find_line(delta_image=blank_img)
        self.assertTrue(result.failed)
        self.assertIn("No delta pixels above threshold", result.fail_reason)

        empty_points = np.empty((0, 2))
        result_empty = self.finder.find_line(points=empty_points)
        self.assertTrue(result_empty.failed)
        self.assertIn("No foreground points", result_empty.fail_reason)

        single_point = np.array([[50, 50]])
        result_single = self.finder.find_line(points=single_point)
        self.assertTrue(result_single.failed)
        self.assertIn("Insufficient downsampled points", result_single.fail_reason)

    def test_inlier_ratio_with_outliers(self):
        # 80 points on a line + 20 outlier points
        t = np.linspace(0, 1, 80)
        x_line = 100 + 100 * t
        y_line = 100 + 100 * t
        line_points = np.column_stack((x_line, y_line))

        np.random.seed(42)
        outlier_points = np.random.uniform(500, 600, size=(20, 2))

        all_points = np.vstack((line_points, outlier_points))

        result = self.finder.find_line(points=all_points)

        self.assertIsNotNone(result)
        # Expected inlier ratio around ~0.8
        self.assertGreaterEqual(result.inlier_ratio, 0.7)
        self.assertLessEqual(result.inlier_ratio, 0.9)


class TestSkeletonPcaLineFinder(unittest.TestCase):
    def setUp(self):
        self.finder = SkeletonPcaLineFinder(distance_threshold=5.0)

    def test_synthetic_delta_image(self):
        img = np.zeros((500, 500), dtype=np.uint8)
        cv2.line(img, (100, 100), (300, 300), 255, thickness=11)

        result = self.finder.find_line(delta_image=img)

        self.assertIsNotNone(result)
        self.assertIsInstance(result, LineCandidateResult)
        self.assertEqual(result.strategy_name, "skeleton_pca")
        self.assertGreater(result.inlier_ratio, 0.8)
        self.assertIn("tip_point", result.details)
        self.assertIn("num_ridge_points", result.details)

        est_dir = result.p2 - result.p1
        est_angle = np.degrees(np.arctan2(abs(est_dir[1]), abs(est_dir[0])))
        self.assertAlmostEqual(est_angle, 45.0, delta=2.0)

    def test_asymmetric_blob_mask(self):
        img = np.zeros((500, 500), dtype=np.uint8)
        # Thin line from (100, 100) to (300, 300)
        cv2.line(img, (100, 100), (300, 300), 255, thickness=3)
        # Wide flare off to the side
        cv2.circle(img, (200, 300), radius=25, color=255, thickness=-1)

        result = self.finder.find_line(delta_image=img)

        self.assertIsNotNone(result)
        self.assertEqual(result.strategy_name, "skeleton_pca")
        self.assertGreater(result.inlier_ratio, 0.0)

    def test_empty_or_insufficient_points(self):
        blank_img = np.zeros((100, 100), dtype=np.uint8)
        res1 = self.finder.find_line(delta_image=blank_img)
        self.assertTrue(res1.failed)
        res2 = self.finder.find_line(points=np.empty((0, 2)))
        self.assertTrue(res2.failed)
        res3 = self.finder.find_line(points=np.array([[10, 10]]))
        self.assertTrue(res3.failed)


class TestTipFirstLineFinder(unittest.TestCase):
    def setUp(self):
        self.finder = TipFirstLineFinder(roi_radius=35.0, distance_threshold=5.0)

    def test_synthetic_line(self):
        img = np.zeros((500, 500), dtype=np.uint8)
        # Line pointing down-right towards tip at (300, 300)
        cv2.line(img, (100, 100), (300, 300), 255, thickness=5)

        result = self.finder.find_line(delta_image=img)

        self.assertIsNotNone(result)
        self.assertIsInstance(result, LineCandidateResult)
        self.assertEqual(result.strategy_name, "tip_first")
        self.assertIn("tip_point", result.details)
        # Check tip point is near (300, 300)
        np.testing.assert_allclose(result.details["tip_point"], [300, 300], atol=10.0)

        est_dir = result.p2 - result.p1
        est_angle = np.degrees(np.arctan2(abs(est_dir[1]), abs(est_dir[0])))
        self.assertAlmostEqual(est_angle, 45.0, delta=2.0)

    def test_synthetic_mask(self):
        mask = np.zeros((400, 400), dtype=np.uint8)
        cv2.line(mask, (50, 50), (250, 250), 255, thickness=5)

        result = self.finder.find_line(delta_image=mask)

        self.assertIsNotNone(result)
        self.assertEqual(result.strategy_name, "tip_first")
        self.assertIn("tip_point", result.details)

    def test_empty_inputs(self):
        res1 = self.finder.find_line(delta_image=np.zeros((50, 50), dtype=np.uint8))
        self.assertTrue(res1.failed)
        res2 = self.finder.find_line(points=np.empty((0, 2)))
        self.assertTrue(res2.failed)


class TestRansacLineFinder(unittest.TestCase):
    def setUp(self):
        self.finder = RansacLineFinder(
            distance_threshold=3.0,
            min_inlier_ratio=0.35,
            max_iterations=100,
            random_state=42,
        )

    def test_clean_line(self):
        # Line from (100, 100) to (200, 300)
        t = np.linspace(0, 1, 50)
        x = 100 + 100 * t
        y = 100 + 200 * t
        points = np.column_stack((x, y))

        result = self.finder.find_line(points=points)

        self.assertIsNotNone(result)
        self.assertIsInstance(result, LineCandidateResult)
        self.assertEqual(result.strategy_name, "ransac")
        self.assertAlmostEqual(result.inlier_ratio, 1.0, places=2)
        self.assertAlmostEqual(result.confidence, 1.0, places=2)
        self.assertIn("inlier_count", result.details)
        self.assertIn("iterations", result.details)

        endpoints = np.array([result.p1, result.p2])
        min_x = np.min(endpoints[:, 0])
        max_x = np.max(endpoints[:, 0])
        self.assertAlmostEqual(min_x, 100.0, delta=5.0)
        self.assertAlmostEqual(max_x, 200.0, delta=5.0)

    def test_line_with_outlier_noise(self):
        # 50 line points along line (dx=100, dy=200, slope=2)
        t = np.linspace(0, 1, 50)
        x_line = 100 + 100 * t
        y_line = 100 + 200 * t
        line_points = np.column_stack((x_line, y_line))

        # 50 random outlier points (50% noise)
        rng = np.random.default_rng(42)
        outlier_points = rng.uniform(400, 800, size=(50, 2))

        all_points = np.vstack((line_points, outlier_points))

        result = self.finder.find_line(points=all_points)

        self.assertIsNotNone(result)
        self.assertEqual(result.strategy_name, "ransac")
        self.assertGreaterEqual(result.inlier_ratio, 0.45)

        # Verify identified true line angle within 2.0 degrees
        true_dir = np.array([100.0, 200.0])
        true_angle = np.degrees(np.arctan2(abs(true_dir[1]), abs(true_dir[0])))

        est_dir = result.p2 - result.p1
        est_angle = np.degrees(np.arctan2(abs(est_dir[1]), abs(est_dir[0])))

        self.assertAlmostEqual(est_angle, true_angle, delta=2.0)

    def test_insufficient_inliers(self):
        # Point cloud with scattered noise (100 points)
        rng = np.random.default_rng(42)
        scattered_points = rng.uniform(0, 1000, size=(100, 2))

        result = self.finder.find_line(points=scattered_points)

        if result is not None and not result.failed:
            self.assertLess(result.inlier_ratio, 0.35)
            self.assertAlmostEqual(
                result.confidence, result.inlier_ratio * 0.5, places=5
            )

        res_empty = self.finder.find_line(points=np.empty((0, 2)))
        self.assertTrue(res_empty.failed)
        res_single = self.finder.find_line(points=np.array([[50, 50]]))
        self.assertTrue(res_single.failed)


class TestContourPcaLineFinder(unittest.TestCase):
    def setUp(self):
        self.finder = ContourPcaLineFinder(
            distance_threshold=5.0, min_contour_area=20.0
        )

    def test_primary_dart_blob_with_noise(self):
        img = np.zeros((500, 500), dtype=np.uint8)

        # Draw primary elongated dart blob (thick line from (100, 100) to (300, 300))
        cv2.line(img, (100, 100), (300, 300), 255, thickness=15)

        # Draw small disconnected background noise blob at (400, 100)
        cv2.circle(img, (400, 100), radius=3, color=255, thickness=-1)

        result = self.finder.find_line(delta_image=img)

        self.assertIsNotNone(result)
        self.assertIsInstance(result, LineCandidateResult)
        self.assertEqual(result.strategy_name, "contour_pca")
        self.assertGreater(result.details["contour_area"], 20.0)

        # Verify line direction aligns with the primary dart blob diagonal (angle ~ 45 degrees)
        est_dir = result.p2 - result.p1
        est_angle = np.degrees(np.arctan2(abs(est_dir[1]), abs(est_dir[0])))
        self.assertAlmostEqual(est_angle, 45.0, delta=2.0)


class TestEnsembleLineFinder(unittest.TestCase):
    def setUp(self):
        self.finder = EnsembleLineFinder(
            strategies=[
                RansacLineFinder(random_state=42),
                ContourPcaLineFinder(),
                BaselinePcaLineFinder(),
            ]
        )
        self.default_finder = EnsembleLineFinder()

    def test_ensemble_agreement(self):
        img = np.zeros((500, 500), dtype=np.uint8)
        cv2.line(img, (100, 100), (300, 300), 255, thickness=10)

        result = self.finder.find_line(delta_image=img)

        self.assertIsNotNone(result)
        self.assertEqual(result.strategy_name, "ensemble")
        self.assertFalse(result.details["disagreement"])
        self.assertGreaterEqual(result.confidence, 0.9)
        self.assertIn("sub_results", result.details)
        self.assertIn("candidate_lines", result.details)
        self.assertIn("ransac", result.details["sub_results"])
        self.assertIn("contour_pca", result.details["sub_results"])
        self.assertIn("baseline_pca", result.details["sub_results"])

    def test_default_ensemble_four_strategies(self):
        img = np.zeros((500, 500), dtype=np.uint8)
        cv2.line(img, (100, 100), (300, 300), 255, thickness=10)

        result = self.default_finder.find_line(delta_image=img)

        self.assertIsNotNone(result)
        self.assertEqual(result.strategy_name, "ensemble")
        self.assertFalse(result.details["disagreement"])
        self.assertGreaterEqual(result.confidence, 0.95)
        self.assertIn("candidate_lines", result.details)
        strategy_names = [c["strategy_name"] for c in result.details["candidate_lines"]]
        self.assertIn("tip_first", strategy_names)
        self.assertIn("skeleton_pca", strategy_names)
        self.assertIn("ransac", strategy_names)
        self.assertIn("baseline_pca", strategy_names)

        # Check candidate line dict structure
        for cand in result.details["candidate_lines"]:
            self.assertIn("strategy_name", cand)
            self.assertIn("p1", cand)
            self.assertIn("p2", cand)
            self.assertIn("confidence", cand)
            self.assertIn("tip_point", cand)

    def test_ensemble_disagreement(self):
        img = np.zeros((600, 600), dtype=np.uint8)
        # Main line along 45-degree diagonal
        cv2.line(img, (100, 100), (300, 300), 255, thickness=12)
        # Perpendicular arm skewing Contour PCA angle
        cv2.line(img, (300, 300), (300, 500), 255, thickness=8)

        result = self.finder.find_line(delta_image=img)

        self.assertIsNotNone(result)
        self.assertEqual(result.strategy_name, "ensemble")
        self.assertTrue(result.details["disagreement"])
        self.assertIn(
            result.details["winning_strategy"],
            ["ransac", "contour_pca", "baseline_pca"],
        )
        self.assertLess(result.confidence, 0.9)

    def test_no_valid_lines(self):
        blank_img = np.zeros((100, 100), dtype=np.uint8)
        result = self.finder.find_line(delta_image=blank_img)
        self.assertTrue(result.failed)
        self.assertIn("All ensemble strategies failed", result.fail_reason)


class TestGetLineFinderStrategy(unittest.TestCase):
    def test_factory_function(self):
        self.assertIsInstance(get_line_finder_strategy("ensemble"), EnsembleLineFinder)
        self.assertIsInstance(get_line_finder_strategy("skeleton_pca"), SkeletonPcaLineFinder)
        self.assertIsInstance(get_line_finder_strategy("tip_first"), TipFirstLineFinder)
        self.assertIsInstance(get_line_finder_strategy("ransac"), RansacLineFinder)
        self.assertIsInstance(
            get_line_finder_strategy("contour_pca"), ContourPcaLineFinder
        )
        self.assertIsInstance(
            get_line_finder_strategy("baseline_pca"), BaselinePcaLineFinder
        )
        self.assertIsInstance(get_line_finder_strategy("pca"), BaselinePcaLineFinder)

        default_strategy = get_line_finder_strategy()
        self.assertIsInstance(default_strategy, LineFinderStrategy)

        with self.assertRaises(ValueError):
            get_line_finder_strategy("invalid_strategy")


if __name__ == "__main__":
    unittest.main()



