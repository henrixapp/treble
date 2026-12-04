"""Tests for the Mock Board scoring, state, gRPC, HTTP/SSE, and mDNS modules."""

import json
import threading
import time
import urllib.request

import grpc
import pytest

from service import service_pb2
from mock_board import mdns as mdns_mod
from mock_board.grpc_server import start_grpc_server
from mock_board.scoring import coords_to_score, format_score_label
from mock_board.state import MockBoardState
from mock_board.web_server import start_web_server


def test_coords_to_score_geometry():
    assert coords_to_score(0.0, 0.0) == (2, 25)
    assert format_score_label(2, 25) == "50"

    assert coords_to_score(0.06, 0.0) == (1, 25)
    assert format_score_label(1, 25) == "25"

    # Top of board (+Y) is 20
    assert coords_to_score(0.0, 0.5) == (1, 20)
    assert coords_to_score(0.0, 0.61) == (3, 20)
    assert format_score_label(3, 20) == "T20"

    assert coords_to_score(0.0, 0.98) == (2, 20)
    assert format_score_label(2, 20) == "D20"

    assert coords_to_score(1.05, 0.0) == (0, 0)
    assert format_score_label(0, 0) == "MISS"


def test_state_throw_sequence_and_dart_retrieval():
    state = MockBoardState(
        instant_throw=False,
        throw_step_delay_s=0.02,
        overmotion_duration_s=0.05,
    )
    score_q = state.subscribe_scores()
    status_q, initial = state.subscribe_status()
    assert initial.state == service_pb2.SystemStatus.State.IDLE

    throw_rec = state.emit_throw(0.0, 0.61)
    assert throw_rec["label"] == "T20"

    score = score_q.get(timeout=1.0)
    assert score.multiplicity == service_pb2.Multiplicity.TREBLE
    assert score.section == service_pb2.Field.TWENTY
    assert len(state.snapshot()["plotted_throws"]) == 1

    # Collect status transitions from throw sequence
    seen_states = []
    deadline = time.time() + 1.0
    while time.time() < deadline and len(seen_states) < 3:
        try:
            seen_states.append(status_q.get(timeout=0.1).state)
        except Exception:
            pass
    assert seen_states == [
        service_pb2.SystemStatus.State.MOTION_DETECTED,
        service_pb2.SystemStatus.State.PROCESSING_DART,
        service_pb2.SystemStatus.State.IDLE,
    ]

    # Trigger Dart Retrieval -> OVERMOTION_DETECTED -> IDLE and clears markers
    state.trigger_dart_retrieval()
    assert len(state.snapshot()["plotted_throws"]) == 0
    s1 = status_q.get(timeout=1.0)
    assert s1.state == service_pb2.SystemStatus.State.OVERMOTION_DETECTED
    s2 = status_q.get(timeout=1.0)
    assert s2.state == service_pb2.SystemStatus.State.IDLE


def test_grpc_server_end_to_end():
    state = MockBoardState(instant_throw=True)
    server, port = start_grpc_server(state, host="127.0.0.1", port=0)
    channel = grpc.insecure_channel(f"127.0.0.1:{port}")

    try:
        # 1. GetBoardConfig ping
        get_cfg = channel.unary_unary(
            "/app.henrix.treble.server.TrebleService/GetBoardConfig",
            request_serializer=service_pb2.GetBoardConfigMessage.SerializeToString,
            response_deserializer=service_pb2.BoardConfig.FromString,
        )
        cfg = get_cfg(service_pb2.GetBoardConfigMessage(), timeout=2.0)
        assert [c.cam_id for c in cfg.camera_configs] == ["0", "1", "2", "3"]

        # 2. ListCameras returns 4 connected & configured cameras
        list_cams = channel.unary_unary(
            "/app.henrix.treble.server.TrebleService/ListCameras",
            request_serializer=service_pb2.ListCamerasRequest.SerializeToString,
            response_deserializer=service_pb2.ListCamerasResponse.FromString,
        )
        cams_resp = list_cams(service_pb2.ListCamerasRequest(), timeout=2.0)
        assert [(c.cam_id, c.dev_path, c.connected, c.configured) for c in cams_resp.cameras] == [
            ("0", "/dev/mock-video0", True, True),
            ("1", "/dev/mock-video1", True, True),
            ("2", "/dev/mock-video2", True, True),
            ("3", "/dev/mock-video3", True, True),
        ]

        # 3. GetCameraPicture returns valid JPEGs for cameras 0..3 and NOT_FOUND otherwise
        get_pic = channel.unary_unary(
            "/app.henrix.treble.server.TrebleService/GetCameraPicture",
            request_serializer=service_pb2.CameraImageRequest.SerializeToString,
            response_deserializer=service_pb2.CameraImage.FromString,
        )
        pics = {}
        for cid in ("0", "1", "2", "3"):
            pic_resp = get_pic(service_pb2.CameraImageRequest(cam_id=cid), timeout=2.0)
            assert pic_resp.cam_id == cid
            assert pic_resp.image.encoding == "jpg"
            assert pic_resp.image.data.startswith(b"\xff\xd8")
            assert pic_resp.image.data.endswith(b"\xff\xd9")
            pics[cid] = pic_resp.image.data
        assert len(set(pics.values())) == 4

        with pytest.raises(grpc.RpcError) as exc_info:
            get_pic(service_pb2.CameraImageRequest(cam_id="99"), timeout=2.0)
        assert exc_info.value.code() == grpc.StatusCode.NOT_FOUND

        # 4. StreamScores + StreamSystemStatus
        stream_scores = channel.unary_stream(
            "/app.henrix.treble.server.TrebleService/StreamScores",
            request_serializer=service_pb2.ConnectRequest.SerializeToString,
            response_deserializer=service_pb2.SingleDartScore.FromString,
        )
        stream_status = channel.unary_stream(
            "/app.henrix.treble.server.TrebleService/StreamSystemStatus",
            request_serializer=service_pb2.ConnectRequest.SerializeToString,
            response_deserializer=service_pb2.SystemStatus.FromString,
        )

        score_call = stream_scores(service_pb2.ConnectRequest(), timeout=5.0)
        status_call = stream_status(service_pb2.ConnectRequest(), timeout=5.0)

        first_status = next(status_call)
        assert first_status.state == service_pb2.SystemStatus.State.IDLE
        assert [cs.cam_id for cs in first_status.camera_statuses] == ["0", "1", "2", "3"]
        assert all(cs.connected and cs.fps == 30.0 for cs in first_status.camera_statuses)

        state.emit_throw(0.0, 0.0)
        received_score = next(score_call)
        assert received_score.multiplicity == service_pb2.Multiplicity.DOUBLE
        assert received_score.section == service_pb2.Field.SINGLEBULL
        assert received_score.hit_zoom_jpeg.startswith(b"\xff\xd8")
        assert received_score.hit_zoom_jpeg.endswith(b"\xff\xd9")

        # Camera picture updates to reflect plotted dart
        pic_after = get_pic(service_pb2.CameraImageRequest(cam_id="0"), timeout=2.0)
        assert pic_after.image.data != pics["0"]

        # 5. SubmitTurnFeedback
        submit_fb = channel.unary_unary(
            "/app.henrix.treble.server.TrebleService/SubmitTurnFeedback",
            request_serializer=service_pb2.SubmitTurnFeedbackRequest.SerializeToString,
            response_deserializer=service_pb2.ConfigStatus.FromString,
        )
        fb_resp = submit_fb(
            service_pb2.SubmitTurnFeedbackRequest(
                outcomes=[
                    service_pb2.ThrowOutcome(
                        event_id=received_score.event_id,
                        outcome=service_pb2.ThrowOutcomeType.CONFIRMED,
                    )
                ]
            ),
            timeout=2.0,
        )
        assert fb_resp.status == service_pb2.StatusType.SUCCESS
        assert any("SubmitTurnFeedback" in entry["message"] for entry in state.snapshot()["logs"])

        score_call.cancel()
        status_call.cancel()
    finally:
        channel.close()
        server.stop(grace=0)


def test_web_server_endpoints():
    state = MockBoardState(instant_throw=True, overmotion_duration_s=0.05)
    web, port = start_web_server(state, host="127.0.0.1", port=0)
    base = f"http://127.0.0.1:{port}"

    try:
        with urllib.request.urlopen(f"{base}/") as resp:
            assert resp.status == 200
            html = resp.read().decode("utf-8")
            assert "Treble Mock Board" in html

        req = urllib.request.Request(
            f"{base}/api/throw",
            data=json.dumps({"x": 0.0, "y": 0.61}).encode("utf-8"),
            headers={"Content-Type": "application/json"},
            method="POST",
        )
        with urllib.request.urlopen(req) as resp:
            data = json.loads(resp.read().decode("utf-8"))
            assert data["ok"] is True
            assert data["throw"]["label"] == "T20"

        req_ret = urllib.request.Request(
            f"{base}/api/dart-retrieval",
            data=b"{}",
            headers={"Content-Type": "application/json"},
            method="POST",
        )
        with urllib.request.urlopen(req_ret) as resp:
            assert json.loads(resp.read().decode("utf-8"))["ok"] is True

        with urllib.request.urlopen(f"{base}/api/state") as resp:
            snap = json.loads(resp.read().decode("utf-8"))
            assert snap["plotted_throws"] == []
            assert snap["state"] == "OVERMOTION_DETECTED"
    finally:
        web.shutdown()
        web.server_close()


def test_mdns_broadcaster_lifecycle(monkeypatch):
    events = []

    class FakeServiceInfo:
        def __init__(self, type_, name, addresses, port, properties, server):
            self.type_ = type_
            self.name = name
            self.port = port
            self.properties = properties
            events.append(("info", name, port, properties))

    class FakeZeroconf:
        def register_service(self, info):
            events.append(("register", info.name, info.port))

        def unregister_service(self, info):
            events.append(("unregister", info.name))

        def close(self):
            events.append(("close",))

    monkeypatch.setattr(mdns_mod, "ServiceInfo", FakeServiceInfo)
    monkeypatch.setattr(mdns_mod, "Zeroconf", FakeZeroconf)

    bc = mdns_mod.MdnsBroadcaster(service_name="TrebleMockBoard", port=50051)
    assert bc.start() is True
    bc.stop()

    assert events == [
        (
            "info",
            "TrebleMockBoard._grpc._tcp.local.",
            50051,
            {
                "version": "0.1.0",
                "app": "treble",
                "name": "TrebleMockBoard",
                "mock": "true",
            },
        ),
        ("register", "TrebleMockBoard._grpc._tcp.local.", 50051),
        ("unregister", "TrebleMockBoard._grpc._tcp.local."),
        ("close",),
    ]
