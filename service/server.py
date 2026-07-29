import logging
from concurrent import futures
import sys
import os
os.environ["GRPC_VERBOSITY"] = "DEBUG"
os.environ["GRPC_TRACE"] = "http,http2_stream_state"
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

try:
    from service import service_pb2, service_pb2_grpc
except ImportError:
    import service_pb2, service_pb2_grpc

import grpc
import cv2
import asyncio
import numpy as np
import time
import threading
from board_manager import BoardManager
from zeroconf import ServiceInfo, Zeroconf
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


def broadcast_service():
    # 1. Gather network info
    desc = {"version": "0.1.0"}
    hostname = socket.gethostname()
    local_ip = get_local_ip()

    # 2. Define the service
    # Type format: _service._protocol.local.
    info = ServiceInfo(
        "_grpc._tcp.local.",
        f"TrebleServer._grpc._tcp.local.",
        addresses=[socket.inet_aton(local_ip)],
        port=50051,
        properties=desc,
        server=f"{hostname}.local.",
    )

    zc = Zeroconf()
    logger.info(f"Broadcasting {info.name} on {local_ip}:50051...")
    zc.register_service(info)

    try:
        # This keeps the registration alive.
        # In a background thread, this loop can just sleep.
        while True:
            time.sleep(1)
    except KeyboardInterrupt:
        pass
    finally:
        print("Unregistering...")
        zc.unregister_service(info)
        zc.close()


class TrebleServer(service_pb2_grpc.TrebleService):
    def __init__(self, board_manager):
        self.board_manager = board_manager

    def GetBoardConfig(self, request, context):
        return self.board_manager.get_config()

    def SetBoardConfig(self, request, context):
        return self.board_manager.configure(request)

    def GetCameraPicture(self, request, context):
        if not request.cam_id in self.board_manager.cameras:
            return
        img = self.board_manager.cameras[request.cam_id].data["frame"]
        _, enc = cv2.imencode(".jpg", img)
        img_bytes = enc.tobytes()
        logger.debug(f"Converted {len(img_bytes)} bytes")
        return service_pb2.CameraImage(
            cam_id=request.cam_id,
            image=service_pb2.Picture(data=img_bytes, encoding="jpg"),
        )

    def StreamScores(self, request, context):
        name = f"{np.random.rand()}.{time.process_time_ns()}"
        logger.debug(f"connected {name} {request} {context}")
        try:
            q = self.board_manager.queue.register(name)
            while True:
                item = q.get()
                yield item
                time.sleep(0.1)
        except asyncio.CancelledError:
            print("Client Disconnected")
        finally:
            self.board_manager.queue.remove(name)


def serve(board_manager):

    server = grpc.server(futures.ThreadPoolExecutor(max_workers=10))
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
    board_manager = BoardManager(logger, [int(i) for i in sys.argv[1:]])

    server_thread = threading.Thread(target=lambda: serve(board_manager), daemon=True)
    server_thread.start()

    board_manager.process()


if __name__ == "__main__":
    main()
