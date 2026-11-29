import unittest
import struct
import base64
import http.client
import threading
from concurrent import futures
import grpc
import sys
import os
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from service import service_pb2, service_pb2_grpc
from service.grpc_web_proxy import (
    ThreadedHTTPServer,
    GrpcWebHandler,
    create_grpc_channel,
    GRPC_CHANNEL_OPTIONS,
)


class MockTrebleService(service_pb2_grpc.TrebleService):
    def GetBoardConfig(self, request, context):
        config = service_pb2.BoardConfig()
        cam = config.camera_configs.add()
        cam.cam_id = "1"
        return config

    def StreamScores(self, request, context):
        for i in [10, 20]:
            yield service_pb2.SingleDartScore(section=i)

    def GetDatasetSample(self, request, context):
        # Return a payload larger than the default 4 MiB gRPC limit (4,194,304 bytes).
        large_bytes = b"\x89PNG" + (b"\x00" * (5 * 1024 * 1024))
        return service_pb2.GetDatasetSampleResponse(
            camera_frames=[
                service_pb2.DatasetCameraFrame(
                    cam_id="1-1",
                    before_image=service_pb2.Picture(data=large_bytes, encoding="png"),
                )
            ]
        )


class TestGrpcWebProxy(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.grpc_server = grpc.server(
            futures.ThreadPoolExecutor(max_workers=2),
            options=GRPC_CHANNEL_OPTIONS,
        )
        service_pb2_grpc.add_TrebleServiceServicer_to_server(MockTrebleService(), cls.grpc_server)
        cls.grpc_port = cls.grpc_server.add_insecure_port("127.0.0.1:50099")
        cls.grpc_server.start()

        cls.http_server = ThreadedHTTPServer(("127.0.0.1", 8099), GrpcWebHandler)
        cls.http_server.grpc_channel = create_grpc_channel("127.0.0.1:50099")
        cls.http_thread = threading.Thread(target=cls.http_server.serve_forever, daemon=True)
        cls.http_thread.start()

    @classmethod
    def tearDownClass(cls):
        cls.http_server.shutdown()
        cls.grpc_server.stop(0)

    def test_options_cors(self):
        conn = http.client.HTTPConnection("127.0.0.1", 8099)
        conn.request("OPTIONS", "/app.henrix.treble.server.TrebleService/GetBoardConfig")
        resp = conn.getresponse()
        self.assertEqual(resp.status, 200)
        self.assertIn("Access-Control-Allow-Origin", resp.headers)
        self.assertEqual(resp.headers.get("Access-Control-Allow-Origin"), "*")

    def test_unary_grpc_web(self):
        conn = http.client.HTTPConnection("127.0.0.1", 8099)
        req_frame = b"\x00\x00\x00\x00\x00"
        conn.request(
            "POST",
            "/app.henrix.treble.server.TrebleService/GetBoardConfig",
            body=req_frame,
            headers={"Content-Type": "application/grpc-web+proto"},
        )
        resp = conn.getresponse()
        self.assertEqual(resp.status, 200)
        self.assertIn("application/grpc-web", resp.headers.get("Content-Type", ""))

        body = resp.read()
        frames = []
        idx = 0
        while idx < len(body):
            flags, length = struct.unpack(">BI", body[idx:idx + 5])
            payload = body[idx + 5:idx + 5 + length]
            frames.append((flags, payload))
            idx += 5 + length

        self.assertEqual(len(frames), 2)  # 1 data frame + 1 trailer frame
        self.assertEqual(frames[0][0], 0)  # Data frame flag
        config = service_pb2.BoardConfig()
        config.ParseFromString(frames[0][1])
        self.assertEqual(config.camera_configs[0].cam_id, "1")

        self.assertEqual(frames[1][0], 128)  # Trailer frame flag (0x80)
        self.assertIn("grpc-status:0", frames[1][1].decode("utf-8"))

    def test_streaming_grpc_web(self):
        conn = http.client.HTTPConnection("127.0.0.1", 8099)
        req_frame = b"\x00\x00\x00\x00\x00"
        conn.request(
            "POST",
            "/app.henrix.treble.server.TrebleService/StreamScores",
            body=req_frame,
            headers={"Content-Type": "application/grpc-web+proto"},
        )
        resp = conn.getresponse()
        self.assertEqual(resp.status, 200)

        body = resp.read()
        frames = []
        idx = 0
        while idx < len(body):
            flags, length = struct.unpack(">BI", body[idx:idx + 5])
            payload = body[idx + 5:idx + 5 + length]
            frames.append((flags, payload))
            idx += 5 + length

        self.assertEqual(len(frames), 3)  # 2 data frames + 1 trailer frame
        s1 = service_pb2.SingleDartScore()
        s1.ParseFromString(frames[0][1])
        self.assertEqual(s1.section, 10)

        s2 = service_pb2.SingleDartScore()
        s2.ParseFromString(frames[1][1])
        self.assertEqual(s2.section, 20)

        self.assertEqual(frames[2][0], 128)
        self.assertIn("grpc-status:0", frames[2][1].decode("utf-8"))

    def test_large_message_grpc_web(self):
        conn = http.client.HTTPConnection("127.0.0.1", 8099)
        req_frame = b"\x00\x00\x00\x00\x00"
        conn.request(
            "POST",
            "/app.henrix.treble.server.TrebleService/GetDatasetSample",
            body=req_frame,
            headers={"Content-Type": "application/grpc-web+proto"},
        )
        resp = conn.getresponse()
        self.assertEqual(resp.status, 200)

        body = resp.read()
        frames = []
        idx = 0
        while idx < len(body):
            flags, length = struct.unpack(">BI", body[idx:idx + 5])
            payload = body[idx + 5:idx + 5 + length]
            frames.append((flags, payload))
            idx += 5 + length

        self.assertEqual(len(frames), 2)
        self.assertEqual(frames[0][0], 0)
        sample = service_pb2.GetDatasetSampleResponse()
        sample.ParseFromString(frames[0][1])
        self.assertGreater(len(sample.camera_frames[0].before_image.data), 4 * 1024 * 1024)
        self.assertEqual(frames[1][0], 128)
        self.assertIn("grpc-status:0", frames[1][1].decode("utf-8"))

    def test_idle_stream_cancelled_on_client_disconnect(self):
        import time

        cancelled = threading.Event()
        orig_stream = MockTrebleService.StreamSystemStatus if hasattr(MockTrebleService, "StreamSystemStatus") else None

        def idle_stream(self_svc, request, context):
            try:
                while context.is_active():
                    time.sleep(0.05)
            finally:
                cancelled.set()
            return
            yield  # pragma: no cover

        MockTrebleService.StreamSystemStatus = idle_stream
        try:
            conn = http.client.HTTPConnection("127.0.0.1", 8099)
            req_frame = b"\x00\x00\x00\x00\x00"
            conn.request(
                "POST",
                "/app.henrix.treble.server.TrebleService/StreamSystemStatus",
                body=req_frame,
                headers={"Content-Type": "application/grpc-web+proto"},
            )
            resp = conn.getresponse()
            self.assertEqual(resp.status, 200)
            conn.close()
            self.assertTrue(cancelled.wait(timeout=3.0), "Idle gRPC stream was not cancelled on client disconnect")
        finally:
            if orig_stream is not None:
                MockTrebleService.StreamSystemStatus = orig_stream
            else:
                delattr(MockTrebleService, "StreamSystemStatus")


if __name__ == "__main__":
    unittest.main()
