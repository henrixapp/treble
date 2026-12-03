"""Thread-safe state manager for the Mock Board."""

from collections import deque
import os
import queue
import sys
import threading
import time
import uuid
from typing import Any, Callable, Dict, List, Optional

# Ensure repo root is on sys.path so `service.service_pb2` can be imported
_REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if _REPO_ROOT not in sys.path:
    sys.path.insert(0, _REPO_ROOT)

from service import service_pb2
from mock_board.imaging import render_camera_image, render_hit_zoom_jpeg
from mock_board.scoring import coords_to_score, format_score_label

CAMERA_IDS = ("0", "1", "2", "3")

STATE_NAMES = {
    service_pb2.SystemStatus.State.UNINITIALIZED: "UNINITIALIZED",
    service_pb2.SystemStatus.State.IDLE: "IDLE",
    service_pb2.SystemStatus.State.MOTION_DETECTED: "MOTION_DETECTED",
    service_pb2.SystemStatus.State.PROCESSING_DART: "PROCESSING_DART",
    service_pb2.SystemStatus.State.CALIBRATING: "CALIBRATING",
    service_pb2.SystemStatus.State.ERROR: "ERROR",
    service_pb2.SystemStatus.State.OVERMOTION_DETECTED: "OVERMOTION_DETECTED",
}

NAME_TO_STATE = {name: val for val, name in STATE_NAMES.items()}

OUTCOME_NAMES = {
    service_pb2.ThrowOutcomeType.CONFIRMED: "CONFIRMED",
    service_pb2.ThrowOutcomeType.CORRECTED: "CORRECTED",
    service_pb2.ThrowOutcomeType.FALSE_POSITIVE: "FALSE_POSITIVE",
}


def _now_ms() -> int:
    return int(time.time() * 1000)


class MockBoardState:
    """Coordinates simulated throws, system status transitions, subscribers, and logs."""

    def __init__(
        self,
        instant_throw: bool = False,
        throw_step_delay_s: float = 0.15,
        overmotion_duration_s: float = 1.5,
        on_log: Optional[Callable[[Dict[str, Any]], None]] = None,
    ):
        self._lock = threading.RLock()
        self._state = service_pb2.SystemStatus.State.IDLE
        self._status_message = "Mock board ready"
        self._system_fps = 30.0
        self._instant_throw = instant_throw
        self._throw_step_delay_s = throw_step_delay_s
        self._overmotion_duration_s = overmotion_duration_s
        self._board_config = service_pb2.BoardConfig(
            camera_configs=[service_pb2.CameraConfig(cam_id=cid) for cid in CAMERA_IDS]
        )

        self._score_queues: set[queue.Queue] = set()
        self._status_queues: set[queue.Queue] = set()
        self._sse_queues: set[queue.Queue] = set()

        self._score_client_count = 0
        self._status_client_count = 0
        self._plotted_throws: List[Dict[str, Any]] = []
        self._logs: deque[Dict[str, Any]] = deque(maxlen=250)
        self._sequence_gen = 0
        self._on_log = on_log

        self._add_log("info", "Mock Board initialized (IDLE)")

    def _add_log(self, kind: str, message: str, detail: Optional[Dict[str, Any]] = None) -> Dict[str, Any]:
        entry = {
            "id": str(uuid.uuid4())[:8],
            "timestamp_ms": _now_ms(),
            "kind": kind,
            "message": message,
        }
        if detail:
            entry["detail"] = detail
        with self._lock:
            self._logs.append(entry)
            sse_targets = list(self._sse_queues)
        self._broadcast_sse({"type": "log", "entry": entry}, sse_targets)
        if self._on_log:
            self._on_log(entry)
        return entry

    def _broadcast_sse(self, payload: Dict[str, Any], targets: Optional[List[queue.Queue]] = None) -> None:
        if targets is None:
            with self._lock:
                targets = list(self._sse_queues)
        for q in targets:
            try:
                q.put_nowait(payload)
            except queue.Full:
                pass

    def _build_status_proto(self) -> service_pb2.SystemStatus:
        return service_pb2.SystemStatus(
            state=self._state,
            system_fps=self._system_fps,
            camera_statuses=[
                service_pb2.CameraStatus(
                    cam_id=cid,
                    connected=True,
                    fps=self._system_fps,
                    dropped_frames=0,
                )
                for cid in CAMERA_IDS
            ],
            message=self._status_message,
            timestamp_ms=_now_ms(),
        )

    def _publish_status(self, state: int, message: str = "") -> None:
        with self._lock:
            self._state = state
            self._status_message = message or STATE_NAMES.get(state, "UNKNOWN")
            proto = self._build_status_proto()
            status_targets = list(self._status_queues)
            sse_targets = list(self._sse_queues)
            state_name = STATE_NAMES.get(state, "UNKNOWN")

        for q in status_targets:
            try:
                q.put_nowait(proto)
            except queue.Full:
                pass

        self._broadcast_sse(
            {
                "type": "status",
                "state": state_name,
                "message": proto.message,
                "timestamp_ms": proto.timestamp_ms,
            },
            sse_targets,
        )
        self._add_log("status", f"SystemStatus -> {state_name}" + (f" ({message})" if message else ""))

    def set_status(self, state_name: str, message: str = "") -> bool:
        """Manually force a SystemStatus state by enum name."""
        state_val = NAME_TO_STATE.get(state_name.upper())
        if state_val is None:
            return False
        with self._lock:
            self._sequence_gen += 1
        self._publish_status(state_val, message)
        return True

    def set_instant_throw(self, enabled: bool) -> None:
        with self._lock:
            self._instant_throw = bool(enabled)
            sse_targets = list(self._sse_queues)
        self._broadcast_sse({"type": "settings", "instant_throw": self._instant_throw}, sse_targets)
        self._add_log("info", f"Instant Throw {'enabled' if enabled else 'disabled'}")

    def emit_throw(self, x: float, y: float) -> Dict[str, Any]:
        """Simulate a dart throw at normalized coordinates (x, y)."""
        mult, section = coords_to_score(x, y)
        label = format_score_label(mult, section)
        event_id = f"mock-{uuid.uuid4().hex[:10]}"

        throw_record = {
            "event_id": event_id,
            "x": float(x),
            "y": float(y),
            "multiplicity": mult,
            "section": section,
            "label": label,
            "timestamp_ms": _now_ms(),
        }

        with self._lock:
            instant = self._instant_throw
            self._sequence_gen += 1
            gen = self._sequence_gen
            self._plotted_throws.append(throw_record)
            throws_snapshot = [dict(t) for t in self._plotted_throws]
            sse_targets = list(self._sse_queues)

        hit_zoom_bytes = render_hit_zoom_jpeg(float(x), float(y), label, throws_snapshot)
        score_proto = service_pb2.SingleDartScore(
            multiplicity=mult,
            section=section,
            coords=service_pb2.Coordinate(x=float(x), y=float(y)),
            hit_zoom_jpeg=hit_zoom_bytes,
            event_id=event_id,
        )

        self._broadcast_sse({"type": "throw_plotted", "throw": throw_record}, sse_targets)

        if instant or self._throw_step_delay_s <= 0:
            self._dispatch_score(score_proto, label, throw_record)
        else:
            t = threading.Thread(
                target=self._run_throw_sequence,
                args=(gen, score_proto, label, throw_record),
                daemon=True,
            )
            t.start()

        return throw_record

    def _run_throw_sequence(
        self,
        gen: int,
        score_proto: service_pb2.SingleDartScore,
        label: str,
        throw_record: Dict[str, Any],
    ) -> None:
        self._publish_status(service_pb2.SystemStatus.State.MOTION_DETECTED, f"Motion ({label})")
        time.sleep(self._throw_step_delay_s)
        with self._lock:
            if self._sequence_gen != gen:
                return
        self._publish_status(service_pb2.SystemStatus.State.PROCESSING_DART, f"Processing ({label})")
        time.sleep(self._throw_step_delay_s)
        with self._lock:
            if self._sequence_gen != gen:
                return
        self._dispatch_score(score_proto, label, throw_record)
        self._publish_status(service_pb2.SystemStatus.State.IDLE, "Mock board ready")

    def _dispatch_score(
        self,
        score_proto: service_pb2.SingleDartScore,
        label: str,
        throw_record: Dict[str, Any],
    ) -> None:
        with self._lock:
            targets = list(self._score_queues)
        for q in targets:
            try:
                q.put_nowait(score_proto)
            except queue.Full:
                pass
        self._add_log(
            "score",
            f"Emitted SingleDartScore: {label} ({throw_record['x']:.3f}, {throw_record['y']:.3f})",
            detail=throw_record,
        )

    def trigger_dart_retrieval(self) -> None:
        """Emit OVERMOTION_DETECTED (Dart Retrieval), clear markers, and return to IDLE."""
        with self._lock:
            self._sequence_gen += 1
            gen = self._sequence_gen
            self._plotted_throws.clear()
            sse_targets = list(self._sse_queues)

        self._broadcast_sse({"type": "throws_cleared"}, sse_targets)
        self._publish_status(
            service_pb2.SystemStatus.State.OVERMOTION_DETECTED,
            "Dart Retrieval",
        )

        def _restore_idle() -> None:
            time.sleep(self._overmotion_duration_s)
            with self._lock:
                if self._sequence_gen != gen:
                    return
            self._publish_status(service_pb2.SystemStatus.State.IDLE, "Mock board ready")

        threading.Thread(target=_restore_idle, daemon=True).start()

    def record_feedback(self, request: service_pb2.SubmitTurnFeedbackRequest) -> service_pb2.ConfigStatus:
        """Log incoming Turn Feedback from a connected client."""
        summaries = []
        for outcome in request.outcomes:
            kind = OUTCOME_NAMES.get(outcome.outcome, str(outcome.outcome))
            if outcome.outcome == service_pb2.ThrowOutcomeType.CORRECTED:
                corr = format_score_label(outcome.corrected_multiplicity, outcome.corrected_section)
                summaries.append(f"{outcome.event_id}: {kind} -> {corr}")
            else:
                summaries.append(f"{outcome.event_id}: {kind}")
        summary_text = "; ".join(summaries) if summaries else "empty feedback"
        self._add_log("feedback", f"Received SubmitTurnFeedback: {summary_text}")
        return service_pb2.ConfigStatus(
            status=service_pb2.StatusType.SUCCESS,
            status_text=f"Mock board recorded {len(request.outcomes)} outcome(s)",
        )

    def list_cameras(self) -> service_pb2.ListCamerasResponse:
        return service_pb2.ListCamerasResponse(
            cameras=[
                service_pb2.CameraInfo(
                    cam_id=cid,
                    dev_path=f"/dev/mock-video{cid}",
                    connected=True,
                    configured=True,
                )
                for cid in CAMERA_IDS
            ]
        )

    def get_camera_picture(self, cam_id: str) -> Optional[bytes]:
        if cam_id not in CAMERA_IDS:
            return None
        with self._lock:
            throws_snapshot = [dict(t) for t in self._plotted_throws]
        return render_camera_image(cam_id, throws_snapshot)

    def get_board_config(self) -> service_pb2.BoardConfig:
        with self._lock:
            cfg = service_pb2.BoardConfig()
            cfg.CopyFrom(self._board_config)
            return cfg

    def set_board_config(self, config: service_pb2.BoardConfig) -> service_pb2.ConfigStatus:
        with self._lock:
            self._board_config.CopyFrom(config)
        self._add_log("info", f"SetBoardConfig updated ({len(config.camera_configs)} camera configs)")
        return service_pb2.ConfigStatus(
            status=service_pb2.StatusType.SUCCESS,
            status_text="Mock board config updated",
        )

    def subscribe_scores(self) -> queue.Queue:
        q: queue.Queue = queue.Queue(maxsize=128)
        with self._lock:
            self._score_queues.add(q)
            self._score_client_count += 1
            sse_targets = list(self._sse_queues)
            counts = self._client_counts_unlocked()
        self._broadcast_sse({"type": "clients", **counts}, sse_targets)
        self._add_log("client", f"StreamScores client connected (total={counts['score_clients']})")
        return q

    def unsubscribe_scores(self, q: queue.Queue) -> None:
        with self._lock:
            self._score_queues.discard(q)
            self._score_client_count = max(0, self._score_client_count - 1)
            sse_targets = list(self._sse_queues)
            counts = self._client_counts_unlocked()
        self._broadcast_sse({"type": "clients", **counts}, sse_targets)
        self._add_log("client", f"StreamScores client disconnected (total={counts['score_clients']})")

    def subscribe_status(self) -> tuple[queue.Queue, service_pb2.SystemStatus]:
        q: queue.Queue = queue.Queue(maxsize=128)
        with self._lock:
            self._status_queues.add(q)
            self._status_client_count += 1
            initial = self._build_status_proto()
            sse_targets = list(self._sse_queues)
            counts = self._client_counts_unlocked()
        self._broadcast_sse({"type": "clients", **counts}, sse_targets)
        self._add_log("client", f"StreamSystemStatus client connected (total={counts['status_clients']})")
        return q, initial

    def unsubscribe_status(self, q: queue.Queue) -> None:
        with self._lock:
            self._status_queues.discard(q)
            self._status_client_count = max(0, self._status_client_count - 1)
            sse_targets = list(self._sse_queues)
            counts = self._client_counts_unlocked()
        self._broadcast_sse({"type": "clients", **counts}, sse_targets)
        self._add_log("client", f"StreamSystemStatus client disconnected (total={counts['status_clients']})")

    def subscribe_sse(self) -> queue.Queue:
        q: queue.Queue = queue.Queue(maxsize=256)
        with self._lock:
            self._sse_queues.add(q)
        return q

    def unsubscribe_sse(self, q: queue.Queue) -> None:
        with self._lock:
            self._sse_queues.discard(q)

    def _client_counts_unlocked(self) -> Dict[str, int]:
        return {
            "score_clients": self._score_client_count,
            "status_clients": self._status_client_count,
        }

    def snapshot(self) -> Dict[str, Any]:
        with self._lock:
            return {
                "state": STATE_NAMES.get(self._state, "UNKNOWN"),
                "message": self._status_message,
                "instant_throw": self._instant_throw,
                "plotted_throws": list(self._plotted_throws),
                "logs": list(self._logs),
                **self._client_counts_unlocked(),
            }
