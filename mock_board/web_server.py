"""Lightweight HTTP + SSE web server for the Mock Board UI."""

from http import HTTPStatus
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import logging
import os
import queue
import threading
from typing import Any, Dict, Tuple

from mock_board.state import MockBoardState

logger = logging.getLogger("mock_board.web")

_STATIC_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "static")
_INDEX_PATH = os.path.join(_STATIC_DIR, "index.html")


def _make_handler(state: MockBoardState):
    class MockBoardHttpHandler(BaseHTTPRequestHandler):
        protocol_version = "HTTP/1.1"

        def log_message(self, format: str, *args: Any) -> None:
            logger.debug("HTTP %s", format % args)

        def _send_json(self, code: int, payload: Dict[str, Any]) -> None:
            body = json.dumps(payload).encode("utf-8")
            self.send_response(code)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.send_header("Cache-Control", "no-store")
            self.end_headers()
            self.wfile.write(body)

        def _read_json(self) -> Dict[str, Any]:
            length = int(self.headers.get("Content-Length", "0"))
            if length <= 0:
                return {}
            raw = self.rfile.read(length)
            return json.loads(raw.decode("utf-8"))

        def do_GET(self) -> None:
            path = self.path.split("?", 1)[0]
            if path in ("/", "/index.html"):
                try:
                    with open(_INDEX_PATH, "rb") as f:
                        data = f.read()
                except OSError:
                    self.send_error(HTTPStatus.NOT_FOUND, "index.html not found")
                    return
                self.send_response(HTTPStatus.OK)
                self.send_header("Content-Type", "text/html; charset=utf-8")
                self.send_header("Content-Length", str(len(data)))
                self.end_headers()
                self.wfile.write(data)
                return

            if path == "/api/state":
                self._send_json(HTTPStatus.OK, state.snapshot())
                return

            if path == "/api/events":
                self._handle_sse()
                return

            self.send_error(HTTPStatus.NOT_FOUND, "Not found")

        def do_POST(self) -> None:
            path = self.path.split("?", 1)[0]
            try:
                body = self._read_json()
            except (ValueError, UnicodeDecodeError):
                self._send_json(HTTPStatus.BAD_REQUEST, {"error": "Invalid JSON"})
                return

            if path == "/api/throw":
                if "x" not in body or "y" not in body:
                    self._send_json(HTTPStatus.BAD_REQUEST, {"error": "x and y are required"})
                    return
                try:
                    x = float(body["x"])
                    y = float(body["y"])
                except (TypeError, ValueError):
                    self._send_json(HTTPStatus.BAD_REQUEST, {"error": "x and y must be numbers"})
                    return
                throw_rec = state.emit_throw(x, y)
                self._send_json(HTTPStatus.OK, {"ok": True, "throw": throw_rec})
                return

            if path == "/api/dart-retrieval":
                state.trigger_dart_retrieval()
                self._send_json(HTTPStatus.OK, {"ok": True})
                return

            if path == "/api/status":
                status_name = str(body.get("state", ""))
                msg = str(body.get("message", ""))
                if not state.set_status(status_name, msg):
                    self._send_json(HTTPStatus.BAD_REQUEST, {"error": f"Unknown state: {status_name}"})
                    return
                self._send_json(HTTPStatus.OK, {"ok": True})
                return

            if path == "/api/settings":
                if "instant_throw" in body:
                    state.set_instant_throw(bool(body["instant_throw"]))
                self._send_json(HTTPStatus.OK, {"ok": True, "instant_throw": state.snapshot()["instant_throw"]})
                return

            self.send_error(HTTPStatus.NOT_FOUND, "Not found")

        def _handle_sse(self) -> None:
            self.send_response(HTTPStatus.OK)
            self.send_header("Content-Type", "text/event-stream; charset=utf-8")
            self.send_header("Cache-Control", "no-cache")
            self.send_header("Connection", "keep-alive")
            self.end_headers()

            q = state.subscribe_sse()
            try:
                # Send initial snapshot so client is immediately in sync
                init_payload = json.dumps({"type": "snapshot", **state.snapshot()})
                self.wfile.write(f"data: {init_payload}\n\n".encode("utf-8"))
                self.wfile.flush()

                while True:
                    try:
                        event = q.get(timeout=15.0)
                        line = f"data: {json.dumps(event)}\n\n".encode("utf-8")
                        self.wfile.write(line)
                        self.wfile.flush()
                    except queue.Empty:
                        # Keep-alive comment
                        self.wfile.write(b": keepalive\n\n")
                        self.wfile.flush()
            except (BrokenPipeError, ConnectionResetError, OSError):
                pass
            finally:
                state.unsubscribe_sse(q)

    return MockBoardHttpHandler


def start_web_server(
    state: MockBoardState,
    host: str = "0.0.0.0",
    port: int = 8080,
) -> Tuple[ThreadingHTTPServer, int]:
    """Start the Mock Board HTTP server in a daemon thread. Returns (server, port)."""
    server = ThreadingHTTPServer((host, port), _make_handler(state))
    server.daemon_threads = True
    bound_port = server.server_address[1]
    t = threading.Thread(target=server.serve_forever, daemon=True)
    t.start()
    logger.info(f"Mock Board web UI listening on http://{host}:{bound_port}")
    return server, bound_port
