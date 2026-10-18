import http.server
import logging
import socketserver
import threading
import time
import urllib.parse
import cv2

logger = logging.getLogger("mjpeg_server")


class ThreadedHTTPServer(socketserver.ThreadingMixIn, http.server.HTTPServer):
    daemon_threads = True
    allow_reuse_address = True


def make_mjpeg_handler(board_manager):
    class MJPEGHandler(http.server.BaseHTTPRequestHandler):
        protocol_version = "HTTP/1.1"

        def log_message(self, format, *args):
            logger.debug("%s - - [%s] %s", self.address_string(), self.log_date_time_string(), format % args)

        def do_OPTIONS(self):
            self.send_response(200)
            self.send_header("Access-Control-Allow-Origin", "*")
            self.send_header("Access-Control-Allow-Methods", "GET, OPTIONS")
            self.send_header("Access-Control-Allow-Headers", "*")
            self.send_header("Content-Length", "0")
            self.end_headers()

        def do_GET(self):
            parsed = urllib.parse.urlparse(self.path)
            query = urllib.parse.parse_qs(parsed.query)
            path = parsed.path

            cam_id = query.get("cam_id", [None])[0]

            if path in ("/stream", "/video_feed"):
                self._handle_stream(cam_id)
            elif path in ("/snapshot", "/frame"):
                self._handle_snapshot(cam_id)
            elif path in ("/hit_zoom", "/latest_hit"):
                self._handle_hit_zoom()
            else:
                self.send_response(404)
                self.send_header("Access-Control-Allow-Origin", "*")
                self.send_header("Content-Type", "text/plain")
                self.end_headers()
                self.wfile.write(b"Not Found. Endpoints: /stream, /snapshot, /hit_zoom")

        def _get_target_cam(self, cam_id):
            cams = board_manager.cameras
            if not cams:
                return None
            if cam_id and str(cam_id) in cams:
                return cams[str(cam_id)]
            # default to first camera
            return next(iter(cams.values()))

        def _handle_stream(self, cam_id):
            self.send_response(200)
            self.send_header("Access-Control-Allow-Origin", "*")
            self.send_header("Age", "0")
            self.send_header("Cache-Control", "no-cache, private")
            self.send_header("Pragma", "no-cache")
            self.send_header("Content-Type", "multipart/x-mixed-replace; boundary=frame")
            self.end_headers()

            boundary = b"--frame\r\nContent-Type: image/jpeg\r\n\r\n"

            try:
                while True:
                    cam = self._get_target_cam(cam_id)
                    frame = cam.data.get("frame") if cam else None
                    if frame is not None:
                        ok, enc = cv2.imencode(".jpg", frame, [int(cv2.IMWRITE_JPEG_QUALITY), 65])
                        if ok:
                            jpeg_bytes = enc.tobytes()
                            self.wfile.write(boundary)
                            self.wfile.write(jpeg_bytes)
                            self.wfile.write(b"\r\n")
                    time.sleep(0.04)  # ~25 FPS
            except (BrokenPipeError, ConnectionResetError):
                pass
            except Exception as e:
                logger.debug(f"MJPEG stream client disconnected: {e}")

        def _handle_snapshot(self, cam_id):
            cam = self._get_target_cam(cam_id)
            frame = cam.data.get("frame") if cam else None
            if frame is None:
                self.send_response(503)
                self.send_header("Access-Control-Allow-Origin", "*")
                self.send_header("Content-Type", "text/plain")
                self.end_headers()
                self.wfile.write(b"No frame available yet")
                return

            ok, enc = cv2.imencode(".jpg", frame, [int(cv2.IMWRITE_JPEG_QUALITY), 80])
            if not ok:
                self.send_response(500)
                self.end_headers()
                return

            jpeg_bytes = enc.tobytes()
            self.send_response(200)
            self.send_header("Access-Control-Allow-Origin", "*")
            self.send_header("Content-Type", "image/jpeg")
            self.send_header("Content-Length", str(len(jpeg_bytes)))
            self.end_headers()
            self.wfile.write(jpeg_bytes)

        def _handle_hit_zoom(self):
            hit_bytes = getattr(board_manager, "latest_hit_zoom", b"")
            if not hit_bytes:
                self.send_response(404)
                self.send_header("Access-Control-Allow-Origin", "*")
                self.send_header("Content-Type", "text/plain")
                self.end_headers()
                self.wfile.write(b"No hit zoom available yet")
                return

            self.send_response(200)
            self.send_header("Access-Control-Allow-Origin", "*")
            self.send_header("Content-Type", "image/jpeg")
            self.send_header("Content-Length", str(len(hit_bytes)))
            self.end_headers()
            self.wfile.write(hit_bytes)

    return MJPEGHandler


def start_mjpeg_server(board_manager, host="0.0.0.0", port=8082):
    """Starts the MJPEG streaming server on a background daemon thread."""
    handler = make_mjpeg_handler(board_manager)
    server = ThreadedHTTPServer((host, port), handler)
    thread = threading.Thread(
        target=server.serve_forever,
        name=f"MJPEGServer-{port}",
        daemon=True,
    )
    thread.start()
    logger.info(f"MJPEG streaming server started at http://{host}:{port}/stream")
    return server
