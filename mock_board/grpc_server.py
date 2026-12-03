"""gRPC server implementing app.henrix.treble.server.TrebleService for the Mock Board."""

from concurrent import futures
import logging
import queue
from typing import Optional

import grpc

from service import service_pb2
from mock_board.state import MockBoardState

logger = logging.getLogger("mock_board.grpc")

SERVICE_NAME = "app.henrix.treble.server.TrebleService"


class MockTrebleServicer:
    """Implements TrebleService RPCs backed by MockBoardState."""

    def __init__(self, state: MockBoardState):
        self.state = state

    def GetBoardConfig(self, request, context):
        return self.state.get_board_config()

    def SetBoardConfig(self, request, context):
        return self.state.set_board_config(request)

    def StreamScores(self, request, context):
        q = self.state.subscribe_scores()
        try:
            while context.is_active():
                try:
                    score = q.get(timeout=0.5)
                    yield score
                except queue.Empty:
                    continue
        finally:
            self.state.unsubscribe_scores(q)

    def StreamSystemStatus(self, request, context):
        q, initial = self.state.subscribe_status()
        try:
            yield initial
            while context.is_active():
                try:
                    status = q.get(timeout=0.5)
                    yield status
                except queue.Empty:
                    continue
        finally:
            self.state.unsubscribe_status(q)

    def SubmitTurnFeedback(self, request, context):
        return self.state.record_feedback(request)

    def StreamCvDebug(self, request, context):
        # Clean empty stream that stays open while the client listens
        while context.is_active():
            context.wait_for_termination(timeout=0.5) if hasattr(context, "wait_for_termination") else None
            import time
            time.sleep(0.5)
        if False:
            yield service_pb2.CvDebugEvent()

    def GetCameraPicture(self, request, context):
        img_bytes = self.state.get_camera_picture(request.cam_id)
        if img_bytes is None:
            context.set_code(grpc.StatusCode.NOT_FOUND)
            context.set_details(f"Camera {request.cam_id} not found")
            return service_pb2.CameraImage()
        return service_pb2.CameraImage(
            cam_id=request.cam_id,
            image=service_pb2.Picture(data=img_bytes, encoding="jpg"),
        )

    def GetDebugImage(self, request, context):
        return service_pb2.CameraImage()

    def ListCameras(self, request, context):
        return self.state.list_cameras()

    def GetCalibrationWireframe(self, request, context):
        return service_pb2.CalibrationWireframe(
            valid=False,
            error_message="Mock board has no physical cameras",
        )

    def AutoDetectCorners(self, request, context):
        return service_pb2.CameraConfig(cam_id=request.cam_id)

    def ListDatasetSamples(self, request, context):
        return service_pb2.ListDatasetSamplesResponse()

    def GetDatasetSample(self, request, context):
        return service_pb2.GetDatasetSampleResponse()

    def RerunDatasetSample(self, request, context):
        return service_pb2.DatasetSampleSummary(event_id=request.event_id)

    def GetDatasetSampleImage(self, request, context):
        return service_pb2.Picture()

    def VerifyDatasetSample(self, request, context):
        return service_pb2.ConfigStatus(
            status=service_pb2.StatusType.SUCCESS,
            status_text="Mock board stub",
        )


def build_generic_handler(servicer: MockTrebleServicer) -> grpc.GenericRpcHandler:
    """Build a generic gRPC handler from service_pb2 messages without needing *_pb2_grpc."""
    unary = grpc.unary_unary_rpc_method_handler
    stream = grpc.unary_stream_rpc_method_handler

    rpc_method_handlers = {
        "GetBoardConfig": unary(
            servicer.GetBoardConfig,
            request_deserializer=service_pb2.GetBoardConfigMessage.FromString,
            response_serializer=service_pb2.BoardConfig.SerializeToString,
        ),
        "SetBoardConfig": unary(
            servicer.SetBoardConfig,
            request_deserializer=service_pb2.BoardConfig.FromString,
            response_serializer=service_pb2.ConfigStatus.SerializeToString,
        ),
        "StreamScores": stream(
            servicer.StreamScores,
            request_deserializer=service_pb2.ConnectRequest.FromString,
            response_serializer=service_pb2.SingleDartScore.SerializeToString,
        ),
        "StreamSystemStatus": stream(
            servicer.StreamSystemStatus,
            request_deserializer=service_pb2.ConnectRequest.FromString,
            response_serializer=service_pb2.SystemStatus.SerializeToString,
        ),
        "StreamCvDebug": stream(
            servicer.StreamCvDebug,
            request_deserializer=service_pb2.StreamCvDebugRequest.FromString,
            response_serializer=service_pb2.CvDebugEvent.SerializeToString,
        ),
        "GetCameraPicture": unary(
            servicer.GetCameraPicture,
            request_deserializer=service_pb2.CameraImageRequest.FromString,
            response_serializer=service_pb2.CameraImage.SerializeToString,
        ),
        "GetDebugImage": unary(
            servicer.GetDebugImage,
            request_deserializer=service_pb2.DebugImageRequest.FromString,
            response_serializer=service_pb2.CameraImage.SerializeToString,
        ),
        "ListCameras": unary(
            servicer.ListCameras,
            request_deserializer=service_pb2.ListCamerasRequest.FromString,
            response_serializer=service_pb2.ListCamerasResponse.SerializeToString,
        ),
        "GetCalibrationWireframe": unary(
            servicer.GetCalibrationWireframe,
            request_deserializer=service_pb2.CameraConfig.FromString,
            response_serializer=service_pb2.CalibrationWireframe.SerializeToString,
        ),
        "AutoDetectCorners": unary(
            servicer.AutoDetectCorners,
            request_deserializer=service_pb2.CameraImageRequest.FromString,
            response_serializer=service_pb2.CameraConfig.SerializeToString,
        ),
        "SubmitTurnFeedback": unary(
            servicer.SubmitTurnFeedback,
            request_deserializer=service_pb2.SubmitTurnFeedbackRequest.FromString,
            response_serializer=service_pb2.ConfigStatus.SerializeToString,
        ),
        "ListDatasetSamples": unary(
            servicer.ListDatasetSamples,
            request_deserializer=service_pb2.ListDatasetSamplesRequest.FromString,
            response_serializer=service_pb2.ListDatasetSamplesResponse.SerializeToString,
        ),
        "GetDatasetSample": unary(
            servicer.GetDatasetSample,
            request_deserializer=service_pb2.GetDatasetSampleRequest.FromString,
            response_serializer=service_pb2.GetDatasetSampleResponse.SerializeToString,
        ),
        "RerunDatasetSample": unary(
            servicer.RerunDatasetSample,
            request_deserializer=service_pb2.RerunDatasetSampleRequest.FromString,
            response_serializer=service_pb2.DatasetSampleSummary.SerializeToString,
        ),
        "GetDatasetSampleImage": unary(
            servicer.GetDatasetSampleImage,
            request_deserializer=service_pb2.GetDatasetSampleImageRequest.FromString,
            response_serializer=service_pb2.Picture.SerializeToString,
        ),
        "VerifyDatasetSample": unary(
            servicer.VerifyDatasetSample,
            request_deserializer=service_pb2.VerifyDatasetSampleRequest.FromString,
            response_serializer=service_pb2.ConfigStatus.SerializeToString,
        ),
    }
    return grpc.method_handlers_generic_handler(SERVICE_NAME, rpc_method_handlers)


def start_grpc_server(state: MockBoardState, host: str = "[::]", port: int = 50051) -> tuple[grpc.Server, int]:
    """Create and start the native gRPC server. Returns (server, bound_port)."""
    server = grpc.server(futures.ThreadPoolExecutor(max_workers=32))
    servicer = MockTrebleServicer(state)
    server.add_generic_rpc_handlers((build_generic_handler(servicer),))
    bound_port = server.add_insecure_port(f"{host}:{port}")
    if bound_port == 0:
        raise RuntimeError(f"Failed to bind gRPC server on {host}:{port}")
    server.start()
    logger.info(f"Mock Board gRPC server listening on {host}:{bound_port}")
    return server, bound_port
