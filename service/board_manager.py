import time
import uuid
from datetime import datetime
from concurrent import futures
import numpy as np
import cv2

try:
    from .board_camera import DartCamera
    from . import service_pb2, settings
    from .utils.darts import coords_to_score
    from .utils.debug_storage import (
        cleanup_expired_staging,
        save_dataset_event,
        stage_dataset_event,
    )
    from .utils.geometry import compute_3d_line_robust, intersect_line_plane, points_to_line
    from .utils.queue import OneInputQueue, TopicBroadcaster
    from .utils.udev import get_camera_usb_slot
except ImportError:
    from board_camera import DartCamera
    import service_pb2
    import settings
    from utils.darts import coords_to_score
    from utils.debug_storage import (
        cleanup_expired_staging,
        save_dataset_event,
        stage_dataset_event,
    )
    from utils.geometry import compute_3d_line_robust, intersect_line_plane, points_to_line
    from utils.queue import OneInputQueue, TopicBroadcaster
    from utils.udev import get_camera_usb_slot


def generate_event_id(stage: str = "") -> str:
    now_str = datetime.now().strftime("%Y_%m_%d-%H%M%S")
    rand_hex = uuid.uuid4().hex[:8]
    if stage:
        return f"{now_str}_{rand_hex}_{stage}"
    return f"{now_str}_{rand_hex}"


def default_camera_factory(spec, logger) -> DartCamera:
    """
    Default camera factory instantiating a DartCamera from device spec.
    Resolves USB slot ID and V4L2 device.
    """
    slot_id = get_camera_usb_slot(spec)
    if isinstance(spec, int) or (isinstance(spec, str) and spec.isdigit()):
        v4l2_device = int(spec)
    else:
        v4l2_device = spec
    return DartCamera(slot_id=slot_id, v4l2_device=v4l2_device, logger=logger)


class BoardManager(object):
    def __init__(self, logger, cam_specs, camera_factory=None, enable_dataset_staging: bool = True):
        self.broadcaster = TopicBroadcaster()
        self.queue = OneInputQueue()
        self.logger = logger
        self.camera_factory = camera_factory or default_camera_factory
        self.enable_dataset_staging = enable_dataset_staging
        self.cameras = {}
        for spec in cam_specs:
            cam = self.camera_factory(spec, logger)
            cid = str(getattr(cam, "slot_id", getattr(cam, "cam_id", spec)))
            self.cameras[cid] = cam
        self.current_state = service_pb2.SystemStatus.UNINITIALIZED
        self.fps = 0.0
        self._last_fps_time = time.time()
        self._loop_count = 0
        self.latest_hit_zoom = b""

    def subscribe(self, topic: str, subscriber_id: str | None = None):
        return self.broadcaster.subscribe(topic, subscriber_id)

    def unsubscribe(self, topic: str, subscriber_id: str):
        self.broadcaster.unsubscribe(topic, subscriber_id)

    def publish_score(self, score_obj: service_pb2.SingleDartScore):
        self.broadcaster.publish("scores", score_obj)

    def publish_status(self, status_obj: service_pb2.SystemStatus):
        self.broadcaster.publish("status", status_obj)

    def publish_cv_debug(self, debug_obj: service_pb2.CvDebugEvent):
        self.broadcaster.publish("cv_debug", debug_obj)

    def get_camera_statuses(self):
        statuses = []
        for cid, cam in self.cameras.items():
            statuses.append(
                service_pb2.CameraStatus(
                    cam_id=cid,
                    connected=getattr(cam, "grabbed", False),
                    fps=np.random.uniform(0, 10),
                    dropped_frames=0,
                )
            )
        return statuses

    def get_current_status(self, message: str = "") -> service_pb2.SystemStatus:
        return service_pb2.SystemStatus(
            state=self.current_state,
            system_fps=self.fps,
            camera_statuses=self.get_camera_statuses(),
            message=message,
            timestamp_ms=int(time.time() * 1000),
        )

    def set_state(self, state: service_pb2.SystemStatus.State, message: str = ""):
        if self.current_state != state or message:
            self.current_state = state
            self.publish_status(self.get_current_status(message))

    def configure(self, board_config) -> service_pb2.ConfigStatus:
        self.set_state(service_pb2.SystemStatus.CALIBRATING, "Configuring cameras")
        for cam_config in board_config.camera_configs:
            if cam_config.cam_id in self.cameras:
                self.cameras[cam_config.cam_id].configure(cam_config.corners)
        self.set_state(service_pb2.SystemStatus.IDLE, "Configuration updated")
        return service_pb2.ConfigStatus(status=1, status_text="fertig")

    def get_config(self):
        return service_pb2.BoardConfig(
            camera_configs=[cam.get_config() for _, cam in self.cameras.items()]
        )

    def list_cameras(self):
        cams = []
        for cam_id, cam in self.cameras.items():
            cams.append(
                service_pb2.CameraInfo(
                    cam_id=getattr(cam, "cam_id", str(cam_id)),
                    dev_path=str(getattr(cam, "v4l2_device", "")),
                    connected=bool(getattr(cam, "grabbed", False)),
                    configured=bool(getattr(cam, "configured", False)),
                )
            )
        return service_pb2.ListCamerasResponse(cameras=cams)

    def get_calibration_wireframe(
        self, camera_config: service_pb2.CameraConfig
    ) -> service_pb2.CalibrationWireframe:
        cam_id = camera_config.cam_id
        if cam_id in self.cameras:
            return self.cameras[cam_id].compute_calibration_wireframe(
                camera_config.corners
            )
        return DartCamera.estimate_wireframe_standalone(camera_config.corners)

    def auto_detect_corners(self, cam_id: str) -> service_pb2.CameraConfig:
        if cam_id in self.cameras:
            return self.cameras[cam_id].auto_detect_corners()
        return service_pb2.CameraConfig(cam_id=cam_id, corners=[])



    def capture_synchronized_frames(self):
        """
        Grab the latest synchronized frame buffers across all cameras.
        If camera workers are active, reads their latest thread-safe frame snapshot from memory.
        """
        frames = {}
        for cid, cam in self.cameras.items():
            if getattr(cam, "worker", None) is not None and cam.worker.is_alive():
                frames[cid] = cam.data.get("frame")
            else:
                frames[cid] = cam.get_image()
        return frames

    def _compute_hit_zoom_crop_bounds(
        self,
        frame_shape: tuple,
        entry_pt: np.ndarray,
        dart_line: list | None = None,
        crop_size: int = 120,
    ) -> tuple[int, int, int, int]:
        h, w = frame_shape[:2]
        box_w = min(w, 2 * crop_size)
        box_h = min(h, 2 * crop_size)
        half_w = box_w // 2
        half_h = box_h // 2

        ex = float(np.clip(entry_pt[0], 0, max(0, w - 1)))
        ey = float(np.clip(entry_pt[1], 0, max(0, h - 1)))

        cx_f, cy_f = ex, ey
        if dart_line is not None and len(dart_line) >= 2:
            p1 = np.asarray(dart_line[0], dtype=np.float32)[:2]
            p2 = np.asarray(dart_line[1], dtype=np.float32)[:2]
            entry_arr = np.array([ex, ey], dtype=np.float32)
            d1 = float(np.linalg.norm(p1 - entry_arr))
            d2 = float(np.linalg.norm(p2 - entry_arr))
            near_dist = min(d1, d2)
            tail_pt = p1 if d1 >= d2 else p2
            if near_dist <= crop_size:
                entry_margin_x = min(60, half_w)
                entry_margin_y = min(60, half_h)
                max_shift_x = max(0, half_w - entry_margin_x)
                max_shift_y = max(0, half_h - entry_margin_y)
                shift_x = float(
                    np.clip(0.35 * (tail_pt[0] - ex), -max_shift_x, max_shift_x)
                )
                shift_y = float(
                    np.clip(0.35 * (tail_pt[1] - ey), -max_shift_y, max_shift_y)
                )
                cx_f = ex + shift_x
                cy_f = ey + shift_y

        cx, cy = int(round(cx_f)), int(round(cy_f))
        x1 = max(0, min(w - box_w, cx - half_w))
        y1 = max(0, min(h - box_h, cy - half_h))
        x2 = x1 + box_w
        y2 = y1 + box_h
        return x1, y1, x2, y2

    def _generate_hit_zoom(
        self,
        dart_coord: np.ndarray,
        reporting_cams: list,
        kept_indices: list | None = None,
        crop_size: int = 120,
    ) -> bytes:
        try:
            inlier_cams = []
            if kept_indices and reporting_cams:
                inlier_cams = [
                    reporting_cams[i]
                    for i in kept_indices
                    if 0 <= i < len(reporting_cams)
                ]

            ordered_cams = []
            for cam in (
                inlier_cams + list(reporting_cams) + list(self.cameras.values())
            ):
                if cam not in ordered_cams:
                    ordered_cams.append(cam)

            best_candidate = None
            best_score = None

            for cam in ordered_cams:
                frame = cam.data.get("frame") if hasattr(cam, "data") else None
                if frame is None or getattr(frame, "size", 0) == 0:
                    continue

                h, w = frame.shape[:2]
                entry_pt = None
                if hasattr(cam, "project_board_point"):
                    entry_pt = cam.project_board_point(dart_coord)

                has_projected = entry_pt is not None
                if entry_pt is None:
                    dart_line = getattr(cam, "current_dart_line", None)
                    if dart_line is not None and len(dart_line) >= 2:
                        entry_pt = np.asarray(dart_line[-1], dtype=np.float32)[:2]
                    else:
                        continue

                ex, ey = float(entry_pt[0]), float(entry_pt[1])
                in_bounds = (0.0 <= ex < float(w)) and (0.0 <= ey < float(h))
                is_inlier = cam in inlier_cams
                confidence = float(getattr(cam, "current_dart_confidence", 0.0))

                candidate_score = (
                    1 if has_projected else 0,
                    1 if in_bounds else 0,
                    1 if is_inlier else 0,
                    confidence,
                )
                if best_score is None or candidate_score > best_score:
                    best_score = candidate_score
                    best_candidate = (cam, frame, entry_pt)

            if best_candidate is None:
                return b""

            best_cam, frame, entry_pt = best_candidate
            x1, y1, x2, y2 = self._compute_hit_zoom_crop_bounds(
                frame.shape,
                entry_pt,
                getattr(best_cam, "current_dart_line", None),
                crop_size=crop_size,
            )
            cropped = frame[y1:y2, x1:x2]
            if cropped.size > 0:
                ok, enc = cv2.imencode(
                    ".jpg", cropped, [int(cv2.IMWRITE_JPEG_QUALITY), 80]
                )
                if ok:
                    return enc.tobytes()
        except Exception as e:
            self.logger.warning(f"Failed to generate hit zoom snapshot: {e}")
        return b""

    def compute_dart(self, event_id: str | None = None):
        if event_id is None:
            event_id = generate_event_id()

        lines = []
        reporting_cams = []
        camera_analyses = [cam.get_camera_debug_data() for cam in self.cameras.values()]

        for id, cam in self.cameras.items():
            if cam.has_valid_dart():
                dist = np.linalg.norm(
                    cam.current_dart_line[0] - cam.current_dart_line[1]
                )
                self.logger.debug(f"Camera {id} found line with length {dist}")
                triangulation_line = (
                    cam.get_undistorted_dart_line()
                    if hasattr(cam, "get_undistorted_dart_line")
                    else cam.current_dart_line
                )
                lines.append(
                    (
                        points_to_line(triangulation_line),
                        cam.get_projection_matrix(),
                    )
                )
                reporting_cams.append(cam)
            else:
                self.logger.debug(f"Camera {id} does not have a valid dart line")

        has_disagreement = any(
            getattr(cam, "current_dart_disagreement", False)
            for cam in reporting_cams
        )

        required_threshold = max(settings.CONSENSUS_THRESHOLD, 2)
        self.logger.debug(
            f"Using {len(lines)} Cameras for triangulation (required consensus threshold: {required_threshold})"
        )

        if len(reporting_cams) < required_threshold:
            self.logger.warning(
                f"Consensus threshold not met: only {len(reporting_cams)} cameras found valid dart lines (required at least {required_threshold})"
            )
            cv_debug_evt = service_pb2.CvDebugEvent(
                event_id=event_id,
                timestamp_ms=int(time.time() * 1000),
                stage_name="triangulation_failed",
                confidence=0.0,
                camera_analyses=camera_analyses,
                has_disagreement=has_disagreement,
            )
            self.publish_cv_debug(cv_debug_evt)
            return

        pos1, pos2, kept_indices = compute_3d_line_robust(lines)

        if pos1 is None or pos2 is None:
            self.logger.warn("Not enough lines found or robust triangulation failed")
            cv_debug_evt = service_pb2.CvDebugEvent(
                event_id=event_id,
                timestamp_ms=int(time.time() * 1000),
                stage_name="triangulation_failed",
                confidence=0.0,
                camera_analyses=camera_analyses,
                has_disagreement=has_disagreement,
            )
            self.publish_cv_debug(cv_debug_evt)
            return

        dart_coord = intersect_line_plane(pos1, pos2 - pos1, [0, 0, 1, 0])
        mult, section = coords_to_score(dart_coord)
        self.logger.info(f" Detected {mult} {section} {dart_coord}")

        # Crop hit zoom snapshot around projected 3D board entry point (via cv2.projectPoints)
        hit_zoom_bytes = self._generate_hit_zoom(
            dart_coord, reporting_cams, kept_indices
        )
        self.latest_hit_zoom = hit_zoom_bytes

        score_obj = service_pb2.SingleDartScore(
            coords=service_pb2.Coordinate(
                x=float(dart_coord[0]), y=float(dart_coord[1])
            ),
            section=section,
            multiplicity=mult,
            hit_zoom_jpeg=hit_zoom_bytes,
            event_id=event_id,
        )
        self.publish_score(score_obj)

        cv_debug_evt = service_pb2.CvDebugEvent(
            event_id=event_id,
            timestamp_ms=int(time.time() * 1000),
            stage_name="triangulation_success",
            board_2d_point=service_pb2.Coordinate(
                x=float(dart_coord[0]), y=float(dart_coord[1])
            ),
            confidence=1.0,
            camera_analyses=camera_analyses,
            has_disagreement=has_disagreement,
            dart_score=score_obj,
        )
        self.publish_cv_debug(cv_debug_evt)

        # Stage complete throw event into _staging awaiting Turn Feedback
        if self.enable_dataset_staging:
            try:
                raw_frames = {
                    cid: (cam.data.get("before_frame"), cam.data.get("frame"))
                    for cid, cam in self.cameras.items()
                }
                stage_dataset_event(
                    cv_debug_evt,
                    raw_frames=raw_frames,
                )
                cleanup_expired_staging()
            except Exception as e:
                self.logger.error(f"Failed to stage dataset event: {e}")

    def process(self):
        self.set_state(service_pb2.SystemStatus.IDLE)
        last_status_publish = time.time()

        while True:
            now = time.time()
            self._loop_count += 1
            elapsed = now - self._last_fps_time
            if elapsed >= 1.0:
                self.fps = float(self._loop_count / elapsed)
                self._loop_count = 0
                self._last_fps_time = now

            if now - last_status_publish >= 2.0:
                self.publish_status(self.get_current_status())
                last_status_publish = now

            motion_votes = 0
            overmotion_detected = False

            for cid, cam in self.cameras.items():
                pixels, percent, motion, overmotion = cam.detect_motion()
                if overmotion:
                    overmotion_detected = True
                    self.logger.debug(
                        f"Overmotion detected on camera {cid}, sleeping for {settings.OVERMOTION_TIME}"
                    )
                    self.set_state(
                        service_pb2.SystemStatus.OVERMOTION_DETECTED,
                        "Overmotion detected",
                    )
                    time.sleep(settings.OVERMOTION_TIME)
                    for id_c, cam_c in self.cameras.items():
                        cam_c.clear_camera()
                    break
                if motion:
                    motion_votes += 1

            if overmotion_detected:
                time.sleep(0.1)
                self.set_state(service_pb2.SystemStatus.IDLE)
                continue

            if (
                motion_votes >= 1
                and self.current_state != service_pb2.SystemStatus.MOTION_DETECTED
            ):
                self.set_state(service_pb2.SystemStatus.MOTION_DETECTED)

            if motion_votes >= settings.CONSENSUS_THRESHOLD:
                self.set_state(service_pb2.SystemStatus.PROCESSING_DART)
                throw_event_id = generate_event_id()

                # Stage 1: Motion Detected debug event
                motion_cdd = [
                    cam.get_camera_debug_data() for cam in self.cameras.values()
                ]
                self.publish_cv_debug(
                    service_pb2.CvDebugEvent(
                        event_id=f"{throw_event_id}_motion",
                        timestamp_ms=int(time.time() * 1000),
                        stage_name="motion_detected",
                        camera_analyses=motion_cdd,
                    )
                )

                # Wait for dart motion to settle
                time.sleep(settings.MOTION_SUCCESS_TIME)

                # Stage 2: Settled frame capture & Dart line detection executed in parallel
                with futures.ThreadPoolExecutor(
                    max_workers=max(len(self.cameras), 1)
                ) as executor:
                    list(executor.map(lambda c: c.detect_dart(), self.cameras.values()))

                # Retry for cameras that did not detect a valid dart line
                max_retries_per_cam = 2
                for retry in range(max_retries_per_cam):
                    cams_without_dart = [
                        cam
                        for cam in self.cameras.values()
                        if not cam.has_valid_dart()
                    ]
                    if not cams_without_dart:
                        break
                    self.logger.debug(
                        f"Retrying dart detection for {len(cams_without_dart)} cameras without dart (attempt {retry + 1}/{max_retries_per_cam})"
                    )
                    time.sleep(0.05)
                    with futures.ThreadPoolExecutor(
                        max_workers=max(len(cams_without_dart), 1)
                    ) as executor:
                        list(
                            executor.map(
                                lambda c: c.detect_dart(), cams_without_dart
                            )
                        )

                dart_cdd = [
                    cam.get_camera_debug_data() for cam in self.cameras.values()
                ]
                self.publish_cv_debug(
                    service_pb2.CvDebugEvent(
                        event_id=f"{throw_event_id}_dart",
                        timestamp_ms=int(time.time() * 1000),
                        stage_name="dart_detection",
                        camera_analyses=dart_cdd,
                    )
                )

                # Stage 3 & 4: Triangulation (evaluates consensus threshold internally)
                self.compute_dart(event_id=throw_event_id)

                for id, cam in self.cameras.items():
                    cam.clear_camera()
                self.set_state(service_pb2.SystemStatus.IDLE)

            time.sleep(0.005)

