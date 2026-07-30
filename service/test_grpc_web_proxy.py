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
from service.grpc_web_proxy import ThreadedHTTPServer, GrpcWebHandler


class MockTrebleService(service_pb2_grpc.TrebleService):
    def GetBoardConfig(self, request, context):
        config = service_pb2.BoardConfig()
        cam = config.camera_configs.add()
        cam.cam_id = "1"
        return config

    def StreamScores(self, request, context):
        for i in [10, 20]:
            yield service_pb2.SingleDartScore(section=i)


class TestGrpcWebProxy(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.grpc_server = grpc.server(futures.ThreadPoolExecutor(max_workers=2))
        service_pb2_grpc.add_TrebleServiceServicer_to_server(MockTrebleService(), cls.grpc_server)
        cls.grpc_port = cls.grpc_server.add_insecure_port("127.0.0.1:50099")
        cls.grpc_server.start()

        cls.http_server = ThreadedHTTPServer(("127.0.0.1", 8099), GrpcWebHandler)
        cls.http_server.grpc_channel = grpc.insecure_channel("127.0.0.1:50099")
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


if __name__ == "__main__":
    unittest.main()
