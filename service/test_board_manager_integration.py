import unittest
import numpy as np
import cv2
import logging
from service.board_manager import BoardManager
from service import service_pb2


class TestBoardManagerIntegration(unittest.TestCase):
    def setUp(self):
        self.logger = logging.getLogger("TestLogger")
        self.logger.setLevel(logging.DEBUG)

    def test_detect_dart_and_compute_dart_flow(self):
        # Create board manager with dummy specs
        bm = BoardManager(self.logger, [0, 1])

        # Configure mock properties on cameras with depth Z = 2.0
        K = np.array([[1000.0, 0.0, 640.0], [0.0, 1000.0, 360.0], [0.0, 0.0, 1.0]])
        rvec0 = np.array([0.0, 0.1, 0.0])
        tvec0 = np.array([-0.2, 0.0, 2.0])
        rvec1 = np.array([0.1, 0.0, 0.0])
        tvec1 = np.array([0.0, -0.2, 2.0])

        cams = list(bm.cameras.values())
        self.assertEqual(len(cams), 2)

        cam0, cam1 = cams[0], cams[1]
        cam0.configured = True
        cam0.camera_matrix = K
        cam0.rvec = rvec0
        cam0.tvec = tvec0

        cam1.configured = True
        cam1.camera_matrix = K
        cam1.rvec = rvec1
        cam1.tvec = tvec1

        # Generate synthetic delta images with lines for both cameras (length ~140px, between 80 and 350)
        delta0 = np.zeros((720, 1280), dtype=np.uint8)
        cv2.line(delta0, (200, 200), (300, 300), 255, thickness=5)

        delta1 = np.zeros((720, 1280), dtype=np.uint8)
        cv2.line(delta1, (220, 190), (320, 290), 255, thickness=5)

        cam0.data["frame_delta"] = delta0
        cam1.data["frame_delta"] = delta1

        # Test detect_dart on cameras
        cam0.detect_dart()
        cam1.detect_dart()

        self.assertIsNotNone(cam0.current_dart_line)
        self.assertIsNotNone(cam1.current_dart_line)
        self.assertGreater(cam0.current_dart_inlier_ratio, 0.0)
        self.assertIsInstance(cam0.current_dart_disagreement, bool)

        cdd0 = cam0.get_camera_debug_data()
        self.assertAlmostEqual(cdd0.inlier_ratio, cam0.current_dart_inlier_ratio, places=5)
        self.assertEqual(cdd0.line_disagreement, cam0.current_dart_disagreement)
        self.assertGreater(len(cdd0.candidate_lines), 0)
        self.assertTrue(hasattr(cdd0.candidate_lines[0], "strategy_name"))
        self.assertTrue(hasattr(cdd0.candidate_lines[0], "line"))
        self.assertTrue(hasattr(cdd0.candidate_lines[0], "confidence"))

        # Test compute_dart flow and published events
        cv_debug_events = []
        score_events = []

        _, sub_cv = bm.subscribe("cv_debug", "test_sub_cv")
        _, sub_scores = bm.subscribe("scores", "test_sub_scores")

        bm.compute_dart()

        while not sub_cv.empty():
            cv_debug_events.append(sub_cv.get_nowait())
        while not sub_scores.empty():
            score_events.append(sub_scores.get_nowait())

        self.assertEqual(len(cv_debug_events), 1)

        event = cv_debug_events[0]
        self.assertIn(event.stage_name, ["triangulation_success", "triangulation_failed"])
        self.assertIsInstance(event.has_disagreement, bool)

        # Test darts_removed reset
        cam0.darts_removed()
        cam1.darts_removed()

        self.assertIsNone(cam0.current_dart_line)
        self.assertEqual(cam0.current_dart_inlier_ratio, 0.0)
        self.assertFalse(cam0.current_dart_disagreement)

    def test_compute_dart_fails_when_dart_missing_in_one_camera(self):
        bm = BoardManager(self.logger, [0, 1])
        cams = list(bm.cameras.values())
        cam0, cam1 = cams[0], cams[1]

        K = np.array([[1000.0, 0.0, 640.0], [0.0, 1000.0, 360.0], [0.0, 0.0, 1.0]])
        rvec = np.array([0.0, 0.1, 0.0])
        tvec = np.array([-0.2, 0.0, 2.0])

        cam0.configured = True
        cam0.camera_matrix = K
        cam0.rvec = rvec
        cam0.tvec = tvec

        cam1.configured = True
        cam1.camera_matrix = K
        cam1.rvec = rvec
        cam1.tvec = tvec

        delta0 = np.zeros((720, 1280), dtype=np.uint8)
        cv2.line(delta0, (200, 200), (300, 300), 255, thickness=5)
        cam0.data["frame_delta"] = delta0
        cam0.detect_dart()

        # cam1 has no frame_delta / no dart line
        cam1.current_dart_line = None

        self.assertTrue(cam0.has_valid_dart())
        self.assertFalse(cam1.has_valid_dart())

        _, sub_cv = bm.subscribe("cv_debug", "test_sub_cv_missing")
        _, sub_scores = bm.subscribe("scores", "test_sub_scores_missing")

        bm.compute_dart()

        cv_debug_events = []
        score_events = []
        while not sub_cv.empty():
            cv_debug_events.append(sub_cv.get_nowait())
        while not sub_scores.empty():
            score_events.append(sub_scores.get_nowait())

        # Score should NOT be published because dart is missing in cam1 (only 1 valid camera < consensus threshold 2)
        self.assertEqual(len(score_events), 0)
        self.assertEqual(len(cv_debug_events), 1)
        self.assertEqual(cv_debug_events[0].stage_name, "triangulation_failed")

    def test_compute_dart_succeeds_when_consensus_threshold_met(self):
        # 3 cameras set up, 2 have valid dart lines (meets consensus threshold of 2)
        bm = BoardManager(self.logger, [0, 1, 2])
        cams = list(bm.cameras.values())
        cam0, cam1, cam2 = cams[0], cams[1], cams[2]

        K = np.array([[1000.0, 0.0, 640.0], [0.0, 1000.0, 360.0], [0.0, 0.0, 1.0]])
        rvec0 = np.array([0.0, 0.1, 0.0])
        tvec0 = np.array([-0.2, 0.0, 2.0])
        rvec1 = np.array([0.1, 0.0, 0.0])
        tvec1 = np.array([0.0, -0.2, 2.0])
        rvec2 = np.array([0.1, 0.1, 0.0])
        tvec2 = np.array([0.2, 0.2, 2.0])

        for cam, r, t in [(cam0, rvec0, tvec0), (cam1, rvec1, tvec1), (cam2, rvec2, tvec2)]:
            cam.configured = True
            cam.camera_matrix = K
            cam.rvec = r
            cam.tvec = t

        p_tip_3d = np.array([0.1, 0.2, 0.0, 1.0])
        p_tail_3d = np.array([0.45, -0.15, 0.6, 1.0])

        for cam, r, t in [(cam0, rvec0, tvec0), (cam1, rvec1, tvec1)]:
            R, _ = cv2.Rodrigues(r)
            P = K @ np.hstack((R, t.reshape(3, 1)))
            h_tip = P @ p_tip_3d
            h_tail = P @ p_tail_3d
            tip_2d = (int(round(h_tip[0] / h_tip[2])), int(round(h_tip[1] / h_tip[2])))
            tail_2d = (int(round(h_tail[0] / h_tail[2])), int(round(h_tail[1] / h_tail[2])))
            delta = np.zeros((720, 1280), dtype=np.uint8)
            cv2.line(delta, tail_2d, tip_2d, 255, thickness=5)
            cam.data["frame_delta"] = delta
            cam.detect_dart()

        # cam2 has no dart
        cam2.current_dart_line = None

        self.assertTrue(cam0.has_valid_dart())
        self.assertTrue(cam1.has_valid_dart())
        self.assertFalse(cam2.has_valid_dart())

        _, sub_cv = bm.subscribe("cv_debug", "test_sub_cv_consensus")
        _, sub_scores = bm.subscribe("scores", "test_sub_scores_consensus")

        bm.compute_dart()

        cv_debug_events = []
        score_events = []
        while not sub_cv.empty():
            cv_debug_events.append(sub_cv.get_nowait())
        while not sub_scores.empty():
            score_events.append(sub_scores.get_nowait())

        # Consensus threshold (2 valid cameras out of 3) is met!
        self.assertEqual(len(score_events), 1)
        self.assertEqual(len(cv_debug_events), 1)
        self.assertEqual(cv_debug_events[0].stage_name, "triangulation_success")

    def test_foreshortened_abstention_quorum_and_calibration_health(self):
        from service.benchmark import BenchmarkCamera
        from service.image_analyzer import ImageAnalyzer

        # 1. Verify foreshortened / blobby dart mask abstains without ensemble fallback
        before = np.zeros((720, 1280, 3), dtype=np.uint8)
        curr = np.zeros((720, 1280, 3), dtype=np.uint8)
        cv2.ellipse(curr, (640, 360), (32, 22), 0, 0, 360, (220, 220, 220), -1)
        res = ImageAnalyzer.analyze(
            "3-2", curr, before, find_lines=True, emit_debug_images=False
        )
        self.assertTrue(res.motion_detected)
        self.assertEqual(res.confidence, 0.0)
        self.assertFalse(res.HasField("detected_dart_line"))
        self.assertEqual(len(res.candidate_lines), 1)
        self.assertTrue(res.candidate_lines[0].failed)
        self.assertIn("Foreshortened", res.candidate_lines[0].fail_reason)

        # 2. Verify 4-camera motion quorum + 2 valid lines + rotated-camera outlier warning
        K = np.array([[1000.0, 0.0, 640.0], [0.0, 1000.0, 360.0], [0.0, 0.0, 1.0]])
        cam_extrinsics = {
            "cam_a": (np.array([0.0, 0.2, 0.0]), np.array([-0.3, 0.0, 2.2])),
            "cam_b": (np.array([0.2, 0.0, 0.0]), np.array([0.0, -0.3, 2.2])),
            "cam_rot": (np.array([-0.15, 0.15, 0.0]), np.array([0.25, 0.25, 2.2])),
            "cam_fore": (np.array([0.15, -0.15, 0.0]), np.array([-0.25, 0.25, 2.2])),
        }

        bm = BoardManager(
            self.logger,
            list(cam_extrinsics.keys()),
            camera_factory=lambda cid, l: BenchmarkCamera(cid, l),
            enable_dataset_staging=False,
        )

        p_tip_3d = np.array([0.05, 0.70, 0.0, 1.0])
        p_tail_3d = np.array([0.10, 0.35, 0.55, 1.0])

        for cid, (rvec, tvec) in cam_extrinsics.items():
            cam = bm.cameras[cid]
            cam.camera_matrix = K
            cam.dist_coeffs = np.zeros(5, dtype=np.float64)
            cam.tvec = tvec.reshape(3, 1)
            cam.configured = True
            cam.data["motion_detected"] = True

            R_true, _ = cv2.Rodrigues(rvec)
            P_true = K @ np.hstack((R_true, tvec.reshape(3, 1)))
            h_tip = P_true @ p_tip_3d
            h_tail = P_true @ p_tail_3d
            tip_2d = h_tip[:2] / h_tip[2]
            tail_2d = h_tail[:2] / h_tail[2]

            if cid == "cam_rot":
                # Rotate stored calibration by 4 sectors (72 deg)
                theta = np.deg2rad(-4 * 18.0)
                c, s = np.cos(theta), np.sin(theta)
                Rz = np.array([[c, -s, 0.0], [s, c, 0.0], [0.0, 0.0, 1.0]])
                rvec_rot, _ = cv2.Rodrigues(R_true @ Rz)
                cam.rvec = rvec_rot.reshape(3, 1)
                cam.current_dart_line = np.array([tail_2d, tip_2d], dtype=np.float32)
                cam.current_dart_confidence = 0.95
            elif cid == "cam_fore":
                # Foreshortened camera saw motion but abstained from emitting a line
                cam.rvec = rvec.reshape(3, 1)
                cam.current_dart_line = None
                cam.current_dart_confidence = 0.0
            else:
                cam.rvec = rvec.reshape(3, 1)
                cam.current_dart_line = np.array([tail_2d, tip_2d], dtype=np.float32)
                cam.current_dart_confidence = 0.95

        _, sub_scores = bm.subscribe("scores", "test_synthetic_health")
        self.assertTrue(bm.compute_dart())
        score = sub_scores.get_nowait()
        self.assertEqual(score.multiplicity, 1)
        self.assertEqual(score.section, 20)

        # First outlier throw: consecutive_outliers == 1, not yet suspect
        statuses_1 = {s.cam_id: s for s in bm.get_camera_statuses()}
        self.assertFalse(statuses_1["cam_rot"].calibration_suspect)
        self.assertEqual(statuses_1["cam_rot"].consecutive_outliers, 1)

        # Second consecutive outlier throw: flagged with 4-sector rotation hint
        self.assertTrue(bm.compute_dart())
        statuses_2 = {s.cam_id: s for s in bm.get_camera_statuses()}
        self.assertTrue(statuses_2["cam_rot"].calibration_suspect)
        self.assertEqual(statuses_2["cam_rot"].consecutive_outliers, 2)
        self.assertIn("4 sectors", statuses_2["cam_rot"].calibration_warning)

        # Resetting clears calibration health
        bm.reset_calibration_health("cam_rot")
        statuses_3 = {s.cam_id: s for s in bm.get_camera_statuses()}
        self.assertFalse(statuses_3["cam_rot"].calibration_suspect)
        self.assertEqual(statuses_3["cam_rot"].calibration_warning, "")

    def test_detect_motion_bgr_max_diff_and_ema(self):
        bm = BoardManager(self.logger, [0])
        cam = list(bm.cameras.values())[0]

        # Initial frame (dark background)
        bg = np.zeros((480, 640, 3), dtype=np.uint8)
        changed_pixels, percent_change, is_motion, overmotion = cam.detect_motion(frame=bg)
        self.assertFalse(is_motion)
        self.assertIsNotNone(cam.data["ref_frame_float"])

        # Frame with faint background noise (diff intensity = 15) and a bright dart line (diff intensity = 255)
        noisy_dart_frame = bg.copy()
        cv2.line(noisy_dart_frame, (10, 10), (500, 10), (15, 15, 15), thickness=1)  # Faint wire noise
        cv2.line(noisy_dart_frame, (100, 100), (200, 200), (0, 0, 255), thickness=6)  # Bold dart

        changed_pixels, percent_change, is_motion, overmotion = cam.detect_motion(frame=noisy_dart_frame)
        self.assertTrue(is_motion)
        self.assertGreater(changed_pixels, 0)
        self.assertEqual(cam.data["frame_delta"].ndim, 2)  # 2D single channel delta
        self.assertGreater(cam.data["frame_delta"].max(), 200)

        # Faint wire noise line at (10,10)-(500,10) should be clipped to 0
        self.assertEqual(cam.data["frame_delta"][10, 250], 0)

    def test_clear_camera_resets_motion_and_reference_frame(self):
        bm = BoardManager(self.logger, [0])
        cam = list(bm.cameras.values())[0]

        bg = np.zeros((480, 640, 3), dtype=np.uint8)
        cam.detect_motion(frame=bg)

        # Trigger motion
        dart_frame = bg.copy()
        cv2.line(dart_frame, (100, 100), (200, 200), (255, 255, 255), thickness=10)
        cam.detect_motion(frame=dart_frame)
        self.assertTrue(cam.data["motion_detected"])
        self.assertGreater(cv2.countNonZero(cam.data["frame_delta"]), 0)

        # Simulate overmotion recovery: clear_camera with a fresh frame (e.g. board after darts removed)
        fresh_bg = np.zeros((480, 640, 3), dtype=np.uint8)
        cam.clear_camera(frame=fresh_bg)

        self.assertFalse(cam.data["motion_detected"])
        self.assertEqual(cam.data["changed_pixels"], 0)
        self.assertEqual(cv2.countNonZero(cam.data["frame_delta"]), 0)
        np.testing.assert_array_equal(cam.data["ref_frame_float"], fresh_bg.astype(np.float32))

    def test_hit_zoom_contains_projected_board_entry_point(self):
        bm = BoardManager(self.logger, [0, 1])
        cam0, cam1 = list(bm.cameras.values())

        K = np.array([[1000.0, 0.0, 640.0], [0.0, 1000.0, 360.0], [0.0, 0.0, 1.0]], dtype=np.float32)
        dist = np.zeros(5, dtype=np.float32)
        rvec0 = np.array([0.0, 0.15, 0.0], dtype=np.float32)
        tvec0 = np.array([-0.2, 0.0, 2.0], dtype=np.float32)
        rvec1 = np.array([0.15, 0.0, 0.0], dtype=np.float32)
        tvec1 = np.array([0.0, -0.2, 2.0], dtype=np.float32)

        for cam, rvec, tvec in [(cam0, rvec0, tvec0), (cam1, rvec1, tvec1)]:
            cam.configured = True
            cam.camera_matrix = K
            cam.dist_coeffs = dist
            cam.rvec = rvec
            cam.tvec = tvec

        # 3D dart entering the board at z=0 with flight far away (~220px away in image space)
        entry_3d = np.array([0.1, 0.15, 0.0], dtype=np.float32)
        flight_3d = np.array([0.35, 0.45, 0.3], dtype=np.float32)
        pts_3d = np.vstack([flight_3d, entry_3d])

        pts0_2d, _ = cv2.projectPoints(pts_3d, rvec0, tvec0, K, dist)
        pts0_2d = pts0_2d.reshape(-1, 2)
        pts1_2d, _ = cv2.projectPoints(pts_3d, rvec1, tvec1, K, dist)
        pts1_2d = pts1_2d.reshape(-1, 2)

        # Set current_dart_line[0] = flight (far from entry point) and [1] = tip
        cam0.current_dart_line = [pts0_2d[0], pts0_2d[1]]
        cam0.current_dart_confidence = 0.95
        cam1.current_dart_line = [pts1_2d[0], pts1_2d[1]]
        cam1.current_dart_confidence = 0.90

        # Place a distinct bright green marker right at the 2D board entry point on cam0's frame
        frame0 = np.zeros((720, 1280, 3), dtype=np.uint8)
        ex, ey = int(round(pts0_2d[1][0])), int(round(pts0_2d[1][1]))
        cv2.circle(frame0, (ex, ey), 6, (0, 255, 0), -1)
        cam0.data["frame"] = frame0

        _, sub_scores = bm.subscribe("scores", "test_sub_hit_zoom")
        bm.compute_dart()

        self.assertFalse(sub_scores.empty())
        score_evt = sub_scores.get_nowait()
        self.assertGreater(len(score_evt.hit_zoom_jpeg), 0)
        self.assertEqual(score_evt.hit_zoom_jpeg, bm.latest_hit_zoom)

        decoded = cv2.imdecode(
            np.frombuffer(bm.latest_hit_zoom, dtype=np.uint8), cv2.IMREAD_COLOR
        )
        self.assertIsNotNone(decoded)
        # Verify the bright green marker at the board entry point is inside the cropped image
        green_pixels = np.sum((decoded[:, :, 1] > 180) & (decoded[:, :, 0] < 50) & (decoded[:, :, 2] < 50))
        self.assertGreater(green_pixels, 10)

    def test_max_dissent_four_cameras_requires_three(self):
        bm = BoardManager(self.logger, [0, 1, 2, 3], enable_dataset_staging=False)
        try:
            cams = list(bm.cameras.values())
            K = np.array([[1000.0, 0.0, 640.0], [0.0, 1000.0, 360.0], [0.0, 0.0, 1.0]], dtype=np.float32)
            poses = [
                (np.array([0.0, 0.1, 0.0], dtype=np.float32), np.array([-0.2, 0.0, 2.0], dtype=np.float32)),
                (np.array([0.1, 0.0, 0.0], dtype=np.float32), np.array([0.0, -0.2, 2.0], dtype=np.float32)),
                (np.array([-0.1, -0.1, 0.0], dtype=np.float32), np.array([0.2, 0.2, 2.0], dtype=np.float32)),
                (np.array([0.05, -0.1, 0.0], dtype=np.float32), np.array([-0.15, 0.2, 2.0], dtype=np.float32)),
            ]
            p1_3d = np.array([0.05, 0.05, 0.0], dtype=np.float32)
            p2_3d = np.array([0.35, 0.40, 0.5], dtype=np.float32)

            for cam, (r, t) in zip(cams, poses):
                cam.configured = True
                cam.camera_matrix = K
                cam.dist_coeffs = np.zeros(5, dtype=np.float32)
                cam.rvec = r
                cam.tvec = t
                pts, _ = cv2.projectPoints(np.vstack([p2_3d, p1_3d]), r, t, K, cam.dist_coeffs)
                pts = pts.reshape(-1, 2)
                cam.current_dart_line = [pts[0], pts[1]]

            # 4 active cameras with MAX_DISSENT=1 -> requires 3
            self.assertEqual(bm.required_consensus(4), 3)

            # Only 2 reporting -> fails
            cams[2].current_dart_line = None
            cams[3].current_dart_line = None
            self.assertFalse(bm.compute_dart(event_id="four_cams_two_valid"))

            # Restore 3rd camera -> succeeds (3 >= 4 - 1)
            pts2, _ = cv2.projectPoints(np.vstack([p2_3d, p1_3d]), poses[2][0], poses[2][1], K, cams[2].dist_coeffs)
            pts2 = pts2.reshape(-1, 2)
            cams[2].current_dart_line = [pts2[0], pts2[1]]
            self.assertTrue(bm.compute_dart(event_id="four_cams_three_valid"))
        finally:
            bm.close()

    def test_overmotion_does_not_contaminate_reference_frame(self):
        bm = BoardManager(self.logger, [0], enable_dataset_staging=False)
        try:
            cam = list(bm.cameras.values())[0]
            bg = np.zeros((480, 640, 3), dtype=np.uint8)
            cam.detect_motion(frame=bg)
            ref_before = cam.data["ref_frame_float"].copy()

            # Cover >25% of frame (> MAX_PERCENT_CHANGE=12%)
            overmotion_frame = bg.copy()
            cv2.rectangle(overmotion_frame, (50, 50), (500, 400), (255, 255, 255), -1)
            _, pct, is_motion, is_over = cam.detect_motion(frame=overmotion_frame)

            self.assertTrue(is_over)
            self.assertFalse(is_motion)
            self.assertGreater(pct, 12.0)
            np.testing.assert_array_equal(cam.data["ref_frame_float"], ref_before)
        finally:
            bm.close()

    def test_dynamic_overmotion_settle_exit(self):
        from service import settings

        bm = BoardManager(self.logger, [0, 1, 2], enable_dataset_staging=False)
        orig_settle = settings.OVERMOTION_SETTLE_SECONDS
        settings.OVERMOTION_SETTLE_SECONDS = 0.08
        try:
            cams = list(bm.cameras.values())
            _, sub_status = bm.subscribe("status", "test_overmotion_settle")

            bg = np.zeros((360, 640, 3), dtype=np.uint8)
            hand = bg.copy()
            cv2.rectangle(hand, (100, 50), (500, 300), (255, 255, 255), -1)

            # Sequence: moving hand frames then steady frames
            seq_idx = {"i": 0}
            frames = [hand, bg, hand, bg, bg, bg, bg, bg, bg]

            def fake_get_image(idx_box=seq_idx):
                val = frames[min(idx_box["i"], len(frames) - 1)]
                idx_box["i"] += 1
                return val

            for cam in cams:
                cam.configured = True
                cam.get_image = fake_get_image

            bm._wait_for_overmotion_settle(cams)

            states = []
            while not sub_status.empty():
                states.append(sub_status.get_nowait().state)

            self.assertIn(service_pb2.SystemStatus.OVERMOTION_DETECTED, states)
            self.assertEqual(states[-1], service_pb2.SystemStatus.IDLE)
        finally:
            settings.OVERMOTION_SETTLE_SECONDS = orig_settle
            bm.close()

    def test_hand_like_geometry_triggers_overmotion_on_two_cameras(self):
        from service import settings

        bm = BoardManager(self.logger, [0, 1, 2], enable_dataset_staging=False)
        orig_settle = settings.OVERMOTION_SETTLE_SECONDS
        orig_motion_time = settings.MOTION_SUCCESS_TIME
        settings.OVERMOTION_SETTLE_SECONDS = 0.05
        settings.MOTION_SUCCESS_TIME = 0.01
        try:
            cams = list(bm.cameras.values())
            K = np.array([[1000.0, 0.0, 640.0], [0.0, 1000.0, 360.0], [0.0, 0.0, 1.0]], dtype=np.float32)
            bg = np.zeros((720, 1280, 3), dtype=np.uint8)
            # Wide blob (~5% of frame, <12% MAX_PERCENT_CHANGE, wide minor_std > 28px)
            hand_blob = bg.copy()
            cv2.circle(hand_blob, (640, 360), 115, (255, 255, 255), -1)

            for cam in cams:
                cam.configured = True
                cam.camera_matrix = K
                cam.rvec = np.array([0.0, 0.1, 0.0], dtype=np.float32)
                cam.tvec = np.array([0.0, 0.0, 2.0], dtype=np.float32)
                cam.clear_camera(frame=bg)
                cam.get_image = lambda f=bg: f

            # Put hand blob on 2 cameras, blank on 3rd
            cams[0].data["frame"] = hand_blob
            cams[1].data["frame"] = hand_blob
            cams[2].data["frame"] = bg

            _, sub_status = bm.subscribe("status", "test_hand_geom_status")
            _, sub_scores = bm.subscribe("scores", "test_hand_geom_scores")

            bm._handle_throw_cycle(cams)

            states = []
            while not sub_status.empty():
                states.append(sub_status.get_nowait().state)

            self.assertTrue(sub_scores.empty())
            self.assertIn(service_pb2.SystemStatus.OVERMOTION_DETECTED, states)
            self.assertEqual(states[-1], service_pb2.SystemStatus.IDLE)
        finally:
            settings.OVERMOTION_SETTLE_SECONDS = orig_settle
            settings.MOTION_SUCCESS_TIME = orig_motion_time
            bm.close()

    def test_triangulation_failed_state_and_nonblocking_hold(self):
        from service import settings
        import time

        bm = BoardManager(self.logger, [0, 1, 2], enable_dataset_staging=False)
        orig_hold = settings.TRIANGULATION_FAILED_HOLD_SECONDS
        orig_motion_time = settings.MOTION_SUCCESS_TIME
        settings.TRIANGULATION_FAILED_HOLD_SECONDS = 0.08
        settings.MOTION_SUCCESS_TIME = 0.01
        try:
            cams = list(bm.cameras.values())
            K = np.array([[1000.0, 0.0, 640.0], [0.0, 1000.0, 360.0], [0.0, 0.0, 1.0]], dtype=np.float32)
            bg = np.zeros((720, 1280, 3), dtype=np.uint8)
            # Small short streak (< DART_MIN_LENGTH_PX=80, < HAND_GEOMETRY_MIN_PIXELS=6000) -> fails valid dart, NOT hand-like
            small_streak = bg.copy()
            cv2.line(small_streak, (300, 300), (340, 320), (255, 255, 255), 5)

            for cam in cams:
                cam.configured = True
                cam.camera_matrix = K
                cam.rvec = np.array([0.0, 0.1, 0.0], dtype=np.float32)
                cam.tvec = np.array([0.0, 0.0, 2.0], dtype=np.float32)
                cam.clear_camera(frame=bg)
                cam.data["frame"] = small_streak
                cam.get_image = lambda f=bg: f

            _, sub_status = bm.subscribe("status", "test_tri_fail_status")
            bm._handle_throw_cycle(cams)

            self.assertEqual(bm.current_state, service_pb2.SystemStatus.TRIANGULATION_FAILED)

            # Wait past hold window and run one process_iteration with idle frames -> returns to IDLE
            time.sleep(0.10)
            bm.process_iteration()
            self.assertEqual(bm.current_state, service_pb2.SystemStatus.IDLE)

            states = []
            while not sub_status.empty():
                states.append(sub_status.get_nowait().state)
            self.assertIn(service_pb2.SystemStatus.TRIANGULATION_FAILED, states)
        finally:
            settings.TRIANGULATION_FAILED_HOLD_SECONDS = orig_hold
            settings.MOTION_SUCCESS_TIME = orig_motion_time
            bm.close()

    def test_benchmark_tier1_and_tier2_smoke(self):
        from service.benchmark import run_tier1_throughput_benchmark, run_tier2_stage_benchmark

        t1 = run_tier1_throughput_benchmark(num_cams=3, duration_s=0.2, width=640, height=360, downscale_width=320)
        self.assertGreater(t1["total_frames"], 0)
        self.assertGreater(t1["per_cam_fps_mean"], 0.0)

        t2 = run_tier2_stage_benchmark(iterations=2, num_cams=3, width=640, height=360, fallback_only=True, emit_debug_images=False)
        self.assertIn("dart_line_ms", t2["stages_ms"])
        self.assertGreater(t2["stages_ms"]["total_tier2_ms"]["p50"], 0.0)

    def test_v4l2_exposure_controls_applied(self):
        import struct
        from unittest.mock import patch
        from service.board_camera import (
            _VIDIOC_S_CTRL,
            _V4L2_CID_EXPOSURE_ABSOLUTE,
            _V4L2_CID_EXPOSURE_AUTO,
            _V4L2_CID_EXPOSURE_AUTO_PRIORITY,
            _resolve_v4l2_device_path,
            apply_v4l2_exposure_controls,
        )

        self.assertEqual(_resolve_v4l2_device_path(0), "/dev/video0")
        self.assertEqual(_resolve_v4l2_device_path("2"), "/dev/video2")
        self.assertEqual(_resolve_v4l2_device_path("/dev/v4l/by-path/usb-0"), "/dev/v4l/by-path/usb-0")
        self.assertIsNone(_resolve_v4l2_device_path("video.mp4"))

        calls = []

        def fake_ioctl(fd, req, buf):
            cid, val = struct.unpack("Ii", buf)
            calls.append((req, cid, val))
            return 0

        with (
            patch("service.board_camera.os.path.exists", return_value=True),
            patch("service.board_camera.os.open", return_value=42),
            patch("service.board_camera.os.close"),
            patch("service.board_camera.fcntl.ioctl", side_effect=fake_ioctl),
        ):
            applied = apply_v4l2_exposure_controls(0)

        self.assertEqual(applied["auto_exposure"], 1)
        self.assertEqual(applied["exposure_dynamic_framerate"], 0)
        self.assertEqual(applied["exposure_time_absolute"], 600)
        self.assertIn((_VIDIOC_S_CTRL, _V4L2_CID_EXPOSURE_AUTO, 1), calls)
        self.assertIn((_VIDIOC_S_CTRL, _V4L2_CID_EXPOSURE_AUTO_PRIORITY, 0), calls)
        self.assertIn((_VIDIOC_S_CTRL, _V4L2_CID_EXPOSURE_ABSOLUTE, 600), calls)

    def test_overmotion_settle_exits_after_permanent_brightness_shift(self):
        from service import settings

        bm = BoardManager(self.logger, [0, 1, 2], enable_dataset_staging=False)
        orig_settle = settings.OVERMOTION_SETTLE_SECONDS
        settings.OVERMOTION_SETTLE_SECONDS = 0.06
        try:
            cams = list(bm.cameras.values())
            _, sub_status = bm.subscribe("status", "test_perm_shift")

            class FakeAliveWorker:
                def is_alive(self):
                    return True

                def stop(self):
                    pass

                def join(self, timeout=None):
                    pass

            for cam in cams:
                cam.configured = True
                cam.worker = FakeAliveWorker()
                cam.data["frame"] = np.full((360, 640, 3), 180, dtype=np.uint8)
                cam._latest_status = {
                    "changed_pixels": 120000,
                    "percent_change": 52.0,
                    "motion_detected": False,
                    "overmotion_detected": True,
                    "frame_diff_percent": 0.05,  # consecutive frames are quiet
                    "timestamp_ms": 0,
                }

            quiet, is_over = cams[0].is_frame_quiet(0.5)
            self.assertTrue(quiet)
            self.assertTrue(is_over)

            bm._wait_for_overmotion_settle(cams)

            states = []
            while not sub_status.empty():
                states.append(sub_status.get_nowait().state)

            self.assertIn(service_pb2.SystemStatus.OVERMOTION_DETECTED, states)
            self.assertEqual(states[-1], service_pb2.SystemStatus.IDLE)
            self.assertFalse(cams[0]._latest_status["overmotion_detected"])
        finally:
            settings.OVERMOTION_SETTLE_SECONDS = orig_settle
            bm.close()


if __name__ == "__main__":
    unittest.main()
