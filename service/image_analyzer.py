import time
import cv2
import numpy as np

try:
    from . import service_pb2, settings
    from .line_finder import LineCandidateResult, get_line_finder_strategy
except ImportError:
    import service_pb2
    import settings
    from line_finder import LineCandidateResult, get_line_finder_strategy


class DartLineDetector:
    """
    Stateless detector that extracts the 2D Dart Spine (flight tail `p1` to Tip Point `p2`)
    by combining Morphological Top-Hat ridge weighting, 2-pass orthogonal width-gated slice
    centroid fitting with Huber loss, and ray-guided low-contrast steel tip recovery.
    """

    strategy_name: str = "dart_spine"

    @staticmethod
    def _isolate_dart_component(
        raw_delta: np.ndarray,
        thresh: np.ndarray,
        min_delta_threshold: int = 22,
    ) -> tuple[np.ndarray | None, np.ndarray | None]:
        num_labels, labels, stats, _ = cv2.connectedComponentsWithStats(
            thresh, connectivity=8
        )
        if num_labels <= 1:
            return None, None

        areas = stats[1:, cv2.CC_STAT_AREA]
        main_label = 1 + int(np.argmax(areas))
        mx1, my1, mw, mh, _ = stats[main_label]
        mx2, my2 = mx1 + mw, my1 + mh

        dart_mask = (labels == main_label).astype(np.uint8) * 255
        for lbl in range(1, num_labels):
            if lbl == main_label:
                continue
            x1, y1, w, h, _ = stats[lbl]
            x2, y2 = x1 + w, y1 + h
            dx = max(0, max(mx1 - x2, x1 - mx2))
            dy = max(0, max(my1 - y2, y1 - my2))
            if np.hypot(dx, dy) <= 35.0:
                dart_mask[labels == lbl] = 255

        search_kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (9, 9))
        search_mask = cv2.dilate(dart_mask, search_kernel)
        clean_mask = (
            (raw_delta >= min_delta_threshold) & (search_mask > 0)
        ).astype(np.uint8) * 255
        if cv2.countNonZero(clean_mask) < 10:
            clean_mask = dart_mask

        return dart_mask, clean_mask

    @staticmethod
    def _compute_spine_weights(raw_delta: np.ndarray) -> np.ndarray:
        kernel_th = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (25, 25))
        tophat = cv2.morphologyEx(raw_delta, cv2.MORPH_TOPHAT, kernel_th)
        return 0.7 * tophat.astype(np.float32) + 0.3 * raw_delta.astype(np.float32)

    @staticmethod
    def _recover_tip_along_ray(
        raw_delta: np.ndarray,
        mean: np.ndarray,
        u: np.ndarray,
        n: np.ndarray,
        s_max: float,
        max_search_px: float = 25.0,
    ) -> float:
        h_img, w_img = raw_delta.shape[:2]
        best_s_tip = s_max
        gap_count = 0

        for ds in np.arange(0.5, max_search_px + 0.5, 0.5):
            s_probe = s_max + float(ds)
            center_pt = mean + s_probe * u
            cx, cy = float(center_pt[0]), float(center_pt[1])
            if not (2.0 <= cx < w_img - 2.0 and 2.0 <= cy < h_img - 2.0):
                break

            corridor_vals = []
            for dt in (-2.0, -1.0, 0.0, 1.0, 2.0):
                px = int(round(cx + dt * float(n[0])))
                py = int(round(cy + dt * float(n[1])))
                if 0 <= px < w_img and 0 <= py < h_img:
                    corridor_vals.append(float(raw_delta[py, px]))

            flank_vals = []
            for dt in (-9.0, -7.0, -5.0, 5.0, 7.0, 9.0):
                px = int(round(cx + dt * float(n[0])))
                py = int(round(cy + dt * float(n[1])))
                if 0 <= px < w_img and 0 <= py < h_img:
                    flank_vals.append(float(raw_delta[py, px]))

            c_max = max(corridor_vals) if corridor_vals else 0.0
            f_mean = float(np.mean(flank_vals)) if flank_vals else 0.0
            if c_max >= 18.0 and c_max > f_mean + 12.0:
                best_s_tip = s_probe
                gap_count = 0
            else:
                gap_count += 1
                if gap_count > 16:
                    break

        return best_s_tip

    @staticmethod
    def detect(
        raw_delta: np.ndarray | None = None,
        thresh: np.ndarray | None = None,
        max_shaft_width: float = 26.0,
        distance_threshold: float = settings.RANSAC_DISTANCE_THRESHOLD_PX,
        min_delta_threshold: int = 22,
    ) -> LineCandidateResult:
        if raw_delta is None and thresh is None:
            return LineCandidateResult(
                strategy_name=DartLineDetector.strategy_name,
                failed=True,
                fail_reason="No raw_delta or threshold mask provided",
            )

        if thresh is None:
            _, thresh = cv2.threshold(
                raw_delta,
                settings.MIN_DART_DELTA_THRESHOLD,
                255,
                cv2.THRESH_BINARY,
            )
        if raw_delta is None:
            raw_delta = thresh

        if not np.any(thresh > 0):
            return LineCandidateResult(
                strategy_name=DartLineDetector.strategy_name,
                failed=True,
                fail_reason="No foreground pixels in threshold mask",
            )

        _, clean_mask = DartLineDetector._isolate_dart_component(
            raw_delta, thresh, min_delta_threshold=min_delta_threshold
        )
        if clean_mask is None or not np.any(clean_mask > 0):
            return LineCandidateResult(
                strategy_name=DartLineDetector.strategy_name,
                failed=True,
                fail_reason="Failed to isolate primary dart component",
            )

        ys, xs = np.where(clean_mask > 0)
        if len(xs) < 2:
            return LineCandidateResult(
                strategy_name=DartLineDetector.strategy_name,
                failed=True,
                fail_reason=f"Insufficient foreground pixels ({len(xs)} < 2)",
            )

        pts = np.column_stack((xs.astype(np.float32), ys.astype(np.float32)))
        spine_weight = DartLineDetector._compute_spine_weights(raw_delta)
        weights = np.maximum(spine_weight[ys, xs], 1.0)

        w_norm = weights / float(np.sum(weights))
        mean = np.sum(pts * w_norm[:, None], axis=0)
        centered = pts - mean
        cov = (centered * w_norm[:, None]).T @ centered
        eigvals, eigvecs = np.linalg.eigh(cov)
        if float(eigvals[-1]) <= 1e-6:
            return LineCandidateResult(
                strategy_name=DartLineDetector.strategy_name,
                failed=True,
                fail_reason="Degenerate covariance in foreground points",
            )

        u = eigvecs[:, -1].astype(np.float32)
        if u[1] < 0:
            u = -u

        slice_centroids: list[np.ndarray] = []
        slice_widths: list[float] = []

        for pass_idx in range(2):
            n = np.array([-u[1], u[0]], dtype=np.float32)
            rel = pts - mean
            s_coords = rel @ u
            t_coords = rel @ n

            s_bins = np.round(s_coords).astype(np.int32)
            unique_s = np.unique(s_bins)

            all_slice_candidates = []
            slice_widths = []

            for sb in unique_s:
                mask_s = s_bins == sb
                count_s = int(np.count_nonzero(mask_s))
                if count_s < 1:
                    continue
                t_slice = t_coords[mask_s]
                w_slice = weights[mask_s]
                if count_s >= 5:
                    width = (
                        float(
                            np.percentile(t_slice, 95)
                            - np.percentile(t_slice, 5)
                        )
                        + 1.0
                    )
                    tc_mid = 0.5 * float(
                        np.percentile(t_slice, 10) + np.percentile(t_slice, 90)
                    )
                else:
                    width = float(t_slice.max() - t_slice.min()) + 1.0
                    tc_mid = 0.5 * float(t_slice.min() + t_slice.max())

                w_soft = np.sqrt(np.maximum(w_slice, 1.0))
                tc_w = float(np.sum(t_slice * w_soft) / np.sum(w_soft))
                tc = 0.5 * tc_w + 0.5 * tc_mid
                sc = float(np.mean(s_coords[mask_s]))
                pt_2d = mean + sc * u + tc * n

                slice_widths.append(width)
                all_slice_candidates.append((width, pt_2d))

            slice_centroids = [
                pt for width, pt in all_slice_candidates if width <= max_shaft_width
            ]
            if len(slice_centroids) < 4 and all_slice_candidates:
                adaptive_limit = float(np.percentile(slice_widths, 60))
                slice_centroids = [
                    pt
                    for width, pt in all_slice_candidates
                    if width <= max(max_shaft_width, adaptive_limit)
                ]

            if len(slice_centroids) >= 2:
                c_arr = np.array(slice_centroids, dtype=np.float32)
                if pass_idx == 1 and len(c_arr) >= 4:
                    dist_c = np.abs((c_arr - mean) @ n)
                    inlier_c = dist_c <= max(2.5, distance_threshold)
                    if int(np.count_nonzero(inlier_c)) >= 4:
                        c_arr = c_arr[inlier_c]
                line_fit = cv2.fitLine(
                    c_arr, cv2.DIST_HUBER, 0, 0.01, 0.01
                ).flatten()
                u = np.array([line_fit[0], line_fit[1]], dtype=np.float32)
                if u[1] < 0:
                    u = -u
                mean = np.array([line_fit[2], line_fit[3]], dtype=np.float32)

        if len(slice_centroids) < 2:
            return LineCandidateResult(
                strategy_name=DartLineDetector.strategy_name,
                failed=True,
                fail_reason="Insufficient axial slices for line fit",
            )

        if len(slice_widths) >= 6:
            k = max(2, len(slice_widths) // 3)
            w_start = float(np.median(slice_widths[:k]))
            w_end = float(np.median(slice_widths[-k:]))
            if w_end > w_start * 1.5 and u[1] < 0.2:
                u = -u

        n = np.array([-u[1], u[0]], dtype=np.float32)
        s_all = (pts - mean) @ u
        s_min = float(s_all.min())
        s_max = float(s_all.max())

        best_s_tip = DartLineDetector._recover_tip_along_ray(
            raw_delta, mean, u, n, s_max
        )

        p1 = (mean + s_min * u).astype(float)
        p2 = (mean + best_s_tip * u).astype(float)

        c_arr = np.array(slice_centroids, dtype=np.float32)
        dists = np.abs((c_arr - mean) @ n)
        inliers = dists <= distance_threshold
        inlier_count = int(np.sum(inliers))
        inlier_ratio = float(inlier_count / len(c_arr))
        length_factor = min(1.0, float(len(c_arr)) / 20.0)
        confidence = float(inlier_ratio * length_factor)

        return LineCandidateResult(
            p1=p1,
            p2=p2,
            inlier_ratio=inlier_ratio,
            confidence=confidence,
            strategy_name=DartLineDetector.strategy_name,
            failed=False,
            fail_reason="",
            details={
                "tip_point": p2,
                "num_points": int(len(pts)),
                "num_slices": int(len(c_arr)),
                "inlier_count": inlier_count,
                "tip_extension_px": float(best_s_tip - s_max),
            },
        )


class ImageAnalyzer:
    """
    Stateless image analyzer for dartboard cameras.
    Processes input frames (current and reference/before frame) without storing internal state.
    """

    @staticmethod
    def analyze(
        cam_id: str,
        current_frame: np.ndarray | None,
        before_frame: np.ndarray | None,
        debug_sink=None,
        line_finder=None,
        find_lines: bool = True,
        emit_debug_images: bool = True,
    ) -> service_pb2.CameraAnalysisData:
        timestamp_ms = int(time.time() * 1000)
        analysis_data = service_pb2.CameraAnalysisData(
            cam_id=str(cam_id),
            timestamp_ms=timestamp_ms,
            motion_detected=False,
            changed_pixels=0,
            percent_change=0.0,
            confidence=0.0,
            inlier_ratio=0.0,
            line_disagreement=False,
        )

        if current_frame is None or before_frame is None:
            return analysis_data

        if current_frame.shape != before_frame.shape:
            return analysis_data

        total_pixels = current_frame.shape[0] * current_frame.shape[1]
        if total_pixels == 0:
            return analysis_data

        # 1. Pre-smoothing to suppress sub-pixel wire jitter
        ref_blur = cv2.GaussianBlur(before_frame, (5, 5), 0)
        curr_blur = cv2.GaussianBlur(current_frame, (5, 5), 0)

        # 2. Multi-channel BGR absolute difference & channel-wise max
        frame_delta_3ch = cv2.absdiff(ref_blur, curr_blur)
        frame_delta = np.max(frame_delta_3ch, axis=2)
        raw_delta = frame_delta.copy()

        # 3. Noise floor thresholding (< 25)
        frame_delta[frame_delta < 25] = 0

        # 4. Morphological opening (3x3)
        kernel_3x3 = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (3, 3))
        frame_delta = cv2.morphologyEx(frame_delta, cv2.MORPH_OPEN, kernel_3x3)

        # 5. Median noise filtering
        frame_delta = cv2.medianBlur(frame_delta, 3)

        # 6. Binary thresholding (> 30)
        thresh = cv2.threshold(frame_delta, 30, 255, cv2.THRESH_BINARY)[1]

        # 7. Connected component filtering (< 25 area)
        num_labels, labels, stats, _ = cv2.connectedComponentsWithStats(
            thresh, connectivity=8
        )
        for i in range(1, num_labels):
            if stats[i, cv2.CC_STAT_AREA] < 25:
                thresh[labels == i] = 0

        # 8. Dilate binary mask
        thresh = cv2.dilate(thresh, None, iterations=2)

        # Emit intermediate debug frames via debug_sink if provided and requested
        if debug_sink is not None and emit_debug_images:
            try:
                curr_frame = debug_sink("current", current_frame)
                if curr_frame is not None:
                    analysis_data.images.append(curr_frame)
                info_delta = debug_sink("delta", frame_delta)
                if info_delta is not None:
                    analysis_data.images.append(info_delta)
                info_thresh = debug_sink("thresh", thresh)
                if info_thresh is not None:
                    analysis_data.images.append(info_thresh)
            except Exception:
                pass

        # 9. Compute motion metrics
        changed_pixels = int(cv2.countNonZero(thresh))
        percent_change = float((changed_pixels / total_pixels) * 100)

        is_motion = (changed_pixels > settings.MIN_PIXEL_CHANGE) and (
            percent_change < settings.MAX_PERCENT_CHANGE
        )
        is_over_motion = settings.MAX_PERCENT_CHANGE < percent_change

        analysis_data.changed_pixels = changed_pixels
        analysis_data.percent_change = percent_change
        analysis_data.motion_detected = is_motion and not is_over_motion
        if is_over_motion or not find_lines or not (is_motion or changed_pixels > 0):
            return analysis_data

        # 10. Run DartLineDetector and line finder if requested and motion/pixels detected
        spine_res = DartLineDetector.detect(raw_delta=raw_delta, thresh=thresh)

        if line_finder is None:
            line_finder = get_line_finder_strategy()

        res = line_finder.find_line(delta_image=thresh)

        spine_valid = (
            spine_res is not None
            and not spine_res.failed
            and spine_res.p1 is not None
            and spine_res.p2 is not None
        )
        res_valid = (
            res is not None
            and not res.failed
            and res.p1 is not None
            and res.p2 is not None
        )

        primary = spine_res if spine_valid else res
        if primary is not None:
            if not primary.failed and primary.p1 is not None and primary.p2 is not None:
                analysis_data.detected_dart_line.a.x = float(primary.p1[0])
                analysis_data.detected_dart_line.a.y = float(primary.p1[1])
                analysis_data.detected_dart_line.b.x = float(primary.p2[0])
                analysis_data.detected_dart_line.b.y = float(primary.p2[1])

            analysis_data.inlier_ratio = float(primary.inlier_ratio)
            analysis_data.confidence = float(primary.confidence)

        disagreement = bool(
            res.details.get("disagreement", False)
            if (res is not None and res.details)
            else False
        )
        if spine_valid and res_valid:
            v_spine = np.asarray(spine_res.p2, dtype=float) - np.asarray(
                spine_res.p1, dtype=float
            )
            v_res = np.asarray(res.p2, dtype=float) - np.asarray(res.p1, dtype=float)
            n_spine = float(np.linalg.norm(v_spine))
            n_res = float(np.linalg.norm(v_res))
            if n_spine > 1e-6 and n_res > 1e-6:
                cos_ang = min(
                    1.0, abs(float(np.dot(v_spine, v_res)) / (n_spine * n_res))
                )
                angle_deg = float(np.degrees(np.arccos(cos_ang)))
                tip_dist = min(
                    float(
                        np.linalg.norm(
                            np.asarray(spine_res.p2, dtype=float)
                            - np.asarray(res.p2, dtype=float)
                        )
                    ),
                    float(
                        np.linalg.norm(
                            np.asarray(spine_res.p2, dtype=float)
                            - np.asarray(res.p1, dtype=float)
                        )
                    ),
                )
                if angle_deg > 5.0 or tip_dist > 10.0:
                    disagreement = True

        analysis_data.line_disagreement = disagreement

        all_candidates = []
        if spine_res is not None:
            all_candidates.append(
                {
                    "strategy_name": spine_res.strategy_name,
                    "p1": spine_res.p1,
                    "p2": spine_res.p2,
                    "confidence": spine_res.confidence,
                    "tip_point": (
                        spine_res.details.get("tip_point", spine_res.p2)
                        if spine_res.p2 is not None
                        else None
                    ),
                    "failed": spine_res.failed,
                    "fail_reason": spine_res.fail_reason,
                }
            )
        if res is not None:
            details = res.details or {}
            all_candidates.extend(details.get("candidate_lines", []))

        for cand in all_candidates:
            p1 = cand.get("p1")
            p2 = cand.get("p2")
            tip_pt = cand.get("tip_point")
            tip_coord = (
                service_pb2.Coordinate(
                    x=float(tip_pt[0]), y=float(tip_pt[1])
                )
                if tip_pt is not None
                else None
            )
            line_obj = (
                service_pb2.Line(
                    a=service_pb2.Coordinate(
                        x=float(p1[0]), y=float(p1[1])
                    ),
                    b=service_pb2.Coordinate(
                        x=float(p2[0]), y=float(p2[1])
                    ),
                )
                if p1 is not None and p2 is not None
                else None
            )
            named_line = service_pb2.NamedLine(
                strategy_name=cand.get("strategy_name", ""),
                line=line_obj,
                confidence=float(cand.get("confidence", 0.0)),
                tip_point=tip_coord,
                failed=bool(cand.get("failed", False)),
                fail_reason=str(cand.get("fail_reason", "")),
            )
            analysis_data.candidate_lines.append(named_line)

        return analysis_data
