import logging
from concurrent import futures
import sys
import os
import queue

# Add both repository root and service dir to sys.path
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

try:
    from service import service_pb2
except ImportError:
    import service_pb2

try:
    from service import service_pb2_grpc
except ImportError:
    try:
        import service_pb2_grpc
    except ImportError:
        service_pb2_grpc = None

import grpc
import cv2
import asyncio
import numpy as np
import time
import threading
try:
    from service import settings
    from service.board_manager import BoardManager
    from service.dataset_review import (
        get_dataset_sample,
        get_dataset_sample_image,
        list_dataset_samples,
        rerun_dataset_sample,
        verify_dataset_sample,
    )
    from service.utils.debug_storage import get_debug_frame, promote_staged_event
    from service.mjpeg_server import start_mjpeg_server
except ImportError:
    import settings
    from board_manager import BoardManager
    from dataset_review import (
        get_dataset_sample,
        get_dataset_sample_image,
        list_dataset_samples,
        rerun_dataset_sample,
        verify_dataset_sample,
    )
    from utils.debug_storage import get_debug_frame, promote_staged_event
    from mjpeg_server import start_mjpeg_server

try:
    from zeroconf import ServiceInfo, Zeroconf
except ImportError:
    ServiceInfo = None
    Zeroconf = None
import socket


logging.basicConfig(
    level=logging.DEBUG, format="%(asctime)s - %(levelname)s - %(message)s"
)
logger = logging.getLogger("server")


def get_local_ip():
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        s.connect(("8.8.8.8", 1))
        return s.getsockname()[0]
    except:
        return "127.0.0.1"
    finally:
        s.close()


def _sanitize_mdns_instance_label(name: str, fallback: str = "TrebleServer") -> str:
    """Return a DNS-label-safe mDNS instance prefix (<= 63 UTF-8 bytes, no dots)."""
    cleaned = name.replace(".", "-").strip()
    if not cleaned:
        return fallback
    encoded = cleaned.encode("utf-8")
    if len(encoded) > 63:
        cleaned = encoded[:63].decode("utf-8", errors="ignore").strip()
    return cleaned or fallback


def build_mdns_service_info(
    board_name: str | None = None,
    port: int = 50051,
    local_ip: str | None = None,
    hostname: str | None = None,
):
    """Build the Zeroconf ServiceInfo advertising this Board Server."""
    if ServiceInfo is None:
        return None
    resolved_name = (board_name or settings.BOARD_NAME).strip() or "TrebleServer"
    resolved_host = hostname or socket.gethostname()
    resolved_ip = local_ip or get_local_ip()
    instance_label = _sanitize_mdns_instance_label(resolved_name)
    desc = {
        "version": "0.1.0",
        "app": "treble",
        "name": resolved_name,
    }
    return ServiceInfo(
        "_grpc._tcp.local.",
        f"{instance_label}._grpc._tcp.local.",
        addresses=[socket.inet_aton(resolved_ip)],
        port=port,
        properties=desc,
        server=f"{resolved_host}.local.",
    )


def broadcast_service():
    if Zeroconf is None or ServiceInfo is None:
        logger.warning("zeroconf package not installed; skipping mDNS advertisement")
        return

    local_ip = get_local_ip()
    info = build_mdns_service_info(local_ip=local_ip)

    zc = Zeroconf()
    logger.info(f"Broadcasting {info.name} on {local_ip}:50051...")
    zc.register_service(info)

    try:
        while True:
            time.sleep(1)
    except KeyboardInterrupt:
        pass
    finally:
        print("Unregistering...")
        zc.unregister_service(info)
        zc.close()


_BaseServicer = (
    service_pb2_grpc.TrebleService if service_pb2_grpc is not None else object
)


class TrebleServer(_BaseServicer):
    def __init__(self, board_manager):
        self.board_manager = board_manager

    def GetBoardConfig(self, request, context):
        return self.board_manager.get_config()

    def SetBoardConfig(self, request, context):
        return self.board_manager.configure(request)

    def GetCameraPicture(self, request, context):
        if request.cam_id not in self.board_manager.cameras:
            context.set_code(grpc.StatusCode.NOT_FOUND)
            context.set_details(f"Camera {request.cam_id} not found")
            return service_pb2.CameraImage()
        cam = self.board_manager.cameras[request.cam_id]
        lock = getattr(cam, "_lock", None)
        if lock is not None:
            with lock:
                img = cam.data.get("frame")
                if img is None:
                    img = getattr(cam, "frame", None)
        else:
            img = cam.data.get("frame")
            if img is None:
                img = getattr(cam, "frame", None)
        if img is None and hasattr(cam, "get_image"):
            img = cam.get_image()
        if img is None:
            context.set_code(grpc.StatusCode.UNAVAILABLE)
            context.set_details(f"No frame captured yet for camera {request.cam_id}")
            return service_pb2.CameraImage()
        ok, enc = cv2.imencode(".jpg", img)
        if not ok or enc is None:
            context.set_code(grpc.StatusCode.INTERNAL)
            context.set_details(f"Failed to encode frame for camera {request.cam_id}")
            return service_pb2.CameraImage()
        img_bytes = enc.tobytes()
        logger.debug(f"Converted {len(img_bytes)} bytes")
        return service_pb2.CameraImage(
            cam_id=request.cam_id,
            image=service_pb2.Picture(data=img_bytes, encoding="jpg"),
        )

    def StreamScores(self, request, context):
        sub_id, q = self.board_manager.subscribe("scores")
        logger.debug(f"Client connected to StreamScores (id: {sub_id})")
        try:
            while context.is_active():
                try:
                    item = q.get(timeout=1.0)
                    yield item
                except queue.Empty:
                    continue
        except Exception as e:
            logger.debug(f"StreamScores client {sub_id} disconnected: {e}")
        finally:
            self.board_manager.unsubscribe("scores", sub_id)

    def StreamSystemStatus(self, request, context):
        sub_id, q = self.board_manager.subscribe("status")
        logger.debug(f"Client connected to StreamSystemStatus (id: {sub_id})")
        try:
            initial_status = self.board_manager.get_current_status()
            if initial_status:
                yield initial_status

            while context.is_active():
                try:
                    status = q.get(timeout=1.0)
                    yield status
                except queue.Empty:
                    continue
        except Exception as e:
            logger.debug(f"StreamSystemStatus client {sub_id} disconnected: {e}")
        finally:
            self.board_manager.unsubscribe("status", sub_id)

    def StreamCvDebug(self, request, context):
        sub_id, q = self.board_manager.subscribe("cv_debug")
        logger.debug(f"Client connected to StreamCvDebug (id: {sub_id})")
        try:
            while context.is_active():
                try:
                    event = q.get(timeout=1.0)
                    yield event
                except queue.Empty:
                    continue
        except Exception as e:
            logger.debug(f"StreamCvDebug client {sub_id} disconnected: {e}")
        finally:
            self.board_manager.unsubscribe("cv_debug", sub_id)

    def GetDebugImage(self, request, context):
        if not request.image_id:
            context.set_code(grpc.StatusCode.INVALID_ARGUMENT)
            context.set_details("image_id parameter is required")
            return service_pb2.CameraImage()

        img_bytes = get_debug_frame(request.image_id)
        if img_bytes is None:
            context.set_code(grpc.StatusCode.NOT_FOUND)
            context.set_details(f"Debug image '{request.image_id}' not found")
            return service_pb2.CameraImage()

        return service_pb2.CameraImage(
            cam_id="",
            image=service_pb2.Picture(data=img_bytes, encoding="jpg"),
        )

    def ListCameras(self, request, context):
        return self.board_manager.list_cameras()

    def GetCalibrationWireframe(self, request, context):
        return self.board_manager.get_calibration_wireframe(request)

    def AutoDetectCorners(self, request, context):
        if (
            hasattr(self.board_manager, "cameras")
            and request.cam_id not in self.board_manager.cameras
        ):
            if context is not None:
                context.set_code(grpc.StatusCode.NOT_FOUND)
                context.set_details(f"Camera {request.cam_id} not found")
            return service_pb2.CameraConfig(cam_id=request.cam_id, corners=[])
        return self.board_manager.auto_detect_corners(request.cam_id)

    def SubmitTurnFeedback(self, request, context):
        promoted = 0
        pruned = 0
        missing = 0
        for item in request.outcomes:
            if not item.event_id:
                missing += 1
                continue
            try:
                result = promote_staged_event(
                    event_id=item.event_id,
                    outcome_type=item.outcome,
                    corrected_multiplicity=item.corrected_multiplicity,
                    corrected_section=item.corrected_section,
                )
                if result == "promoted":
                    promoted += 1
                elif result == "pruned":
                    pruned += 1
                else:
                    missing += 1
            except Exception as e:
                logger.warning(f"Failed to process feedback for {item.event_id}: {e}")
                missing += 1

        return service_pb2.ConfigStatus(
            status=service_pb2.StatusType.SUCCESS,
            status_text=f"promoted={promoted} pruned={pruned} missing={missing}",
        )

    def ListDatasetSamples(self, request, context):
        return list_dataset_samples(
            filter_mode=request.filter,
        )

    def GetDatasetSample(self, request, context):
        if not request.event_id:
            if context is not None:
                context.set_code(grpc.StatusCode.INVALID_ARGUMENT)
                context.set_details("event_id is required")
            return service_pb2.GetDatasetSampleResponse()
        resp = get_dataset_sample(
            request.event_id,
            include_images=request.include_images,
        )
        if resp is None:
            if context is not None:
                context.set_code(grpc.StatusCode.NOT_FOUND)
                context.set_details(f"Dataset sample '{request.event_id}' not found")
            return service_pb2.GetDatasetSampleResponse()
        return resp

    def RerunDatasetSample(self, request, context):
        if not request.event_id:
            if context is not None:
                context.set_code(grpc.StatusCode.INVALID_ARGUMENT)
                context.set_details("event_id is required")
            return service_pb2.DatasetSampleSummary()
        summary = rerun_dataset_sample(request.event_id)
        if summary is None:
            if context is not None:
                context.set_code(grpc.StatusCode.NOT_FOUND)
                context.set_details(f"Dataset sample '{request.event_id}' not found")
            return service_pb2.DatasetSampleSummary()
        return summary

    def GetDatasetSampleImage(self, request, context):
        if not request.event_id or not request.cam_id:
            if context is not None:
                context.set_code(grpc.StatusCode.INVALID_ARGUMENT)
                context.set_details("event_id and cam_id are required")
            return service_pb2.Picture()
        pic = get_dataset_sample_image(
            request.event_id,
            request.cam_id,
            frame_type=request.frame_type,
        )
        if pic is None:
            if context is not None:
                context.set_code(grpc.StatusCode.NOT_FOUND)
                context.set_details(
                    f"Dataset sample image '{request.event_id}' cam '{request.cam_id}' not found"
                )
            return service_pb2.Picture()
        return pic

    def VerifyDatasetSample(self, request, context):
        if not request.event_id:
            return service_pb2.ConfigStatus(
                status=service_pb2.StatusType.FAIL,
                status_text="event_id is required",
            )
        ok, msg = verify_dataset_sample(
            event_id=request.event_id,
            delete_sample=request.delete_sample,
            updated_label=request.updated_label
            if request.HasField("updated_label")
            else None,
        )
        return service_pb2.ConfigStatus(
            status=service_pb2.StatusType.SUCCESS
            if ok
            else service_pb2.StatusType.FAIL,
            status_text=msg,
        )




def serve(board_manager):
    max_msg_length = 64 * 1024 * 1024  # 64 MiB
    server = grpc.server(
        futures.ThreadPoolExecutor(max_workers=64),
        options=[
            ("grpc.max_send_message_length", max_msg_length),
            ("grpc.max_receive_message_length", max_msg_length),
        ],
    )
    service_pb2_grpc.add_TrebleServiceServicer_to_server(
        TrebleServer(board_manager), server
    )
    server.add_insecure_port("[::]:50051")
    server.start()
    logger.info("SERVER started")
    server.wait_for_termination()


def main():
    mdns_thread = threading.Thread(target=broadcast_service, daemon=True)
    mdns_thread.start()
    board_manager = BoardManager(logger, sys.argv[1:])

    server_thread = threading.Thread(target=lambda: serve(board_manager), daemon=True)
    server_thread.start()

    start_mjpeg_server(board_manager, port=8082)

    board_manager.process()


if __name__ == "__main__":
    main()
