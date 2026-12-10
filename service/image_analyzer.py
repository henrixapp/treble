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


_KERNEL_3X3 = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (3, 3))
_KERNEL_9X9 = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (9, 9))
_KERNEL_15X15 = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (15, 15))
_KERNEL_25X25 = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (25, 25))
_KERNEL_27X27 = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (27, 27))


def is_hand_like_geometry(
    thresh: np.ndarray | None,
    line_result: LineCandidateResult | None,
    changed_pixels: int,
) -> bool:
    """
    Returns True when a motion mask/fit exhibits non-dart (hand/arm) geometry:
    oversized line length, wide blobby foreground spread, or failed fit with large area.
    """
    if changed_pixels < settings.MIN_PIXEL_CHANGE:
        return False

    if (
        line_result is not None
        and not line_result.failed
        and line_result.p1 is not None
        and line_result.p2 is not None
    ):
        line_len = float(
            np.linalg.norm(
                np.asarray(line_result.p2, dtype=np.float32)
                - np.asarray(line_result.p1, dtype=np.float32)
            )
        )
        if line_len > settings.DART_MAX_LENGTH_PX:
            return True

    if changed_pixels < settings.HAND_GEOMETRY_MIN_PIXELS:
        return False

    if line_result is None or line_result.failed:
        return True

    if thresh is not None and thresh.size > 0:
        m = cv2.moments(thresh, binaryImage=True)
        m00 = m.get("m00", 0.0)
        if m00 > 1e-6:
            tr = m["mu20"] + m["mu02"]
            diff = m["mu20"] - m["mu02"]
            disc = float(np.sqrt(max(0.0, diff * diff + 4.0 * m["mu11"] * m["mu11"])))
            lambda_min = max(0.0, 0.5 * (tr - disc) / m00)
            minor_std = float(np.sqrt(lambda_min))
            if minor_std > settings.HAND_GEOMETRY_MAX_MINOR_STD_PX:
                return True

    return False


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
    ) -> tuple[np.ndarray | None, np.ndarray | None, np.ndarray | None, bool]:
        num_labels, labels, stats, _ = cv2.connectedComponentsWithStats(
            thresh, connectivity=8
        )
        if num_labels <= 1:
            return None, None, None, False

        h_img, w_img = thresh.shape[:2]
        areas = stats[1:, cv2.CC_STAT_AREA]
        main_label = 1 + int(np.argmax(areas))
        mx1, my1, mw, mh, _ = stats[main_label]
        mx2, my2 = mx1 + mw, my1 + mh

        pad = 32
        rx1 = max(0, int(mx1) - pad)
        ry1 = max(0, int(my1) - pad)
        rx2 = min(w_img, int(mx2) + pad)
        ry2 = min(h_img, int(my2) + pad)

        labels_roi = labels[ry1:ry2, rx1:rx2]
        raw_roi = raw_delta[ry1:ry2, rx1:rx2]

        dart_roi = np.where(labels_roi == main_label, np.uint8(255), np.uint8(0))
        clean_roi = np.where(
            (raw_roi >= min_delta_threshold) & (dart_roi > 0), np.uint8(255), np.uint8(0)
        )
        if cv2.countNonZero(clean_roi) < 10:
            clean_roi = dart_roi.copy()

        # Morphological Flight-Core Amputation on padded ROI (much faster than full-frame):
        # Close internal flight holes first, then open with a 27x27 disc to isolate the bulbous flight core.
        closed_roi = cv2.morphologyEx(
            dart_roi,
            cv2.MORPH_CLOSE,
            _KERNEL_15X15,
        )
        flight_roi = cv2.morphologyEx(
            closed_roi,
            cv2.MORPH_OPEN,
            _KERNEL_27X27,
        )
        shaft_roi = clean_roi.copy()
        flight_swallowed = False
        if cv2.countNonZero(flight_roi) > 0:
            flight_dilated = cv2.dilate(
                flight_roi,
                _KERNEL_9X9,
            )
            shaft_rem = cv2.bitwise_and(
                clean_roi, cv2.bitwise_not(flight_dilated)
            )
            nl, lb, st, _ = cv2.connectedComponentsWithStats(
                shaft_rem, connectivity=8
            )
            amputated = False
            if nl > 1:
                scores = [
                    np.hypot(
                        st[i, cv2.CC_STAT_WIDTH], st[i, cv2.CC_STAT_HEIGHT]
                    )
                    * np.sqrt(float(st[i, cv2.CC_STAT_AREA]))
                    for i in range(1, nl)
                ]
                best_idx = 1 + int(np.argmax(scores))
                best_diag = np.hypot(
                    st[best_idx, cv2.CC_STAT_WIDTH],
                    st[best_idx, cv2.CC_STAT_HEIGHT],
                )
                if st[best_idx, cv2.CC_STAT_AREA] >= 60 and best_diag >= 25.0:
                    amputated = True
                    shaft_roi = np.where(lb == best_idx, np.uint8(255), np.uint8(0))
                    sy_r, sx_r = np.where(shaft_roi > 0)
                    if len(sx_r) >= 4:
                        s_pts = np.column_stack(
                            (sx_r.astype(np.float32), sy_r.astype(np.float32))
                        )
                        lf = cv2.fitLine(
                            s_pts, cv2.DIST_HUBER, 0, 0.01, 0.01
                        ).flatten()
                        u0 = np.array([lf[0], lf[1]], dtype=np.float32)
                        n0 = np.array([-u0[1], u0[0]], dtype=np.float32)
                        m0 = np.array([lf[2], lf[3]], dtype=np.float32)
                        for i in range(1, nl):
                            if i == best_idx or st[i, cv2.CC_STAT_AREA] < 15:
                                continue
                            cy_i, cx_i = np.where(lb == i)
                            pts_i = np.column_stack(
                                (
                                    cx_i.astype(np.float32),
                                    cy_i.astype(np.float32),
                                )
                            )
                            ortho_d = np.abs((pts_i - m0) @ n0)
                            if (
                                float(np.median(ortho_d)) <= 4.5
                                and float(np.percentile(ortho_d, 90)) <= 12.0
                            ):
                                shaft_roi[lb == i] = 255
            if not amputated:
                flight_swallowed = True

        clean_mask = np.zeros((h_img, w_img), dtype=np.uint8)
        shaft_mask = np.zeros((h_img, w_img), dtype=np.uint8)
        flight_core = np.zeros((h_img, w_img), dtype=np.uint8)
        clean_mask[ry1:ry2, rx1:rx2] = clean_roi
        shaft_mask[ry1:ry2, rx1:rx2] = shaft_roi
        flight_core[ry1:ry2, rx1:rx2] = flight_roi

        # Collinear Barrel/Tip Segment Reunification across nearby components in thresh:
        # Only merges nearby islands if they lie collinearly along the shaft axis (rejecting side wire jitter)
        sy, sx = np.where(shaft_mask > 0)
        if len(sx) >= 4:
            s_pts = np.column_stack(
                (sx.astype(np.float32), sy.astype(np.float32))
            )
            lf = cv2.fitLine(s_pts, cv2.DIST_HUBER, 0, 0.01, 0.01).flatten()
            u0 = np.array([lf[0], lf[1]], dtype=np.float32)
            n0 = np.array([-u0[1], u0[0]], dtype=np.float32)
            m0 = np.array([lf[2], lf[3]], dtype=np.float32)
            for lbl in range(1, num_labels):
                if lbl == main_label:
                    continue
                x1, y1, w, h, area = stats[lbl]
                if area < 15:
                    continue
                dx = max(0, max(mx1 - (x1 + w), x1 - mx2))
                dy = max(0, max(my1 - (y1 + h), y1 - my2))
                if np.hypot(dx, dy) <= 25.0:
                    cy_i, cx_i = np.where(
                        (labels == lbl) & (raw_delta >= min_delta_threshold)
                    )
                    if len(cx_i) < 5:
                        cy_i, cx_i = np.where(labels == lbl)
                    pts_i = np.column_stack(
                        (cx_i.astype(np.float32), cy_i.astype(np.float32))
                    )
                    ortho_d = np.abs((pts_i - m0) @ n0)
                    if (
                        float(np.median(ortho_d)) <= 4.5
                        and float(np.percentile(ortho_d, 90)) <= 12.0
                    ):
                        shaft_mask[cy_i, cx_i] = 255
                        clean_mask[cy_i, cx_i] = 255

        return clean_mask, shaft_mask, flight_core, flight_swallowed

    @staticmethod
    def _compute_spine_weights(
        raw_delta: np.ndarray,
        ys: np.ndarray | None = None,
        xs: np.ndarray | None = None,
    ) -> np.ndarray:
        if ys is not None and xs is not None and len(xs) > 0:
            h_img, w_img = raw_delta.shape[:2]
            pad = 28
            x1 = max(0, int(xs.min()) - pad)
            y1 = max(0, int(ys.min()) - pad)
            x2 = min(w_img, int(xs.max()) + pad + 1)
            y2 = min(h_img, int(ys.max()) + pad + 1)
            roi = raw_delta[y1:y2, x1:x2]
            tophat = cv2.morphologyEx(roi, cv2.MORPH_TOPHAT, _KERNEL_25X25)
            w_roi = 0.7 * tophat.astype(np.float32) + 0.3 * roi.astype(np.float32)
            return w_roi[ys - y1, xs - x1]

        tophat = cv2.morphologyEx(raw_delta, cv2.MORPH_TOPHAT, _KERNEL_25X25)
        return 0.7 * tophat.astype(np.float32) + 0.3 * raw_delta.astype(np.float32)

    @staticmethod
    def _recover_tip_along_ray(
        raw_delta: np.ndarray,
        mean: np.ndarray,
        u: np.ndarray,
        n: np.ndarray,
        s_max: float,
        max_search_px: float = 40.0,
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
            is_strong = c_max >= 11.0 and c_max > f_mean + 5.0
            is_bridge = c_max >= 5.0 and c_max > f_mean + 2.0

            if is_strong:
                best_s_tip = s_probe
                gap_count = 0
            elif is_bridge:
                gap_count = max(0, gap_count - 1)
            else:
                gap_count += 1
                if gap_count > 24:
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

        clean_mask, shaft_mask, flight_core, flight_swallowed = (
            DartLineDetector._isolate_dart_component(
                raw_delta, thresh, min_delta_threshold=min_delta_threshold
            )
        )
        if (
            clean_mask is None
            or shaft_mask is None
            or not np.any(shaft_mask > 0)
        ):
            return LineCandidateResult(
                strategy_name=DartLineDetector.strategy_name,
                failed=True,
                fail_reason="Failed to isolate primary dart component",
            )

        ys, xs = np.where(shaft_mask > 0)
        if len(xs) < 2:
            return LineCandidateResult(
                strategy_name=DartLineDetector.strategy_name,
                failed=True,
                fail_reason=f"Insufficient foreground pixels ({len(xs)} < 2)",
            )

        pts = np.column_stack((xs.astype(np.float32), ys.astype(np.float32)))
        weights = np.maximum(
            DartLineDetector._compute_spine_weights(raw_delta, ys=ys, xs=xs), 1.0
        )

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

        major_std = float(np.sqrt(max(float(eigvals[-1]), 1e-6)))
        minor_std = float(np.sqrt(max(float(eigvals[0]), 1e-6)))
        aspect_ratio = float(major_std / minor_std)
        min_aspect = float(getattr(settings, "DART_MIN_ASPECT_RATIO", 3.0))
        if aspect_ratio < min_aspect or (flight_swallowed and aspect_ratio < min_aspect * 1.5):
            return LineCandidateResult(
                strategy_name=DartLineDetector.strategy_name,
                failed=True,
                fail_reason=(
                    f"Foreshortened or flight-swallowed dart view "
                    f"(aspect={aspect_ratio:.2f}, minor_std={minor_std:.1f}px, flight_swallowed={flight_swallowed})"
                ),
                details={
                    "foreshortened": True,
                    "aspect_ratio": aspect_ratio,
                    "major_std": major_std,
                    "minor_std": minor_std,
                    "flight_swallowed": flight_swallowed,
                },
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
            order = np.argsort(s_bins, kind="mergesort")
            s_bins_sorted = s_bins[order]
            s_sorted = s_coords[order]
            t_sorted = t_coords[order]
            w_sorted = weights[order]
            split_idx = np.flatnonzero(np.diff(s_bins_sorted)) + 1
            starts = np.concatenate(([0], split_idx))
            ends = np.concatenate((split_idx, [len(s_bins_sorted)]))

            all_slice_candidates = []
            slice_widths = []

            for a, b in zip(starts, ends):
                count_s = b - a
                if count_s < 1:
                    continue
                t_slice = t_sorted[a:b]
                w_slice = w_sorted[a:b]
                if count_s >= 5:
                    ts = np.sort(t_slice)
                    n_m1 = count_s - 1
                    f05 = 0.05 * n_m1
                    i05 = int(f05)
                    q05 = ts[i05] + (f05 - i05) * (ts[min(i05 + 1, n_m1)] - ts[i05])
                    f10 = 0.10 * n_m1
                    i10 = int(f10)
                    q10 = ts[i10] + (f10 - i10) * (ts[min(i10 + 1, n_m1)] - ts[i10])
                    f90 = 0.90 * n_m1
                    i90 = int(f90)
                    q90 = ts[i90] + (f90 - i90) * (ts[min(i90 + 1, n_m1)] - ts[i90])
                    f95 = 0.95 * n_m1
                    i95 = int(f95)
                    q95 = ts[i95] + (f95 - i95) * (ts[min(i95 + 1, n_m1)] - ts[i95])
                    width = float(q95 - q05) + 1.0
                    tc_mid = 0.5 * float(q10 + q90)
                else:
                    width = float(t_slice.max() - t_slice.min()) + 1.0
                    tc_mid = 0.5 * float(t_slice.min() + t_slice.max())

                w_soft = np.sqrt(np.maximum(w_slice, 1.0))
                tc_w = float(np.sum(t_slice * w_soft) / np.sum(w_soft))
                tc = 0.5 * tc_w + 0.5 * tc_mid
                sc = float(np.mean(s_sorted[a:b]))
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

        if flight_core is not None and cv2.countNonZero(flight_core) > 0:
            fy, fx = np.where(flight_core > 0)
            flight_center = np.array(
                [np.mean(fx), np.mean(fy)], dtype=np.float32
            )
            if float(np.dot(mean - flight_center, u)) < 0:
                u = -u
        elif len(slice_widths) >= 6:
            k = max(2, len(slice_widths) // 3)
            w_start = float(np.median(slice_widths[:k]))
            w_end = float(np.median(slice_widths[-k:]))
            if w_end > w_start * 1.5 and u[1] < 0.2:
                u = -u

        n = np.array([-u[1], u[0]], dtype=np.float32)
        all_ys, all_xs = np.where(clean_mask > 0)
        all_pts = np.column_stack(
            (all_xs.astype(np.float32), all_ys.astype(np.float32))
        )
        s_all = (all_pts - mean) @ u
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
        elongation_factor = min(1.0, aspect_ratio / 6.0)
        confidence = float(inlier_ratio * length_factor * elongation_factor)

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
                "aspect_ratio": aspect_ratio,
                "minor_std": minor_std,
                "flight_swallowed": flight_swallowed,
            },
        )


class ImageAnalyzer:
    """
    Stateless image analyzer for dartboard cameras.
    Processes input frames (current and reference/before frame) without storing internal state.
    """

    @staticmethod
    def compute_frame_diff_percent(
        frame_a: np.ndarray | None,
        frame_b: np.ndarray | None,
        downscale_width: int = 0,
        diff_threshold: int = 25,
    ) -> float:
        """Fast inter-frame percent change helper for dynamic settle-exit detection."""
        if frame_a is None or frame_b is None or frame_a.shape != frame_b.shape:
            return 0.0
        h, w = frame_a.shape[:2]
        if h == 0 or w == 0:
            return 0.0
        a_in, b_in = frame_a, frame_b
        if downscale_width > 0 and w > downscale_width:
            dh = max(1, int(round(h * (downscale_width / float(w)))))
            a_in = cv2.resize(frame_a, (downscale_width, dh), interpolation=cv2.INTER_LINEAR)
            b_in = cv2.resize(frame_b, (downscale_width, dh), interpolation=cv2.INTER_LINEAR)
        diff_3ch = cv2.absdiff(a_in, b_in)
        b_ch, g_ch, r_ch = cv2.split(diff_3ch)
        max_ch = cv2.max(cv2.max(b_ch, g_ch), r_ch)
        _, mask = cv2.threshold(max_ch, diff_threshold, 255, cv2.THRESH_BINARY)
        changed = int(cv2.countNonZero(mask))
        total = int(max_ch.shape[0] * max_ch.shape[1])
        return float((changed / total) * 100.0) if total > 0 else 0.0

    @staticmethod
    def analyze(
        cam_id: str,
        current_frame: np.ndarray | None,
        before_frame: np.ndarray | None,
        debug_sink=None,
        line_finder=None,
        find_lines: bool = True,
        emit_debug_images: bool = True,
        downscale_width: int = 0,
        fallback_only: bool = False,
        meta_out: dict | None = None,
        min_pixel_change_override: int | None = None,
        min_cc_area_override: int | None = None,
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

        orig_h, orig_w = current_frame.shape[:2]
        if orig_h * orig_w == 0:
            return analysis_data

        t_pre_start = time.perf_counter()
        curr_in = current_frame
        bef_in = before_frame
        min_pixel_change = (
            min_pixel_change_override
            if min_pixel_change_override is not None
            else settings.MIN_PIXEL_CHANGE
        )

        if not find_lines and downscale_width > 0 and orig_w > downscale_width:
            scale = downscale_width / float(orig_w)
            dh = max(1, int(round(orig_h * scale)))
            curr_in = cv2.resize(
                current_frame, (downscale_width, dh), interpolation=cv2.INTER_LINEAR
            )
            bef_in = cv2.resize(
                before_frame, (downscale_width, dh), interpolation=cv2.INTER_LINEAR
            )
            if min_pixel_change_override is None:
                min_pixel_change = max(
                    1, int(round(settings.MIN_PIXEL_CHANGE * (scale * scale)))
                )

        total_pixels = curr_in.shape[0] * curr_in.shape[1]

        # 1. Pre-smoothing to suppress sub-pixel wire jitter
        ref_blur = cv2.GaussianBlur(bef_in, (5, 5), 0)
        curr_blur = cv2.GaussianBlur(curr_in, (5, 5), 0)

        # 2. Multi-channel BGR absolute difference & channel-wise max (OpenCV C++ SIMD)
        frame_delta_3ch = cv2.absdiff(ref_blur, curr_blur)
        b_ch, g_ch, r_ch = cv2.split(frame_delta_3ch)
        frame_delta = cv2.max(cv2.max(b_ch, g_ch), r_ch)
        raw_delta = frame_delta.copy() if find_lines else None

        # 3. Noise floor thresholding (< 25)
        _, frame_delta = cv2.threshold(frame_delta, 24, 255, cv2.THRESH_TOZERO)

        # 4. Morphological opening (3x3)
        frame_delta = cv2.morphologyEx(frame_delta, cv2.MORPH_OPEN, _KERNEL_3X3)

        # 5. Median noise filtering
        frame_delta = cv2.medianBlur(frame_delta, 3)

        # 6. Binary thresholding (> 30)
        _, thresh = cv2.threshold(frame_delta, 30, 255, cv2.THRESH_BINARY)

        # 7. Vectorized connected component filtering (< 25 area, scaled in Tier 1)
        if min_cc_area_override is not None:
            min_cc_area = min_cc_area_override
        elif total_pixels != orig_h * orig_w:
            min_cc_area = max(
                4, int(round(25 * (total_pixels / float(orig_h * orig_w))))
            )
        else:
            min_cc_area = 25
        num_labels, labels, stats, _ = cv2.connectedComponentsWithStats(
            thresh, connectivity=8
        )
        if num_labels > 1:
            keep = np.zeros(num_labels, dtype=np.uint8)
            keep[1:] = np.where(stats[1:, cv2.CC_STAT_AREA] >= min_cc_area, 255, 0)
            thresh = keep[labels]

        # 8. Dilate binary mask
        thresh = cv2.dilate(thresh, None, iterations=2)
        t_pre_end = time.perf_counter()

        # Emit intermediate debug frames via debug_sink if provided and requested
        t_dbg_start = t_pre_end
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
        t_dbg_end = time.perf_counter()

        # 9. Compute motion metrics
        changed_pixels = int(cv2.countNonZero(thresh))
        percent_change = float((changed_pixels / total_pixels) * 100)

        is_motion = (changed_pixels > min_pixel_change) and (
            percent_change < settings.MAX_PERCENT_CHANGE
        )
        is_over_motion = settings.MAX_PERCENT_CHANGE < percent_change

        analysis_data.changed_pixels = changed_pixels
        analysis_data.percent_change = percent_change
        analysis_data.motion_detected = is_motion and not is_over_motion

        if meta_out is not None:
            meta_out["frame_delta"] = frame_delta
            meta_out["hand_like"] = False
            meta_out["timings"] = {
                "preprocess_ms": (t_pre_end - t_pre_start) * 1000.0,
                "debug_encode_ms": (t_dbg_end - t_dbg_start) * 1000.0,
                "dart_line_ms": 0.0,
                "ensemble_ms": 0.0,
            }

        if is_over_motion or not find_lines or not (is_motion or changed_pixels > 0):
            return analysis_data

        # 10. Run DartLineDetector first, and line finder either always or as fallback
        t_spine_start = time.perf_counter()
        spine_res = DartLineDetector.detect(raw_delta=raw_delta, thresh=thresh)
        t_spine_end = time.perf_counter()

        spine_valid = (
            spine_res is not None
            and not spine_res.failed
            and spine_res.p1 is not None
            and spine_res.p2 is not None
        )

        spine_foreshortened = bool(
            spine_res is not None
            and spine_res.failed
            and spine_res.details.get("foreshortened", False)
        )

        res = None
        t_ens_start = t_spine_end
        should_run_ensemble = (not spine_foreshortened) and (
            (not fallback_only)
            or (not spine_valid)
            or (spine_res.confidence < settings.LINE_FINDER_FALLBACK_CONFIDENCE)
        )
        if should_run_ensemble:
            if line_finder is None:
                line_finder = get_line_finder_strategy()
            res = line_finder.find_line(delta_image=thresh)
        t_ens_end = time.perf_counter()

        res_valid = (
            res is not None
            and not res.failed
            and res.p1 is not None
            and res.p2 is not None
        )

        primary = spine_res if spine_valid else res
        if meta_out is not None:
            meta_out["hand_like"] = is_hand_like_geometry(
                thresh=thresh, line_result=primary, changed_pixels=changed_pixels
            )
            meta_out["timings"]["dart_line_ms"] = (t_spine_end - t_spine_start) * 1000.0
            meta_out["timings"]["ensemble_ms"] = (t_ens_end - t_ens_start) * 1000.0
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
