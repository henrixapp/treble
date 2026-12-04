import json
import os
import struct
import cv2
import numpy as np
from google.protobuf.json_format import Parse

import threading
import time

try:
    import fcntl
except ImportError:
    fcntl = None

try:
    from . import service_pb2, settings
    from .calibration_detector import auto_detect_corners
    from .image_analyzer import ImageAnalyzer, is_hand_like_geometry
    from .line_finder import get_line_finder_strategy
    from .utils import darts
    from .utils.debug_storage import save_camera_analysis_frames, save_debug_frame
    from .utils.fs import load_file_json, load_file_np, save_file_json, save_file_np
except ImportError:
    import service_pb2
    import settings
    from calibration_detector import auto_detect_corners
    from image_analyzer import ImageAnalyzer, is_hand_like_geometry
    from line_finder import get_line_finder_strategy
    from utils import darts
    from utils.debug_storage import save_camera_analysis_frames, save_debug_frame
    from utils.fs import load_file_json, load_file_np, save_file_json, save_file_np



_VIDIOC_S_CTRL = 0xC008561C
_VIDIOC_G_CTRL = 0xC008561B
_V4L2_CID_BRIGHTNESS = 0x00980900
_V4L2_CID_EXPOSURE_AUTO = 0x009A0901
_V4L2_CID_EXPOSURE_ABSOLUTE = 0x009A0902
_V4L2_CID_EXPOSURE_AUTO_PRIORITY = 0x009A0903


def _resolve_v4l2_device_path(v4l2_device) -> str | None:
    """Resolves a numeric OpenCV index or device spec to a /dev V4L2 device node."""
    if isinstance(v4l2_device, bool) or v4l2_device is None:
        return None
    if isinstance(v4l2_device, int):
        return f"/dev/video{v4l2_device}"
    spec = str(v4l2_device).strip()
    if spec.isdigit():
        return f"/dev/video{spec}"
    if spec.startswith("/dev/"):
        return spec
    return None


def _ioctl_v4l2_ctrl(
    dev_path: str | None, request: int, ctrl_id: int, value: int = 0
) -> int | None:
    """Reads or writes a V4L2 control via ioctl without spawning external tools."""
    if fcntl is None or not dev_path or not os.path.exists(dev_path):
        return None
    fd = None
    try:
        fd = os.open(dev_path, os.O_RDWR | os.O_NONBLOCK)
        buf = bytearray(struct.pack("Ii", ctrl_id, int(value)))
        fcntl.ioctl(fd, request, buf)
        _, out_val = struct.unpack("Ii", buf)
        return int(out_val)
    except OSError:
        return None
    finally:
        if fd is not None:
            os.close(fd)


def apply_v4l2_exposure_controls(v4l2_device, logger=None) -> dict:
    """Applies configured V4L2 exposure, dynamic-framerate, and brightness controls."""
    dev_path = _resolve_v4l2_device_path(v4l2_device)
    if not dev_path:
        return {}
    controls = (
        ("auto_exposure", _V4L2_CID_EXPOSURE_AUTO, getattr(settings, "CAMERA_AUTO_EXPOSURE", 1), lambda v: v >= 0),
        (
            "exposure_dynamic_framerate",
            _V4L2_CID_EXPOSURE_AUTO_PRIORITY,
            getattr(settings, "CAMERA_EXPOSURE_DYNAMIC_FRAMERATE", 0),
            lambda v: v >= 0,
        ),
        (
            "exposure_time_absolute",
            _V4L2_CID_EXPOSURE_ABSOLUTE,
            getattr(settings, "CAMERA_EXPOSURE_ABSOLUTE", 600),
            lambda v: v > 0,
        ),
        ("brightness", _V4L2_CID_BRIGHTNESS, getattr(settings, "CAMERA_BRIGHTNESS", None), lambda v: True),
    )
    applied = {}
    for name, ctrl_id, val, pred in controls:
        if val is None or not pred(int(val)):
            continue
        res = _ioctl_v4l2_ctrl(dev_path, _VIDIOC_S_CTRL, ctrl_id, int(val))
        if res is not None:
            applied[name] = res
    if logger is not None and applied:
        logger.debug(f"V4L2 exposure controls applied on {dev_path}: {applied}")
    return applied


class CameraWorker(threading.Thread):
    """
    Dedicated background thread per DartCamera.
    Continuously acquires frames from V4L2 and runs Tier 1 continuous motion tracking.
    """

    def __init__(self, camera: "DartCamera"):
        super().__init__(name=f"CameraWorker-{camera.cam_id}", daemon=True)
        self.camera = camera
        self._stop_event = threading.Event()

    def stop(self):
        self._stop_event.set()

    def run(self):
        while not self._stop_event.is_set():
            if not self.camera.stream or not self.camera.stream.isOpened():
                time.sleep(0.05)
                continue

            t_read0 = time.perf_counter()
            (grabbed, frame) = self.camera.stream.read()
            read_ms = (time.perf_counter() - t_read0) * 1000.0
            if not grabbed or frame is None:
                self.camera.grabbed = False
                time.sleep(0.005)
                continue

            self.camera.grabbed = True
            t_proc0 = time.perf_counter()
            self.camera._worker_process_frame(frame)
            proc_ms = (time.perf_counter() - t_proc0) * 1000.0
            self.camera._last_read_ms = read_ms
            self.camera._last_proc_ms = proc_ms


class DartCamera(object):
    worker = None
    _lock = None
    _projected_wires = []
    fps = 0.0
    _fps_frames = 0
    _fps_last_time = 0.0
    _last_read_ms = 0.0
    _last_proc_ms = 0.0
    current_dart_hand_like = False
    _prev_tier1_small = None
    _prev_sync_frame = None
    _clean_full_frame = None

    def __init__(self, slot_id: str, v4l2_device: int | str, logger):
        self.slot_id = str(slot_id)
        self.cam_id = str(slot_id)
        self.v4l2_device = v4l2_device
        self.logger = logger
        self.stream = cv2.VideoCapture(v4l2_device, cv2.CAP_V4L2)
        if not self.stream.isOpened():
            self.logger.error(f"CAMERA {v4l2_device} (slot {slot_id}) not opened")
        else:
            fourcc_str = str(getattr(settings, "CAMERA_FOURCC", "MJPG")).strip()
            if len(fourcc_str) == 4:
                self.stream.set(
                    cv2.CAP_PROP_FOURCC, cv2.VideoWriter_fourcc(*fourcc_str)
                )
            self.stream.set(cv2.CAP_PROP_FRAME_WIDTH, settings.CAMERA_WIDTH)
            self.stream.set(cv2.CAP_PROP_FRAME_HEIGHT, settings.CAMERA_HEIGHT)
            target_fps = int(getattr(settings, "CAMERA_FPS", 30))
            if target_fps > 0:
                self.stream.set(cv2.CAP_PROP_FPS, target_fps)
            buf_size = int(getattr(settings, "CAMERA_BUFFERSIZE", 1))
            if buf_size > 0:
                self.stream.set(cv2.CAP_PROP_BUFFERSIZE, buf_size)
            apply_v4l2_exposure_controls(v4l2_device, self.logger)
            cap_info = self.get_capture_info()
            self.logger.info(
                f"CAMERA {v4l2_device} (slot {slot_id}) opened: "
                f"{cap_info['fourcc']} {cap_info['width']}x{cap_info['height']} @ {cap_info['reported_fps']:.1f}fps "
                f"(exp_auto={cap_info.get('auto_exposure')} dyn_fps={cap_info.get('exposure_dynamic_framerate')} exp_abs={cap_info.get('exposure_time_absolute')})"
            )
            for _ in range(5):
                if not self.stream.grab():
                    break

        (self.grabbed, self.frame) = self.stream.read()

        # Initialize camera's global data structure
        if self.grabbed:
            self.h, self.w, _ = self.frame.shape
        else:
            self.h, self.w = settings.CAMERA_HEIGHT, settings.CAMERA_WIDTH
            logger.error(f"CAMERA {v4l2_device} (slot {slot_id}) failed")

        self.data = {
            "frame_delta": np.zeros((self.h, self.w), dtype=np.uint8),
            "frame": self.frame if self.grabbed else None,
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
        self.current_dart_hand_like = False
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

        self._lock = threading.Lock()
        self.worker = None
        self.fps = 0.0
        self._fps_frames = 0
        self._fps_last_time = time.monotonic()
        self._prev_tier1_small = None
        self._prev_sync_frame = None
        self._clean_full_frame = self.frame if self.grabbed else None
        self._latest_status = {
            "changed_pixels": 0,
            "percent_change": 0.0,
            "motion_detected": False,
            "overmotion_detected": False,
            "frame_diff_percent": 0.0,
            "timestamp_ms": int(time.time() * 1000),
        }
        self._projected_wires = []
        self._update_projected_wires()
        if self.stream and self.stream.isOpened():
            self.start_worker()

    def _update_projected_wires(self):
        if (
            self.configured
            and self.camera_matrix is not None
            and self.dist_coeffs is not None
            and self.rvec is not None
            and self.tvec is not None
        ):
            self._projected_wires = darts.project_board_wires(
                self.camera_matrix, self.dist_coeffs, self.rvec, self.tvec
            )
        else:
            self._projected_wires = []

    def start_worker(self):
        if self.stream and self.stream.isOpened():
            if self.worker is None or not self.worker.is_alive():
                self.worker = CameraWorker(self)
                self.worker.start()

    def stop_worker(self):
        worker = getattr(self, "worker", None)
        if worker is not None and worker.is_alive():
            worker.stop()
            worker.join(timeout=1.0)
            self.worker = None

    def _worker_process_frame(self, frame: np.ndarray):
        with self._lock:
            self.frame = frame
            self.data["frame"] = frame

            now_mono = time.monotonic()
            if self._fps_last_time <= 0.0:
                self._fps_last_time = now_mono
            self._fps_frames += 1
            elapsed_fps = now_mono - self._fps_last_time
            if elapsed_fps >= 1.0:
                self.fps = float(self._fps_frames / elapsed_fps)
                self._fps_frames = 0
                self._fps_last_time = now_mono

            orig_h, orig_w = frame.shape[:2]
            dw = getattr(settings, "TIER1_DOWNSCALE_WIDTH", 640)
            if dw > 0 and orig_w > dw:
                scale = dw / float(orig_w)
                dh = max(1, int(round(orig_h * scale)))
                tier1_frame = cv2.resize(frame, (dw, dh), interpolation=cv2.INTER_LINEAR)
                area_scale = scale * scale
                min_px_t1 = max(1, int(round(settings.MIN_PIXEL_CHANGE * area_scale)))
                min_cc_t1 = max(4, int(round(25 * area_scale)))
            else:
                tier1_frame = frame
                min_px_t1 = settings.MIN_PIXEL_CHANGE
                min_cc_t1 = 25

            ref_small = self.data.get("ref_small_float")
            if ref_small is None or ref_small.shape != tier1_frame.shape:
                self.data["ref_small_float"] = tier1_frame.astype(np.float32)
                before_small = tier1_frame
                self._clean_full_frame = frame
                self.data["before_frame"] = frame
            else:
                before_small = np.clip(ref_small, 0, 255).astype(np.uint8)

            frame_diff_pct = ImageAnalyzer.compute_frame_diff_percent(
                tier1_frame, self._prev_tier1_small
            )
            self._prev_tier1_small = tier1_frame

            analysis_data = ImageAnalyzer.analyze(
                cam_id=self.cam_id,
                current_frame=tier1_frame,
                before_frame=before_small,
                debug_sink=None,
                line_finder=None,
                find_lines=False,
                emit_debug_images=False,
                min_pixel_change_override=min_px_t1,
                min_cc_area_override=min_cc_t1,
            )

            is_motion = analysis_data.motion_detected
            is_over_motion = settings.MAX_PERCENT_CHANGE < analysis_data.percent_change

            if not is_motion and not is_over_motion:
                cv2.accumulateWeighted(tier1_frame, self.data["ref_small_float"], 0.1)
                self._clean_full_frame = frame
                self.data["before_frame"] = frame
            elif self.data.get("before_frame") is None and self._clean_full_frame is not None:
                self.data["before_frame"] = self._clean_full_frame

            self.data["changed_pixels"] = analysis_data.changed_pixels
            self.data["percent_change"] = analysis_data.percent_change
            self.data["motion_detected"] = is_motion

            self._latest_status = {
                "changed_pixels": analysis_data.changed_pixels,
                "percent_change": analysis_data.percent_change,
                "motion_detected": is_motion,
                "overmotion_detected": is_over_motion,
                "frame_diff_percent": frame_diff_pct,
                "timestamp_ms": int(time.time() * 1000),
            }

    def get_capture_info(self) -> dict:
        """Returns negotiated V4L2 FourCC, resolution, FPS, and exposure controls for this camera."""
        if not self.stream or not self.stream.isOpened():
            return {
                "fourcc": "NONE",
                "width": getattr(self, "w", 0),
                "height": getattr(self, "h", 0),
                "reported_fps": 0.0,
                "auto_exposure": None,
                "exposure_dynamic_framerate": None,
                "exposure_time_absolute": None,
            }
        fc_int = int(self.stream.get(cv2.CAP_PROP_FOURCC))
        fourcc = "".join(chr((fc_int >> (8 * i)) & 0xFF) for i in range(4)).strip("\x00") or "UNK"
        dev_path = _resolve_v4l2_device_path(self.v4l2_device)
        return {
            "fourcc": fourcc,
            "width": int(self.stream.get(cv2.CAP_PROP_FRAME_WIDTH)),
            "height": int(self.stream.get(cv2.CAP_PROP_FRAME_HEIGHT)),
            "reported_fps": float(self.stream.get(cv2.CAP_PROP_FPS)),
            "auto_exposure": _ioctl_v4l2_ctrl(dev_path, _VIDIOC_G_CTRL, _V4L2_CID_EXPOSURE_AUTO),
            "exposure_dynamic_framerate": _ioctl_v4l2_ctrl(
                dev_path, _VIDIOC_G_CTRL, _V4L2_CID_EXPOSURE_AUTO_PRIORITY
            ),
            "exposure_time_absolute": _ioctl_v4l2_ctrl(
                dev_path, _VIDIOC_G_CTRL, _V4L2_CID_EXPOSURE_ABSOLUTE
            ),
        }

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
        return (settings.DART_MIN_LENGTH_PX <= dist) and (
            dist <= settings.DART_MAX_LENGTH_PX
        )

    def save_debug_image(
        self, label: str, img: np.ndarray
    ) -> service_pb2.DebugImageInfo | None:
        if img is None:
            return None
        if label == "delta":
            self.data["frame_delta"] = img
        h, w = img.shape[:2]
        img_id = save_debug_frame(
            img, prefix=f"cam_{self.safe_slot}_{label}", encoding="jpg"
        )
        return service_pb2.DebugImageInfo(
            cam_id=self.cam_id,
            image_id=img_id,
            image_type="jpg",
            label=f"Cam {self.cam_id} ({label.capitalize()})",
            width=w,
            height=h,
        )

    def get_camera_debug_data(self) -> service_pb2.CameraAnalysisData:
        last_analysis = self.data.get("last_analysis_data")
        if last_analysis is not None:
            return last_analysis

        detected_line = None
        if self.current_dart_line is not None:
            line_p1, line_p2 = self.current_dart_line
            detected_line = service_pb2.Line(
                a=service_pb2.Coordinate(
                    x=float(line_p1[0]), y=float(line_p1[1])
                ),
                b=service_pb2.Coordinate(
                    x=float(line_p2[0]), y=float(line_p2[1])
                ),
            )

        analysis = service_pb2.CameraAnalysisData(
            cam_id=self.cam_id,
            timestamp_ms=int(time.time() * 1000),
            motion_detected=bool(self.data.get("motion_detected", False)),
            changed_pixels=int(self.data.get("changed_pixels", 0)),
            percent_change=float(self.data.get("percent_change", 0.0)),
            detected_dart_line=detected_line,
            projected_wires=list(self._projected_wires),
            line_disagreement=getattr(self, "current_dart_disagreement", False),
            inlier_ratio=getattr(self, "current_dart_inlier_ratio", 0.0),
            confidence=getattr(self, "current_dart_confidence", 0.0),
        )
        if self.camera_config is not None:
            analysis.camera_config.CopyFrom(self.camera_config)
        analysis.calibration.CopyFrom(self.get_calibration_proto())
        return analysis

    def get_projection_matrix(self):
        R, _ = cv2.Rodrigues(self.rvec)
        t = self.tvec.reshape(3, 1) if self.tvec.ndim == 1 else self.tvec
        Extrinsic_Matrix = np.hstack((R, t))
        P = self.camera_matrix @ Extrinsic_Matrix
        return P

    def get_undistorted_dart_line(self) -> np.ndarray | None:
        if self.current_dart_line is None or len(self.current_dart_line) < 2:
            return None
        p1, p2 = self.current_dart_line[0], self.current_dart_line[1]
        if (
            self.configured
            and self.camera_matrix is not None
            and self.dist_coeffs is not None
            and np.any(np.abs(self.dist_coeffs) > 1e-6)
        ):
            pts = np.array([[p1], [p2]], dtype=np.float32)
            undist = cv2.undistortPoints(
                pts, self.camera_matrix, self.dist_coeffs, P=self.camera_matrix
            ).reshape(-1, 2)
            return undist
        return np.array([p1, p2], dtype=np.float32)

    def project_board_point(self, point_3d: np.ndarray) -> np.ndarray | None:
        return darts.project_board_point(
            point_3d,
            self.camera_matrix,
            self.dist_coeffs,
            self.rvec,
            self.tvec,
        )

    def get_calibration_proto(self) -> service_pb2.CameraCalibration:
        calib = service_pb2.CameraCalibration()
        if self.camera_matrix is not None:
            calib.camera_matrix.extend(
                self.camera_matrix.flatten().astype(float).tolist()
            )
        if self.dist_coeffs is not None:
            calib.dist_coeffs.extend(
                self.dist_coeffs.flatten().astype(float).tolist()
            )
        if self.rvec is not None:
            calib.rvec.extend(self.rvec.flatten().astype(float).tolist())
        if self.tvec is not None:
            calib.tvec.extend(self.tvec.flatten().astype(float).tolist())
        return calib

    def has_hand_like_geometry(self) -> bool:
        return bool(getattr(self, "current_dart_hand_like", False))

    def is_frame_quiet(self, threshold_percent: float | None = None) -> tuple[bool, bool]:
        """
        Checks whether consecutive frames on this camera have settled (low inter-frame diff)
        and whether overmotion is currently active. Used for dynamic overmotion settle-exit.
        """
        thresh = (
            threshold_percent
            if threshold_percent is not None
            else settings.OVERMOTION_FRAME_DIFF_THRESHOLD
        )
        worker = getattr(self, "worker", None)
        if worker is not None and worker.is_alive():
            with self._lock:
                status = self._latest_status
                diff_pct = float(status.get("frame_diff_percent", 0.0))
                is_over = bool(status.get("overmotion_detected", False))
            return (diff_pct <= thresh), is_over

        frame = self.get_image()
        if frame is None:
            return True, False
        diff_pct = ImageAnalyzer.compute_frame_diff_percent(
            frame, self._prev_sync_frame, downscale_width=getattr(settings, "TIER1_DOWNSCALE_WIDTH", 640)
        )
        self._prev_sync_frame = frame
        self.data["frame"] = frame
        return diff_pct <= thresh, False

    def detect_motion(self, frame: np.ndarray | None = None):
        worker = getattr(self, "worker", None)
        if frame is not None or worker is None or not worker.is_alive():
            current_frame = frame if frame is not None else self.get_image()
            self.data["frame"] = current_frame
            if current_frame is None:
                return 0, 0.0, False, False

            total_pixels = current_frame.shape[0] * current_frame.shape[1]
            if total_pixels == 0:
                return 0, 0.0, False, False

            ref_float = self.data.get("ref_frame_float")
            if ref_float is None or ref_float.shape != current_frame.shape:
                self.data["ref_frame_float"] = current_frame.astype(np.float32)
                before_frame = current_frame
            else:
                before_frame = np.clip(ref_float, 0, 255).astype(np.uint8)

            self.data["before_frame"] = before_frame

            frame_diff_pct = ImageAnalyzer.compute_frame_diff_percent(
                current_frame,
                self._prev_sync_frame,
                downscale_width=getattr(settings, "TIER1_DOWNSCALE_WIDTH", 640),
            )
            self._prev_sync_frame = current_frame

            meta_out = {}
            analysis_data = ImageAnalyzer.analyze(
                cam_id=self.cam_id,
                current_frame=current_frame,
                before_frame=before_frame,
                debug_sink=self.save_debug_image,
                line_finder=self.line_finder,
                find_lines=True,
                emit_debug_images=True,
                meta_out=meta_out,
            )
            analysis_data.projected_wires.extend(self._projected_wires)
            if self.camera_config is not None:
                analysis_data.camera_config.CopyFrom(self.camera_config)
            analysis_data.calibration.CopyFrom(self.get_calibration_proto())

            self.data["last_analysis_data"] = analysis_data
            self.data["changed_pixels"] = analysis_data.changed_pixels
            self.data["percent_change"] = analysis_data.percent_change

            is_motion = analysis_data.motion_detected
            is_over_motion = settings.MAX_PERCENT_CHANGE < analysis_data.percent_change

            if not is_motion and not is_over_motion:
                cv2.accumulateWeighted(current_frame, self.data["ref_frame_float"], 0.1)

            self.data["motion_detected"] = is_motion
            self._latest_status = {
                "changed_pixels": analysis_data.changed_pixels,
                "percent_change": analysis_data.percent_change,
                "motion_detected": is_motion,
                "overmotion_detected": is_over_motion,
                "frame_diff_percent": frame_diff_pct,
                "timestamp_ms": int(time.time() * 1000),
            }
            return (
                analysis_data.changed_pixels,
                analysis_data.percent_change,
                is_motion,
                is_over_motion,
            )

        with self._lock:
            status = self._latest_status
            return (
                status["changed_pixels"],
                status["percent_change"],
                status["motion_detected"],
                status["overmotion_detected"],
            )

    def clear_camera(self, frame: np.ndarray | None = None):
        with self._lock:
            current_frame = (
                frame
                if frame is not None
                else (
                    self.get_image()
                    if (self.worker is None or not self.worker.is_alive())
                    else self.data.get("frame")
                )
            )
            self.data["frame"] = current_frame
            self.data["before_frame"] = current_frame
            self._clean_full_frame = current_frame
            self._prev_tier1_small = None
            self._prev_sync_frame = current_frame
            self.data["ref_small_float"] = None
            self.data["changed_pixels"] = 0
            self.data["percent_change"] = 0.0
            self.data["motion_detected"] = False
            self._latest_status = {
                "changed_pixels": 0,
                "percent_change": 0.0,
                "motion_detected": False,
                "overmotion_detected": False,
                "frame_diff_percent": 0.0,
                "timestamp_ms": int(time.time() * 1000),
            }
            if current_frame is not None:
                self.data["ref_frame_float"] = current_frame.astype(np.float32)
            self.darts_removed()

    def detect_dart(self, emit_debug_images: bool = True, fallback_only: bool = False):
        with self._lock:
            current_frame = self.data.get("frame")
            before_frame = self.data.get("before_frame")
            frame_delta = self.data.get("frame_delta")

            meta_out = {}
            analysis_data = None
            if current_frame is not None and before_frame is not None:
                analysis_data = ImageAnalyzer.analyze(
                    cam_id=self.cam_id,
                    current_frame=current_frame,
                    before_frame=before_frame,
                    debug_sink=self.save_debug_image if emit_debug_images else None,
                    line_finder=self.line_finder,
                    find_lines=True,
                    emit_debug_images=emit_debug_images,
                    fallback_only=fallback_only,
                    meta_out=meta_out,
                )
                if "frame_delta" in meta_out:
                    self.data["frame_delta"] = meta_out["frame_delta"]
                analysis_data.projected_wires.extend(self._projected_wires)
                if self.camera_config is not None:
                    analysis_data.camera_config.CopyFrom(self.camera_config)
                analysis_data.calibration.CopyFrom(self.get_calibration_proto())
                self.data["last_analysis_data"] = analysis_data
            elif frame_delta is not None and np.any(frame_delta > 0):
                res = self.line_finder.find_line(delta_image=frame_delta)
                analysis_data = service_pb2.CameraAnalysisData(
                    cam_id=self.cam_id,
                    timestamp_ms=int(time.time() * 1000),
                    motion_detected=True,
                )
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
                    for cand in res.details.get("candidate_lines", []):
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
                        analysis_data.candidate_lines.append(
                            service_pb2.NamedLine(
                                strategy_name=cand.get("strategy_name", ""),
                                line=line_obj,
                                confidence=float(cand.get("confidence", 0.0)),
                                tip_point=tip_coord,
                                failed=bool(cand.get("failed", False)),
                                fail_reason=str(cand.get("fail_reason", "")),
                            )
                        )
                changed_px = int(cv2.countNonZero(frame_delta))
                meta_out["hand_like"] = is_hand_like_geometry(
                    frame_delta, res, changed_px
                )
                analysis_data.projected_wires.extend(self._projected_wires)
                if self.camera_config is not None:
                    analysis_data.camera_config.CopyFrom(self.camera_config)
                analysis_data.calibration.CopyFrom(self.get_calibration_proto())
                self.data["last_analysis_data"] = analysis_data

            if analysis_data is not None and analysis_data.HasField(
                "detected_dart_line"
            ):
                p1 = np.array(
                    [
                        analysis_data.detected_dart_line.a.x,
                        analysis_data.detected_dart_line.a.y,
                    ]
                )
                p2 = np.array(
                    [
                        analysis_data.detected_dart_line.b.x,
                        analysis_data.detected_dart_line.b.y,
                    ]
                )
                self.current_dart_line = [p1, p2]
            else:
                self.current_dart_line = None

            if analysis_data is not None:
                self.current_dart_inlier_ratio = analysis_data.inlier_ratio
                self.current_dart_disagreement = analysis_data.line_disagreement
                self.current_dart_confidence = analysis_data.confidence
                self.current_dart_hand_like = bool(meta_out.get("hand_like", False))
            else:
                self.current_dart_inlier_ratio = 0.0
                self.current_dart_disagreement = False
                self.current_dart_confidence = 0.0
                self.current_dart_hand_like = False

    def darts_removed(self):
        self.current_dart_line = None
        self.current_dart_inlier_ratio = 0.0
        self.current_dart_disagreement = False
        self.current_dart_confidence = 0.0
        self.current_dart_hand_like = False
        self.current_dart_details = {}
        if self.data.get("frame") is not None:
            self.data["ref_frame_float"] = self.data["frame"].astype(np.float32)
        self.data["frame_delta"] = np.zeros((self.h, self.w), dtype=np.uint8)
        self.data["motion_detected"] = False
        self.data["changed_pixels"] = 0
        self.data["percent_change"] = 0.0
        self.data["last_analysis_data"] = None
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
        ok, mtx, dist, rvec, tvec = darts.solve_constrained_planar_calibration(
            corners,
            width=self.w,
            height=self.h,
            existing_matrix=self.camera_matrix,
            existing_dist=self.dist_coeffs,
        )
        if ok:
            self.camera_matrix = mtx
            self.dist_coeffs = dist
            self.rvec = rvec
            self.tvec = tvec
            self.configured = (
                self.camera_matrix is not None and self.dist_coeffs is not None
            )
            save_file_np(f"{settings.CONFIG_DIR}/cam_{self.safe_slot}.mtx.npy", mtx)
            save_file_np(f"{settings.CONFIG_DIR}/cam_{self.safe_slot}.dist.npy", dist)
            save_file_np(
                f"{settings.CONFIG_DIR}/cam_{self.safe_slot}.rvec.npy", np.array([rvec])
            )
            save_file_np(
                f"{settings.CONFIG_DIR}/cam_{self.safe_slot}.tvec.npy", np.array([tvec])
            )
            self._update_projected_wires()
            self.logger.info("Calibrated camera and saved parameters")
            return True

        return False

    def auto_detect_corners(
        self, frame: np.ndarray | None = None
    ) -> service_pb2.CameraConfig:
        target_frame = frame
        if target_frame is None:
            if (
                getattr(self, "worker", None) is not None
                and self.worker.is_alive()
                and self.data.get("frame") is not None
            ):
                target_frame = self.data.get("frame")
            else:
                target_frame = self.get_image()
        if target_frame is None:
            return service_pb2.CameraConfig(cam_id=self.cam_id, corners=[])
        detected = auto_detect_corners(target_frame)
        return service_pb2.CameraConfig(cam_id=self.cam_id, corners=detected)

    def compute_calibration_wireframe(
        self, candidate_corners=None
    ) -> service_pb2.CalibrationWireframe:
        corners = candidate_corners if candidate_corners is not None else (
            self.camera_config.corners if self.camera_config else []
        )
        return self.estimate_wireframe(corners, width=self.w, height=self.h)

    @classmethod
    def estimate_wireframe_standalone(
        cls, corners, width=640, height=480
    ) -> service_pb2.CalibrationWireframe:
        return cls._estimate_wireframe_internal(
            corners, width=width, height=height, existing_matrix=None, existing_dist=None
        )

    def estimate_wireframe(
        self, corners, width=None, height=None
    ) -> service_pb2.CalibrationWireframe:
        w = width or self.w
        h = height or self.h
        return self._estimate_wireframe_internal(
            corners,
            width=w,
            height=h,
            existing_matrix=self.camera_matrix,
            existing_dist=self.dist_coeffs,
        )

    @staticmethod
    def _estimate_wireframe_internal(
        corners, width, height, existing_matrix=None, existing_dist=None
    ) -> service_pb2.CalibrationWireframe:
        if service_pb2 is None:
            return None

        valid_corners = [
            c
            for c in corners
            if c.name in darts.corner_positions
            and (c.image_coord.x != 0 or c.image_coord.y != 0)
        ]
        if len(valid_corners) < 6:
            return service_pb2.CalibrationWireframe(
                valid=False,
                error_message=f"Need at least 6 corners for wireframe projection (got {len(valid_corners)})",
            )

        try:
            ok, mtx, dist, rvec, tvec = darts.solve_constrained_planar_calibration(
                valid_corners,
                width=width,
                height=height,
                existing_matrix=existing_matrix,
                existing_dist=existing_dist,
            )
            if not ok:
                return service_pb2.CalibrationWireframe(
                    valid=False, error_message="solvePnP pose calculation failed"
                )
            return darts.project_calibration_wireframe(mtx, dist, rvec, tvec)
        except Exception as e:
            return service_pb2.CalibrationWireframe(
                valid=False, error_message=f"Projection error: {e}"
            )

    def __del__(self):
        self.stop_worker()

