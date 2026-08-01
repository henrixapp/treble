import json
import os
import cv2
import numpy as np
from google.protobuf.json_format import Parse

try:
    from . import service_pb2, settings
    from .line_finder import get_line_finder_strategy
    from .utils import darts
    from .utils.debug_storage import save_debug_frame
    from .utils.fs import load_file_json, load_file_np, save_file_json, save_file_np
except ImportError:
    import service_pb2
    import settings
    from line_finder import get_line_finder_strategy
    from utils import darts
    from utils.debug_storage import save_debug_frame
    from utils.fs import load_file_json, load_file_np, save_file_json, save_file_np



class DartCamera(object):
    def __init__(self, slot_id: str, v4l2_device: int | str, logger):
        self.slot_id = str(slot_id)
        self.cam_id = str(slot_id)
        self.v4l2_device = v4l2_device
        self.logger = logger
        self.stream = cv2.VideoCapture(v4l2_device, cv2.CAP_V4L2)
        if not self.stream.isOpened():
            self.logger.error(f"CAMERA {v4l2_device} (slot {slot_id}) not opened")
        self.stream.set(cv2.CAP_PROP_FRAME_WIDTH, settings.CAMERA_WIDTH)  # 640
        self.stream.set(cv2.CAP_PROP_FRAME_HEIGHT, settings.CAMERA_HEIGHT)  # 480

        (self.grabbed, self.frame) = self.stream.read()

        # Initialize camera's global data structure
        if self.grabbed:
            self.h, self.w, _ = self.frame.shape
        else:
            self.h, self.w = settings.CAMERA_HEIGHT, settings.CAMERA_WIDTH
            logger.error(f"CAMERA {v4l2_device} (slot {slot_id}) failed")

        self.data = {
            "frame_delta": np.zeros((self.h, self.w), dtype=np.uint8),
            "frame": None,
            "motion_detected": False,
            "ref_frame_float": None,
            "total_pixels": 0,
        }

        self.safe_slot = str(slot_id).replace("/", "_").replace(":", "_")

        self.camera_matrix = load_file_np(
            f"{settings.CONFIG_DIR}/cam_{self.safe_slot}.mtx.npy"
        )
        if self.camera_matrix is None:
            self.camera_matrix = load_file_np(
                f"{settings.CONFIG_DIR}/cam{slot_id}.mtx.npy"
            )

        self.dist_coeffs = load_file_np(
            f"{settings.CONFIG_DIR}/cam_{self.safe_slot}.dist.npy"
        )
        if self.dist_coeffs is None:
            self.dist_coeffs = load_file_np(
                f"{settings.CONFIG_DIR}/cam{slot_id}.dist.npy"
            )

        tvec_raw = load_file_np(f"{settings.CONFIG_DIR}/cam_{self.safe_slot}.tvec.npy")
        if tvec_raw is None:
            tvec_raw = load_file_np(f"{settings.CONFIG_DIR}/cam{slot_id}.tvec.npy")

        rvec_raw = load_file_np(f"{settings.CONFIG_DIR}/cam_{self.safe_slot}.rvec.npy")
        if rvec_raw is None:
            rvec_raw = load_file_np(f"{settings.CONFIG_DIR}/cam{slot_id}.rvec.npy")

        self.tvec = tvec_raw[0] if tvec_raw is not None else None
        self.rvec = rvec_raw[0] if rvec_raw is not None else None
        self.current_dart_line = None
        self.line_finder = get_line_finder_strategy()
        self.current_dart_inlier_ratio = 0.0
        self.current_dart_disagreement = False
        self.current_dart_confidence = 0.0
        self.current_dart_details = {}
        self.last_debug_image_id = ""
        self.configured = (
            self.camera_matrix is not None and self.dist_coeffs is not None
        )
        self.camera_config = load_file_json(
            f"{settings.CONFIG_DIR}/cam_{self.safe_slot}.cfg.json"
        )
        if self.camera_config is None:
            self.camera_config = load_file_json(
                f"{settings.CONFIG_DIR}/cam{slot_id}.cfg.json"
            )
        if self.camera_config is not None:
            self.camera_config = Parse(
                json.dumps(self.camera_config), service_pb2.CameraConfig()
            )
            self.camera_config.cam_id = self.cam_id

    def grab_frame(self):
        if self.stream and self.stream.isOpened():
            return self.stream.grab()
        return False

    def retrieve_frame(self):
        if self.stream and self.stream.isOpened():
            (self.grabbed, frame) = self.stream.retrieve()
            return frame
        self.grabbed = False
        return None

    def get_image(self):
        if self.stream and self.stream.isOpened():
            (self.grabbed, frame) = self.stream.read()
            return frame
        self.grabbed = False
        return None

    def has_valid_dart(self) -> bool:
        if not self.configured or self.rvec is None or self.tvec is None:
            return False
        if self.current_dart_line is None:
            return False
        dist = np.linalg.norm(
            self.current_dart_line[0] - self.current_dart_line[1]
        )
        return settings.DART_MIN_LENGTH_PX <= dist <= settings.DART_MAX_LENGTH_PX

    def capture_debug_images(self):
        if self.data.get("frame") is None:
            return []
        images = []
        if not os.path.exists(settings.DEBUG_DIR):
            os.makedirs(settings.DEBUG_DIR, exist_ok=True)

        raw_img = self.data["frame"].copy()
        cv2.imwrite(f"{settings.DEBUG_DIR}/cam_{self.safe_slot}_raw.png", raw_img)
        raw_img_id = save_debug_frame(raw_img, prefix=f"cam_{self.safe_slot}_raw")
        self.last_debug_image_id = raw_img_id
        images.append(
            service_pb2.DebugImageInfo(
                cam_id=self.cam_id,
                image_id=raw_img_id,
                image_type="raw",
                label=f"Cam {self.cam_id} (Raw)",
                width=self.w,
                height=self.h,
            )
        )

        if self.data.get("frame_delta") is not None:
            delta_img = self.data["frame_delta"]
            cv2.imwrite(
                f"{settings.DEBUG_DIR}/cam_{self.safe_slot}_delta.png",
                delta_img,
            )
            delta_img_id = save_debug_frame(
                delta_img, prefix=f"cam_{self.safe_slot}_delta"
            )
            images.append(
                service_pb2.DebugImageInfo(
                    cam_id=self.cam_id,
                    image_id=delta_img_id,
                    image_type="delta",
                    label=f"Cam {self.cam_id} (Delta)",
                    width=self.w,
                    height=self.h,
                )
            )

        if self.data.get("frame_thresh") is not None:
            thresh_img = self.data["frame_thresh"]
            cv2.imwrite(
                f"{settings.DEBUG_DIR}/cam_{self.safe_slot}_thresh.png",
                thresh_img,
            )
            thresh_img_id = save_debug_frame(
                thresh_img, prefix=f"cam_{self.safe_slot}_thresh"
            )
            images.append(
                service_pb2.DebugImageInfo(
                    cam_id=self.cam_id,
                    image_id=thresh_img_id,
                    image_type="thresh",
                    label=f"Cam {self.cam_id} (Thresh)",
                    width=self.w,
                    height=self.h,
                )
            )

        return images

    def get_camera_debug_data(self):
        detected_line = None
        if self.current_dart_line is not None:
            line_p1, line_p2 = self.current_dart_line
            detected_line = service_pb2.Line(
                a=service_pb2.Coordinate(x=float(line_p1[0]), y=float(line_p1[1])),
                b=service_pb2.Coordinate(x=float(line_p2[0]), y=float(line_p2[1])),
            )

        projected_wires = []
        if self.camera_matrix is not None and self.rvec is not None and self.tvec is not None:
            angle = 9
            points = [np.array([0.0, 0.0, 0.0])]
            for j in range(20):
                angle += 18
                point = np.array(
                    [np.sin(np.deg2rad(angle)), -np.cos(np.deg2rad(angle)), 0.0]
                )
                points.append(point)
            img_points, _ = cv2.projectPoints(
                np.array(points),
                self.rvec,
                self.tvec,
                self.camera_matrix,
                self.dist_coeffs,
            )
            center_pt = img_points[0].ravel()
            for j in range(20):
                outer_pt = img_points[1 + j].ravel()
                projected_wires.append(
                    service_pb2.Line(
                        a=service_pb2.Coordinate(x=float(center_pt[0]), y=float(center_pt[1])),
                        b=service_pb2.Coordinate(x=float(outer_pt[0]), y=float(outer_pt[1])),
                    )
                )

        named_lines = []
        details = getattr(self, "current_dart_details", {})
        for cand in details.get("candidate_lines", []):
            p1 = cand.get("p1")
            p2 = cand.get("p2")
            tip_pt = cand.get("tip_point")
            tip_coord = (
                service_pb2.Coordinate(x=float(tip_pt[0]), y=float(tip_pt[1]))
                if tip_pt is not None
                else None
            )
            line_obj = (
                service_pb2.Line(
                    a=service_pb2.Coordinate(x=float(p1[0]), y=float(p1[1])),
                    b=service_pb2.Coordinate(x=float(p2[0]), y=float(p2[1])),
                )
                if p1 is not None and p2 is not None
                else None
            )
            named_lines.append(
                service_pb2.NamedLine(
                    strategy_name=cand["strategy_name"],
                    line=line_obj,
                    confidence=float(cand.get("confidence", 0.0)),
                    tip_point=tip_coord,
                    failed=bool(cand.get("failed", False)),
                    fail_reason=str(cand.get("fail_reason", "")),
                )
            )

        return service_pb2.CameraDebugData(
            cam_id=self.cam_id,
            motion_detected=bool(self.data.get("motion_detected", False)),
            changed_pixels=int(self.data.get("changed_pixels", 0)),
            percent_change=float(self.data.get("percent_change", 0.0)),
            detected_dart_line=detected_line,
            projected_wires=projected_wires,
            images=self.capture_debug_images(),
            line_disagreement=getattr(self, "current_dart_disagreement", False),
            inlier_ratio=getattr(self, "current_dart_inlier_ratio", 0.0),
            candidate_lines=named_lines,
        )

    def get_projection_matrix(self):
        R, _ = cv2.Rodrigues(self.rvec)
        t = self.tvec.reshape(3, 1) if self.tvec.ndim == 1 else self.tvec
        Extrinsic_Matrix = np.hstack((R, t))
        P = self.camera_matrix @ Extrinsic_Matrix
        return P

    def detect_motion(self):
        current_frame = self.get_image()
        self.data["frame"] = current_frame
        if current_frame is None:
            return 0, 0.0, False, False

        total_pixels = current_frame.shape[0] * current_frame.shape[1]
        if total_pixels == 0:
            return 0, 0.0, False, False

        ref_float = self.data.get("ref_frame_float")
        if ref_float is None or ref_float.shape != current_frame.shape:
            self.data["ref_frame_float"] = current_frame.astype(np.float32)
            ref_bgr = current_frame
        else:
            ref_bgr = np.clip(ref_float, 0, 255).astype(np.uint8)

        # Light 5x5 pre-smoothing to suppress sub-pixel wire jitter
        ref_blur = cv2.GaussianBlur(ref_bgr, (5, 5), 0)
        curr_blur = cv2.GaussianBlur(current_frame, (5, 5), 0)

        # Multi-channel BGR absolute difference & channel-wise maximum
        frame_delta_3ch = cv2.absdiff(ref_blur, curr_blur)
        frame_delta = np.max(frame_delta_3ch, axis=2)

        # Low-intensity noise floor thresholding: zero out faint board wire / shadow diffs (< 25)
        frame_delta[frame_delta < 25] = 0

        # Morphological opening (3x3) to eliminate thin 1-2px wire vibration edges
        kernel_3x3 = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (3, 3))
        frame_delta = cv2.morphologyEx(frame_delta, cv2.MORPH_OPEN, kernel_3x3)

        # Post-differencing 3x3 median noise filtering
        frame_delta = cv2.medianBlur(frame_delta, 3)

        thresh = cv2.threshold(frame_delta, 30, 255, cv2.THRESH_BINARY)[1]
        # Filter out small noise dots (area < 25 pixels) before dilation
        num_labels, labels, stats, _ = cv2.connectedComponentsWithStats(thresh, connectivity=8)
        for i in range(1, num_labels):
            if stats[i, cv2.CC_STAT_AREA] < 25:
                thresh[labels == i] = 0

        thresh = cv2.dilate(thresh, None, iterations=2)

        changed_pixels = cv2.countNonZero(thresh)
        percent_change = (changed_pixels / total_pixels) * 100

        is_motion = (changed_pixels > settings.MIN_PIXEL_CHANGE) and (
            percent_change < settings.MAX_PERCENT_CHANGE
        )
        is_over_motion = settings.MAX_PERCENT_CHANGE < percent_change

        self.data["changed_pixels"] = changed_pixels
        self.data["percent_change"] = percent_change

        if is_motion and not is_over_motion:
            self.data["frame_delta"] = thresh
            self.data["motion_detected"] = True
            return changed_pixels, percent_change, is_motion, is_over_motion

        # Update baseline EMA reference model while idle (no motion detected)
        cv2.accumulateWeighted(current_frame, self.data["ref_frame_float"], 0.1)

        self.data["motion_detected"] = is_motion

        return changed_pixels, percent_change, is_motion, is_over_motion

    def clear_camera(self):
        current_frame = self.get_image()
        self.data["frame"] = current_frame
        if current_frame is not None:
            self.data["ref_frame_float"] = current_frame.astype(np.float32)
        self.darts_removed()

    def detect_dart(self):
        delta = self.data.get("frame_delta")
        if delta is None:
            self.current_dart_line = None
            self.current_dart_details = {}
            return
        res = self.line_finder.find_line(delta_image=delta)
        if res is not None:
            if not res.failed and res.p1 is not None and res.p2 is not None:
                self.current_dart_line = [res.p1, res.p2]
            else:
                self.current_dart_line = None
            self.current_dart_inlier_ratio = res.inlier_ratio
            self.current_dart_disagreement = res.details.get("disagreement", False)
            self.current_dart_confidence = res.confidence
            self.current_dart_details = res.details
        else:
            self.current_dart_line = None
            self.current_dart_details = {}

    def darts_removed(self):
        self.current_dart_line = None
        self.current_dart_inlier_ratio = 0.0
        self.current_dart_disagreement = False
        self.current_dart_confidence = 0.0
        self.current_dart_details = {}
        if self.data.get("frame") is not None:
            self.data["ref_frame_float"] = self.data["frame"].astype(np.float32)
        self.data["frame_delta"] = np.zeros((self.h, self.w), dtype=np.uint8)
        self.data["motion_detected"] = False
        self.data["changed_pixels"] = 0
        self.data["percent_change"] = 0.0

    def get_config(self):
        if self.camera_config is None:
            return service_pb2.CameraConfig(cam_id=self.cam_id, corners=[])
        return self.camera_config

    def configure(self, corners):
        self.camera_config = service_pb2.CameraConfig(
            cam_id=self.cam_id, corners=corners
        )
        save_file_json(
            f"{settings.CONFIG_DIR}/cam_{self.safe_slot}.cfg.json", self.camera_config
        )
        if len(corners) > 10:
            corr = [
                (
                    darts.corner_positions[corner.name],
                    [corner.image_coord.x, corner.image_coord.y],
                )
                for corner in corners
            ]

            objp = [np.array([np.array(p[0], dtype=np.float32) for p in corr])]
            imgp = [np.array([np.array(p[1], dtype=np.float32) for p in corr])]
            ret, mtx, dist, rvecs, tvecs = cv2.calibrateCamera(
                objp, imgp, np.array([self.w, self.h]), None, None
            )
            if ret:
                save_file_np(f"{settings.CONFIG_DIR}/cam_{self.safe_slot}.mtx.npy", mtx)
                save_file_np(f"{settings.CONFIG_DIR}/cam_{self.safe_slot}.dist.npy", dist)
                save_file_np(f"{settings.CONFIG_DIR}/cam_{self.safe_slot}.rvec.npy", rvecs)
                save_file_np(f"{settings.CONFIG_DIR}/cam_{self.safe_slot}.tvec.npy", tvecs)
                self.logger.info("saved files")
                self.camera_matrix = mtx
                self.tvec = tvecs[0]
                self.rvec = rvecs[0]
                self.dist_coeffs = dist
                return True
        if len(corners) > 5:
            objectPoints = np.array([darts.corner_positions[c.name] for c in corners])
            imagePoints = np.array(
                [[corner.image_coord.x, corner.image_coord.y] for corner in corners]
            )
            objectPoints = objectPoints.astype(np.float32)
            imagePoints = imagePoints.astype(np.float32)

            success, rvec, tvec = cv2.solvePnP(
                objectPoints,
                imagePoints,
                self.camera_matrix,
                self.dist_coeffs,
                flags=cv2.SOLVEPNP_ITERATIVE,
            )
            if success:
                self.rvec = rvec
                self.tvec = tvec
                save_file_np(
                    f"{settings.CONFIG_DIR}/cam_{self.safe_slot}.rvec.npy", np.array([rvec])
                )
                save_file_np(
                    f"{settings.CONFIG_DIR}/cam_{self.safe_slot}.tvec.npy", np.array([tvec])
                )
                self.logger.info("Computed rvec, tvec")
