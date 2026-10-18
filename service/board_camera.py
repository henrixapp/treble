import json
import os
import cv2
import numpy as np
from google.protobuf.json_format import Parse

import threading
import time

try:
    from . import service_pb2, settings
    from .image_analyzer import ImageAnalyzer
    from .line_finder import get_line_finder_strategy
    from .utils import darts
    from .utils.debug_storage import save_camera_analysis_frames, save_debug_frame
    from .utils.fs import load_file_json, load_file_np, save_file_json, save_file_np
except ImportError:
    import service_pb2
    import settings
    from image_analyzer import ImageAnalyzer
    from line_finder import get_line_finder_strategy
    from utils import darts
    from utils.debug_storage import save_camera_analysis_frames, save_debug_frame
    from utils.fs import load_file_json, load_file_np, save_file_json, save_file_np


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

            (grabbed, frame) = self.camera.stream.read()
            if not grabbed or frame is None:
                self.camera.grabbed = False
                time.sleep(0.005)
                continue

            self.camera.grabbed = True
            self.camera._worker_process_frame(frame)


class DartCamera(object):
    worker = None
    _lock = None
    _projected_wires = []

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
        self.roi_mask = None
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

        self._update_roi_mask()

        self._lock = threading.Lock()
        self.worker = None
        self._latest_status = {
            "changed_pixels": 0,
            "percent_change": 0.0,
            "motion_detected": False,
            "overmotion_detected": False,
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

            ref_float = self.data.get("ref_frame_float")
            if ref_float is None or ref_float.shape != frame.shape:
                self.data["ref_frame_float"] = frame.astype(np.float32)
                before_frame = frame
            else:
                before_frame = np.clip(ref_float, 0, 255).astype(np.uint8)
            self.data["before_frame"] = before_frame

            analysis_data = ImageAnalyzer.analyze(
                cam_id=self.cam_id,
                current_frame=frame,
                before_frame=before_frame,
                debug_sink=None,
                line_finder=None,
                find_lines=False,
                emit_debug_images=False,
            )

            is_motion = analysis_data.motion_detected
            is_over_motion = settings.MAX_PERCENT_CHANGE < analysis_data.percent_change

            if not is_motion:
                cv2.accumulateWeighted(frame, self.data["ref_frame_float"], 0.1)

            self.data["changed_pixels"] = analysis_data.changed_pixels
            self.data["percent_change"] = analysis_data.percent_change
            self.data["motion_detected"] = is_motion

            self._latest_status = {
                "changed_pixels": analysis_data.changed_pixels,
                "percent_change": analysis_data.percent_change,
                "motion_detected": is_motion,
                "overmotion_detected": is_over_motion,
                "timestamp_ms": int(time.time() * 1000),
            }

    def _update_roi_mask(self):
        if (
            self.camera_config is None
            or not self.camera_config.corners
            or len(self.camera_config.corners) < 3
        ):
            self.roi_mask = None
            return

        self.roi_mask = darts.compute_board_roi_mask(
            camera_matrix=self.camera_matrix,
            dist_coeffs=self.dist_coeffs,
            rvec=self.rvec,
            tvec=self.tvec,
            width=self.w,
            height=self.h,
            buffer_px=getattr(settings, "TREBLE_MASK_BUFFER_PX", 40),
            corners=self.camera_config.corners if self.camera_config else None,
        )

    def _get_masked_frame(self, frame: np.ndarray | None) -> np.ndarray | None:
        if frame is None or self.roi_mask is None:
            return frame
        if frame.shape[:2] != self.roi_mask.shape:
            return frame
        return cv2.bitwise_and(frame, frame, mask=self.roi_mask)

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

            analysis_data = ImageAnalyzer.analyze(
                cam_id=self.cam_id,
                current_frame=current_frame,
                before_frame=before_frame,
                debug_sink=self.save_debug_image,
                line_finder=self.line_finder,
                find_lines=True,
                emit_debug_images=True,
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

            if not is_motion:
                cv2.accumulateWeighted(current_frame, self.data["ref_frame_float"], 0.1)

            self.data["motion_detected"] = is_motion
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
            if current_frame is not None:
                self.data["ref_frame_float"] = current_frame.astype(np.float32)
            self.darts_removed()

    def detect_dart(self):
        with self._lock:
            current_frame = self.data.get("frame")
            before_frame = self.data.get("before_frame")
            frame_delta = self.data.get("frame_delta")

            analysis_data = None
            if current_frame is not None and before_frame is not None:
                analysis_data = ImageAnalyzer.analyze(
                    cam_id=self.cam_id,
                    current_frame=current_frame,
                    before_frame=before_frame,
                    debug_sink=self.save_debug_image,
                    line_finder=self.line_finder,
                    find_lines=True,
                    emit_debug_images=True,
                )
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
            else:
                self.current_dart_inlier_ratio = 0.0
                self.current_dart_disagreement = False
                self.current_dart_confidence = 0.0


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
        self.data["last_analysis_data"] =None
    def get_config(self):
        if self.camera_config is None:
            return service_pb2.CameraConfig(cam_id=self.cam_id, corners=[])
        return self.camera_config

    def configure(self, corners):
        self.camera_config = service_pb2.CameraConfig(
            cam_id=self.cam_id, corners=corners
        )
        self._update_roi_mask()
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
                self._update_projected_wires()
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
                self._update_projected_wires()
                self.logger.info("Computed rvec, tvec")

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

        object_points = np.array(
            [darts.corner_positions[c.name] for c in valid_corners], dtype=np.float32
        )
        image_points = np.array(
            [[c.image_coord.x, c.image_coord.y] for c in valid_corners],
            dtype=np.float32,
        )

        matrix = existing_matrix
        dist = existing_dist

        if matrix is None:
            if len(valid_corners) > 10:
                ret, mtx, dist_c, rvecs, tvecs = cv2.calibrateCamera(
                    [object_points], [image_points], (width, height), None, None
                )
                if ret and len(rvecs) > 0 and len(tvecs) > 0:
                    return darts.project_calibration_wireframe(
                        mtx, dist_c, rvecs[0], tvecs[0]
                    )
            # Default pinhole camera matrix based on image dimensions
            f = float(max(width, height))
            matrix = np.array(
                [[f, 0.0, float(width) / 2.0], [0.0, f, float(height) / 2.0], [0.0, 0.0, 1.0]],
                dtype=np.float32,
            )
            dist = np.zeros(5, dtype=np.float32)

        if dist is None:
            dist = np.zeros(5, dtype=np.float32)

        try:
            success, rvec, tvec = cv2.solvePnP(
                object_points,
                image_points,
                matrix,
                dist,
                flags=cv2.SOLVEPNP_ITERATIVE,
            )
            if not success:
                return service_pb2.CalibrationWireframe(
                    valid=False, error_message="solvePnP pose calculation failed"
                )
            return darts.project_calibration_wireframe(matrix, dist, rvec, tvec)
        except Exception as e:
            return service_pb2.CalibrationWireframe(
                valid=False, error_message=f"Projection error: {e}"
            )

    def __del__(self):
        self.stop_worker()

