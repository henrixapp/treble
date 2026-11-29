import argparse
import base64
import http.server
import logging
import select
import socket
import socketserver
import struct
import sys
import threading
import grpc

logging.basicConfig(
    level=logging.INFO, format="%(asctime)s - %(levelname)s - %(message)s"
)
logger = logging.getLogger("grpc_web_proxy")

MAX_GRPC_MESSAGE_LENGTH = 64 * 1024 * 1024  # 64 MiB
GRPC_CHANNEL_OPTIONS = [
    ("grpc.max_send_message_length", MAX_GRPC_MESSAGE_LENGTH),
    ("grpc.max_receive_message_length", MAX_GRPC_MESSAGE_LENGTH),
]


def create_grpc_channel(target: str) -> grpc.Channel:
    """Create a gRPC channel configured for large payloads (e.g. dataset sample images)."""
    return grpc.insecure_channel(target, options=GRPC_CHANNEL_OPTIONS)


class ThreadedHTTPServer(socketserver.ThreadingMixIn, http.server.HTTPServer):
    daemon_threads = True
    allow_reuse_address = True


class GrpcWebHandler(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def log_message(self, format, *args):
        logger.debug("%s - - [%s] %s", self.address_string(), self.log_date_time_string(), format % args)

    def do_OPTIONS(self):
        self.send_response(200)
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "POST, OPTIONS, GET")
        self.send_header(
            "Access-Control-Allow-Headers",
            "keep-alive,user-agent,cache-control,content-type,content-transfer-encoding,custom-header-1,x-accept-content-transfer-encoding,x-accept-response-streaming,x-user-agent,x-grpc-web,grpc-timeout",
        )
        self.send_header("Access-Control-Max-Age", "1728000")
        self.send_header("Content-Length", "0")
        self.end_headers()

    def do_POST(self):
        content_type = self.headers.get("Content-Type", "")
        is_text = "grpc-web-text" in content_type

        content_length = int(self.headers.get("Content-Length", 0))
        body = self.rfile.read(content_length) if content_length > 0 else b""

        if is_text and body:
            try:
                body = base64.b64decode(body)
            except Exception as e:
                logger.warning(f"Failed to decode base64 body: {e}")

        request_bytes = b""
        if len(body) >= 5:
            flags, length = struct.unpack(">BI", body[:5])
            request_bytes = body[5 : 5 + length]
        elif body:
            request_bytes = body

        self.send_response(200)
        out_ct = "application/grpc-web-text+proto" if is_text else "application/grpc-web+proto"
        self.send_header("Content-Type", out_ct)
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Expose-Headers", "custom-header-1,grpc-status,grpc-message")
        self.send_header("Transfer-Encoding", "chunked")
        self.end_headers()

        def send_chunk(chunk_bytes):
            if is_text:
                chunk_bytes = base64.b64encode(chunk_bytes)
            chunk_header = f"{len(chunk_bytes):x}\r\n".encode("ascii")
            self.wfile.write(chunk_header + chunk_bytes + b"\r\n")
            self.wfile.flush()

        method_path = self.path
        code = 0
        details = ""

        stop_watch = threading.Event()
        watcher = None
        call = None

        def watch_client_disconnect(sock, rpc_call):
            while not stop_watch.is_set():
                try:
                    readable, _, _ = select.select([sock], [], [], 0.25)
                except (OSError, ValueError):
                    rpc_call.cancel()
                    return
                if readable:
                    try:
                        peek = sock.recv(1, socket.MSG_PEEK)
                    except OSError:
                        rpc_call.cancel()
                        return
                    if peek == b"":
                        logger.debug(f"Client closed socket for {method_path}, cancelling gRPC call")
                        rpc_call.cancel()
                        return

        try:
            method = self.server.grpc_channel.unary_stream(
                method_path,
                request_serializer=lambda x: x,
                response_deserializer=lambda x: x,
            )
            call = method(request_bytes)
            if self.connection is not None:
                watcher = threading.Thread(
                    target=watch_client_disconnect,
                    args=(self.connection, call),
                    daemon=True,
                )
                watcher.start()
            for resp_bytes in call:
                data_frame = b"\x00" + struct.pack(">I", len(resp_bytes)) + resp_bytes
                send_chunk(data_frame)

            if hasattr(call, "code") and call.code():
                c = call.code()
                code = c.value[0] if hasattr(c, "value") else 0
            if hasattr(call, "details"):
                details = call.details() or ""
        except grpc.RpcError as e:
            if hasattr(e, "code") and e.code():
                c = e.code()
                code = c.value[0] if hasattr(c, "value") else 2
            else:
                code = 2
            details = e.details() if hasattr(e, "details") else str(e)
            logger.debug(f"gRPC RPC error for {method_path}: code={code}, details={details}")
        except (BrokenPipeError, ConnectionResetError):
            logger.debug(f"Client disconnected during streaming for {method_path}")
            if call is not None:
                call.cancel()
            return
        except Exception as e:
            code = 2
            details = str(e)
            logger.error(f"Error handling gRPC request {method_path}: {e}")
        finally:
            stop_watch.set()
            if watcher is not None:
                watcher.join(timeout=1.0)

        try:
            trailers_str = f"grpc-status:{code}\r\ngrpc-message:{details}\r\n"
            trailers_bytes = trailers_str.encode("utf-8")
            trailer_frame = b"\x80" + struct.pack(">I", len(trailers_bytes)) + trailers_bytes
            send_chunk(trailer_frame)

            self.wfile.write(b"0\r\n\r\n")
            self.wfile.flush()
        except (BrokenPipeError, ConnectionResetError):
            pass


def main():
    parser = argparse.ArgumentParser(description="gRPC-Web to real gRPC lightweight Python proxy")
    parser.add_argument("--bind", default="127.0.0.1", help="Address to bind HTTP server to (default: 127.0.0.1)")
    parser.add_argument("--port", type=int, default=8081, help="Port to listen on (default: 8081)")
    parser.add_argument("--grpc-target", default="127.0.0.1:50051", help="Target gRPC server address (default: 127.0.0.1:50051)")
    args = parser.parse_args()

    logger.info(f"Starting gRPC-Web proxy on {args.bind}:{args.port} -> gRPC target {args.grpc_target}")
    server = ThreadedHTTPServer((args.bind, args.port), GrpcWebHandler)
    server.grpc_channel = create_grpc_channel(args.grpc_target)

    try:
        server.serve_forever()
    except KeyboardInterrupt:
        logger.info("Stopping gRPC-Web proxy...")
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
