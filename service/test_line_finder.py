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
        self.assertFalse(result.failed)
        self.assertGreaterEqual(result.confidence, 0.5)
        self.assertIn("candidate_lines", result.details)

    def test_default_ensemble_four_strategies(self):
        img = np.zeros((500, 500), dtype=np.uint8)
        cv2.line(img, (100, 100), (300, 300), 255, thickness=10)

        result = self.default_finder.find_line(delta_image=img)

        self.assertIsNotNone(result)
        self.assertEqual(result.strategy_name, "ensemble")
        self.assertFalse(result.failed)
        self.assertGreaterEqual(result.confidence, 0.5)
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
        self.assertIn("candidate_lines", result.details)

    def test_no_valid_lines(self):
        blank_img = np.zeros((100, 100), dtype=np.uint8)
        result = self.finder.find_line(delta_image=blank_img)
        self.assertIsNotNone(result)
        self.assertIn("candidate_lines", result.details)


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


class TestDartLineDetector(unittest.TestCase):
    def test_synthetic_asymmetric_flight_and_shaft(self):
        from service.image_analyzer import DartLineDetector

        raw_delta = np.zeros((400, 400), dtype=np.uint8)
        # True shaft + barrel along x = 200 from y = 120 down to y = 320 (width ~11px)
        cv2.line(raw_delta, (200, 120), (200, 320), 180, thickness=11)
        # Wide asymmetric flight wing protruding heavily to the right at top (y = 50..130, x = 190..265)
        pts_flight = np.array(
            [[190, 50], [265, 60], [260, 125], [195, 130]], dtype=np.int32
        )
        cv2.fillPoly(raw_delta, [pts_flight], 160)
        # Bright central flight spine along x = 200
        cv2.line(raw_delta, (200, 50), (200, 130), 240, thickness=3)

        _, thresh = cv2.threshold(raw_delta, 30, 255, cv2.THRESH_BINARY)
        res = DartLineDetector.detect(raw_delta=raw_delta, thresh=thresh)

        self.assertFalse(res.failed)
        self.assertEqual(res.strategy_name, "dart_spine")
        self.assertGreaterEqual(res.inlier_ratio, 0.90)
        self.assertGreaterEqual(res.confidence, 0.90)
        # Tip (p2) should be at the bottom of the shaft (320 + ~5.5px round cap), unskewed by the right-heavy flight
        self.assertAlmostEqual(float(res.p2[0]), 200.0, delta=2.5)
        self.assertAlmostEqual(float(res.p2[1]), 325.0, delta=3.0)
        self.assertAlmostEqual(float(res.p1[0]), 200.0, delta=3.5)

    def test_ray_guided_tip_recovery_across_gap(self):
        from service.image_analyzer import DartLineDetector

        raw_delta = np.zeros((300, 300), dtype=np.uint8)
        # Barrel from y=40 to y=160 along x=150
        cv2.line(raw_delta, (150, 40), (150, 160), 180, thickness=13)
        # Low-contrast gap at y=161..166, then thin tip island at y=167..175 along x=150
        cv2.line(raw_delta, (150, 167), (150, 175), 65, thickness=2)

        # Thresholded mask loses the small tip island (simulating morphological opening + area filter)
        thresh = np.zeros((300, 300), dtype=np.uint8)
        cv2.line(thresh, (150, 40), (150, 160), 255, thickness=15)

        res = DartLineDetector.detect(raw_delta=raw_delta, thresh=thresh)
        self.assertFalse(res.failed)
        self.assertAlmostEqual(float(res.p2[0]), 150.0, delta=1.5)
        self.assertAlmostEqual(float(res.p2[1]), 175.0, delta=2.0)
        self.assertGreater(res.details.get("tip_extension_px", 0.0), 0.0)

    def test_empty_input_fails_gracefully(self):
        from service.image_analyzer import DartLineDetector

        blank = np.zeros((100, 100), dtype=np.uint8)
        res = DartLineDetector.detect(raw_delta=blank, thresh=blank)
        self.assertTrue(res.failed)

        res_none = DartLineDetector.detect(raw_delta=None, thresh=None)
        self.assertTrue(res_none.failed)

    def test_sample_images_detection(self):
        import os
        from service.image_analyzer import DartLineDetector, ImageAnalyzer

        sample_dir = os.path.join(
            os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
            "sample_images",
        )
        if not os.path.isdir(sample_dir):
            self.skipTest("sample_images directory not found")

        expected_tips = {
            "cam_1-1": (259.4, 284.5),
            "cam_1-2": (934.5, 299.3),
            "cam_3-1": (747.8, 603.8),
            "cam_3-2": (581.5, 95.5),
        }

        for cam_name, (exp_tx, exp_ty) in expected_tips.items():
            before_path = os.path.join(sample_dir, f"{cam_name}_before.png")
            current_path = os.path.join(sample_dir, f"{cam_name}_current.png")
            before = cv2.imread(before_path)
            current = cv2.imread(current_path)
            self.assertIsNotNone(before, f"Missing {before_path}")
            self.assertIsNotNone(current, f"Missing {current_path}")

            analysis = ImageAnalyzer.analyze(
                cam_id=cam_name,
                current_frame=current,
                before_frame=before,
                emit_debug_images=False,
            )

            self.assertTrue(analysis.motion_detected, f"{cam_name} motion not detected")
            self.assertGreaterEqual(
                analysis.inlier_ratio,
                0.90,
                f"{cam_name} inlier_ratio too low: {analysis.inlier_ratio}",
            )
            self.assertGreaterEqual(
                analysis.confidence,
                0.90,
                f"{cam_name} confidence too low: {analysis.confidence}",
            )

            # Verify primary detected_dart_line tip (`b`) matches the true steel tip
            self.assertAlmostEqual(
                analysis.detected_dart_line.b.x, exp_tx, delta=4.0
            )
            self.assertAlmostEqual(
                analysis.detected_dart_line.b.y, exp_ty, delta=4.0
            )

            # Verify DartLineDetector is wired alongside existing strategies in candidate_lines
            strat_names = [c.strategy_name for c in analysis.candidate_lines]
            self.assertIn(DartLineDetector.strategy_name, strat_names)
            self.assertIn("tip_first", strat_names)
            self.assertIn("skeleton_pca", strat_names)
            self.assertIn("ransac", strat_names)
            self.assertIn("baseline_pca", strat_names)

    def test_sample_images_2_and_cross_cam_3_2_detection(self):
        import os
        from service.image_analyzer import ImageAnalyzer

        repo_root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        sample2_dir = os.path.join(repo_root, "sample_images_2")
        if not os.path.isdir(sample2_dir):
            self.skipTest("sample_images_2 directory not found")

        expected_s2_tips = {
            "cam_1-1": (723.8, 219.7),
            "cam_1-2": (488.4, 381.0),
            "cam_3-1": (582.9, 210.3),
            "cam_3-2": (708.1, 361.2),
        }

        for cam_name, (exp_tx, exp_ty) in expected_s2_tips.items():
            before = cv2.imread(os.path.join(sample2_dir, f"{cam_name}_before.png"))
            current = cv2.imread(os.path.join(sample2_dir, f"{cam_name}_current.png"))
            self.assertIsNotNone(before)
            self.assertIsNotNone(current)

            analysis = ImageAnalyzer.analyze(
                cam_id=cam_name,
                current_frame=current,
                before_frame=before,
                emit_debug_images=False,
            )
            self.assertGreaterEqual(
                analysis.inlier_ratio,
                0.90,
                f"sample_images_2/{cam_name} inlier_ratio too low: {analysis.inlier_ratio}",
            )
            self.assertAlmostEqual(
                analysis.detected_dart_line.b.x, exp_tx, delta=4.5
            )
            self.assertAlmostEqual(
                analysis.detected_dart_line.b.y, exp_ty, delta=4.5
            )

        # Also test cross-pair: sample_images/cam_3-2_before.png vs sample_images_2/cam_3-2_current.png
        cross_before = cv2.imread(
            os.path.join(repo_root, "sample_images", "cam_3-2_before.png")
        )
        cross_current = cv2.imread(
            os.path.join(sample2_dir, "cam_3-2_current.png")
        )
        if cross_before is not None and cross_current is not None:
            cross_analysis = ImageAnalyzer.analyze(
                cam_id="cam_3-2",
                current_frame=cross_current,
                before_frame=cross_before,
                emit_debug_images=False,
            )
            self.assertGreaterEqual(cross_analysis.inlier_ratio, 0.95)
            self.assertAlmostEqual(
                cross_analysis.detected_dart_line.a.x, 483.2, delta=5.0
            )
            self.assertAlmostEqual(
                cross_analysis.detected_dart_line.b.x, 524.3, delta=4.5
            )
            self.assertAlmostEqual(
                cross_analysis.detected_dart_line.b.y, 275.5, delta=4.5
            )


if __name__ == "__main__":
    unittest.main()



