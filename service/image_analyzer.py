import time
import cv2
import numpy as np

try:
    from . import service_pb2, settings
    from .line_finder import get_line_finder_strategy
except ImportError:
    import service_pb2
    import settings
    from line_finder import get_line_finder_strategy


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

        # 10. Run line finder if requested and motion/pixels detected
        if line_finder is None:
            line_finder = get_line_finder_strategy()

        res = line_finder.find_line(delta_image=thresh)

        if res is not None:
            if not res.failed and res.p1 is not None and res.p2 is not None:
                analysis_data.detected_dart_line.a.x = float(res.p1[0])
                analysis_data.detected_dart_line.a.y = float(res.p1[1])
                analysis_data.detected_dart_line.b.x = float(res.p2[0])
                analysis_data.detected_dart_line.b.y = float(res.p2[1])

            analysis_data.inlier_ratio = float(res.inlier_ratio)
            analysis_data.confidence = float(res.confidence)
            analysis_data.line_disagreement = bool(
                res.details.get("disagreement", False)
            )

            details = res.details or {}
            for cand in details.get("candidate_lines", []):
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
