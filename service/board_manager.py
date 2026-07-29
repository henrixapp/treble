import time
from utils import darts
from utils.fs import load_file_np, save_file_np, load_file_json, save_file_json
from utils.darts import coords_to_score
from utils.queue import OneInputQueue
from service import service_pb2
import settings
import cv2
from sklearn.decomposition import PCA
from utils.geometry import (
    compute_3d_line,
    intersect_line_plane,
    points_to_line,
    slopeInDegreeFromLine,
)
import numpy as np
import os
import json
from google.protobuf.json_format import Parse


class DartCamera(object):
    def __init__(self, cam_id, logger):
        self.cam_id = cam_id
        self.logger = logger
        self.stream = cv2.VideoCapture(cam_id, cv2.CAP_V4L2)
        if not self.stream.isOpened():
            self.logger.error(f"CAMERA {cam_id} not opened")
        self.stream.set(cv2.CAP_PROP_FRAME_WIDTH, settings.CAMERA_WIDTH)  # 640
        self.stream.set(cv2.CAP_PROP_FRAME_HEIGHT, settings.CAMERA_HEIGHT)  # 480

        (self.grabbed, self.frame) = self.stream.read()

        # Initialize camera's global data structure
        if self.grabbed:
            self.h, self.w, _ = self.frame.shape
            self.data = {
                "frame_delta": np.zeros((self.h, self.w, 3), dtype=np.uint8),
                "frame": None,
                "motion_detected": False,
                "prev_gray": None,
                "total_pixels": 0,
            }
        else:
            logger.error(f"CAMERA {cam_id} failed")
        self.camera_matrix = load_file_np(f"{settings.CONFIG_DIR}/cam{cam_id}.mtx.npy")
        self.dist_coeffs = load_file_np(f"{settings.CONFIG_DIR}/cam{cam_id}.dist.npy")
        self.tvec = load_file_np(f"{settings.CONFIG_DIR}/cam{cam_id}.tvec.npy")[0]
        self.rvec = load_file_np(f"{settings.CONFIG_DIR}/cam{cam_id}.rvec.npy")[0]
        self.current_dart_line = None
        self.configured = (
            self.camera_matrix is not None and self.dist_coeffs is not None
        )
        self.camera_config = load_file_json(
            f"{settings.CONFIG_DIR}/cam{cam_id}.cfg.json"
        )
        if self.camera_config is not None:
            self.camera_config = Parse(
                json.dumps(self.camera_config), service_pb2.CameraConfig()
            )

    def get_image(self):
        (self.grabbed, frame) = self.stream.read()
        return frame

    def debug_image(self):
        img = self.data["frame"].copy()
        if self.current_dart_line is not None:
            cv2.line(
                img,
                self.current_dart_line[0].astype(np.int32),
                self.current_dart_line[1].astype(np.int32),
                (255, 0, 255),
                3,
            )
        if self.camera_matrix is not None:
            angle = 9
            points = [np.array([0.0, 0.0, 0])]
            for j in range(20):
                angle += 18
                point = np.array(
                    [np.sin(np.deg2rad(angle)), -np.cos(np.deg2rad(angle)), 0.0]
                )
                points += [point]
            img_points, _ = cv2.projectPoints(
                np.array(points),
                self.rvec,
                self.tvec,
                self.camera_matrix,
                self.dist_coeffs,
            )
            for j in range(20):

                cv2.line(
                    img,
                    img_points[0].ravel().astype(np.int32),
                    img_points[1 + j].ravel().astype(np.int32),
                    (124, 24, 124),
                    3,
                )
                # cv2.putText(
                #     img,
                # )

        cv2.imwrite(f"{settings.DEBUG_DIR}/cam_{self.cam_id}.png", img)
        cv2.imwrite(
            f"{settings.DEBUG_DIR}/cam_{self.cam_id}.delta.png",
            self.data["frame_delta"],
        )

    def get_projection_matrix(self):
        # 1. Convert the rotation vector (rvec) to a 3x3 rotation matrix (R)
        R, _ = cv2.Rodrigues(self.rvec)

        # 2. Form the 3x4 Extrinsic Matrix [R|t]
        # np.hstack stacks arrays horizontally
        Extrinsic_Matrix = np.hstack((R, self.tvec))

        # 3. Compute the 3x4 Projection Matrix P = K * [R|t]
        P = self.camera_matrix @ Extrinsic_Matrix

        return P

    def detect_motion(self):
        """ "
        Performs motion detection logic for a single camera and updates its status.
        """
        current_frame = self.get_image()
        self.data["frame"] = current_frame
        # 1. Preprocess current frame
        gray_current = cv2.cvtColor(current_frame, cv2.COLOR_BGR2GRAY)
        gray_current = cv2.GaussianBlur(gray_current, (21, 21), 0)
        prev_gray = self.data["prev_gray"]
        total_pixels = current_frame.shape[0] * current_frame.shape[1]

        if current_frame is None or prev_gray is None or total_pixels == 0:

            self.data["prev_gray"] = gray_current
            return 0, 0.0, False, False

        # 2. Compute difference and threshold
        frame_delta = cv2.absdiff(prev_gray, gray_current)
        # Threshold: Pixels with difference > 30 are considered changed
        thresh = cv2.threshold(frame_delta, 30, 255, cv2.THRESH_BINARY)[1]
        thresh = cv2.dilate(thresh, None, iterations=2)  # Fill in holes

        # 3. Calculate metrics
        changed_pixels = cv2.countNonZero(thresh)
        percent_change = (changed_pixels / total_pixels) * 100

        # 4. Check criteria
        is_motion = (changed_pixels > settings.MIN_PIXEL_CHANGE) and (
            percent_change < settings.MAX_PERCENT_CHANGE
        )
        is_over_motion = settings.MAX_PERCENT_CHANGE < percent_change
        # 5. Update global state for next iteration
        if is_motion and not is_over_motion:
            self.data["frame_delta"] = frame_delta
            return changed_pixels, percent_change, is_motion, is_over_motion
        self.data["prev_gray"] = gray_current
        self.data["motion_detected"] = is_motion

        return changed_pixels, percent_change, is_motion, is_over_motion

    def clear_camera(self):
        current_frame = self.get_image()
        self.data["frame"] = current_frame
        # 1. Preprocess current frame
        gray_current = cv2.cvtColor(current_frame, cv2.COLOR_BGR2GRAY)
        gray_current = cv2.GaussianBlur(gray_current, (21, 21), 0)
        self.data["prev_gray"] = gray_current

    def detect_dart(self):
        delta = self.data["frame_delta"]
        # TODO: idea dynamic thresholding
        _, thresh = cv2.threshold(
            delta, settings.MIN_DART_DELTA_THRESHOLD, 255, cv2.THRESH_BINARY
        )
        if not np.any(thresh > 0):
            self.logger.debug("no point found")
            return
        y_coords, x_coords = np.where(thresh > 0)
        points = np.column_stack((x_coords, y_coords))
        # 2. Grid Downsampling (The "Density Fix")
        # Change 'grid_size' to control how much you "thin out" the dense areas
        grid_size = 4
        # This rounds coordinates to the nearest 'grid_size' and keeps unique ones
        downsampled_points = np.unique((points // grid_size) * grid_size, axis=0)
        if len(downsampled_points) < 2:
            return
        pca = PCA(n_components=1)

        pca.fit(downsampled_points)
        # Calculate the start and end of the line for visualization
        mean = pca.mean_
        direction = pca.components_[0]
        projected = pca.transform(points)
        p1 = mean + projected.min() * direction
        p2 = mean + projected.max() * direction
        self.logger.debug(f"{(self.cam_id,p1,p2)}")
        self.current_dart_line = [p1, p2]
        self.debug_image()

    def darts_removed(self):
        self.current_dart_line = None

    def get_config(self):
        if self.camera_config is None:
            return service_pb2.CameraConfig(cam_id=self.cam_id, corners=[])
        return self.camera_config

    def configure(self, corners):
        self.camera_config = service_pb2.CameraConfig(
            cam_id=self.cam_id, corners=corners
        )
        save_file_json(
            f"{settings.CONFIG_DIR}/cam{self.cam_id}.cfg.json", self.camera_config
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
                save_file_np(f"{settings.CONFIG_DIR}/cam{self.cam_id}.mtx.npy", mtx)
                save_file_np(f"{settings.CONFIG_DIR}/cam{self.cam_id}.dist.npy", dist)
                save_file_np(f"{settings.CONFIG_DIR}/cam{self.cam_id}.rvec.npy", rvecs)
                save_file_np(f"{settings.CONFIG_DIR}/cam{self.cam_id}.tvec.npy", tvecs)
                self.logger.info("saved files")
                self.camera_matrix = mtx
                self.tvec = tvecs[0]
                self.rvec = rvecs[0]
                self.dist_coeffs = dist
                return True
            # get new camera coords
        if len(corners) > 5:
            # Ensure points are in the correct format (required by some solvePnP flags)
            objectPoints = np.array([darts.corner_positions[c.name] for c in corners])
            imagePoints = np.array(
                [[corner.image_coord.x, corner.image_coord.y] for corner in corners]
            )
            objectPoints = objectPoints.astype(np.float32)
            imagePoints = imagePoints.astype(np.float32)

            # Perform PnP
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
                    f"{settings.CONFIG_DIR}/cam{self.cam_id}.rvec.npy", np.array([rvec])
                )
                save_file_np(
                    f"{settings.CONFIG_DIR}/cam{self.cam_id}.tvec.npy", np.array([tvec])
                )
                self.logger.info("Computed rvec, tvec")


class BoardManager(object):
    def __init__(self, logger, cam_ids):
        self.queue = OneInputQueue()
        self.logger = logger
        self.cameras = {c: DartCamera(c, logger) for c in cam_ids}

    def configure(self, board_config) -> service_pb2.ConfigStatus:
        for cam_config in board_config.camera_configs:
            self.cameras[cam_config.cam_id].configure(cam_config.corners)
        return service_pb2.ConfigStatus(status=1, status_text="fertig")

    def get_config(self):
        return service_pb2.BoardConfig(
            camera_configs=[cam.get_config() for _, cam in self.cameras.items()]
        )

    def compute_dart(self):
        lines = []
        for id, cam in self.cameras.items():
            if cam.current_dart_line is not None and cam.configured:
                dist = np.linalg.norm(
                    cam.current_dart_line[0] - cam.current_dart_line[1]
                )
                line = cam.current_dart_line
                vec = line[1] - line[0]
                self.logger.debug(f"Camera {id} found line with length {dist}")

                if (
                    dist > settings.DART_MAX_LENGTH_PX
                    or dist < settings.DART_MIN_LENGTH_PX
                ):
                    self.logger.debug(f" rejected edge with length {dist}")
                    continue
                lines += [
                    (
                        points_to_line(cam.current_dart_line),
                        cam.get_projection_matrix(),
                    )
                ]
        self.logger.debug(f"Using {len(lines)} Cameras")
        if len(lines) < 1:
            self.logger.warn("Not enough lines found")
            return
        pos1, pos2 = compute_3d_line(lines)
        dart_coord = intersect_line_plane(pos1, pos2 - pos1, [0, 0, 1, 0])
        mult, section = coords_to_score(dart_coord)
        self.logger.info(f" Detected {mult} {section} {dart_coord}")
        self.queue.put(
            service_pb2.SingleDartScore(
                coords=service_pb2.Coordinate(x=dart_coord[0], y=dart_coord[1]),
                section=section,
                multiplicity=mult,
            )
        )

    def process(self):
        while True:
            motion_votes = 0
            for id, cam in self.cameras.items():
                pixels, percent, motion, overmotion = cam.detect_motion()
                if overmotion:
                    self.logger.debug(
                        f"Overmotion detected, sleeping for {settings.OVERMOTION_TIME}"
                    )
                    time.sleep(settings.OVERMOTION_TIME)
                    # clearing camera
                    for id, cam in self.cameras.items():
                        cam.detect_motion()
                        cam.darts_removed()
                    for id, cam in self.cameras.items():
                        cam.detect_motion()
                    motion_votes = 0
                    break
                if motion:
                    motion_votes += 1
                    if motion_votes == 1:
                        time.sleep(settings.MOTION_SUCCESS_TIME)
            if motion_votes >= settings.CONSENSUS_THRESHOLD:
                for id, cam in self.cameras.items():
                    cam.detect_motion()
                    cam.detect_dart()
                self.compute_dart()
                for id, cam in self.cameras.items():
                    cam.clear_camera()
            time.sleep(0.1)
