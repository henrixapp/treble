"""CLI entrypoint for the Treble Mock Board."""

import argparse
import logging
import signal
import sys
import threading

from mock_board.grpc_server import start_grpc_server
from mock_board.mdns import MdnsBroadcaster
from mock_board.state import MockBoardState
from mock_board.web_server import start_web_server


def parse_args(argv=None):
    parser = argparse.ArgumentParser(description="Treble Mock Board gRPC & Web Simulator")
    parser.add_argument("--grpc-port", type=int, default=50051, help="gRPC listen port (default: 50051)")
    parser.add_argument("--web-port", type=int, default=8080, help="Web UI listen port (default: 8080)")
    parser.add_argument("--mdns-name", default="TrebleMockBoard", help="mDNS instance name (default: TrebleMockBoard)")
    parser.add_argument("--no-mdns", action="store_true", help="Disable mDNS advertisement")
    parser.add_argument("--instant-throw", action="store_true", help="Emit SingleDartScore immediately without motion delay")
    return parser.parse_args(argv)


def main(argv=None) -> int:
    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s [%(name)s] %(levelname)s: %(message)s",
    )
    args = parse_args(argv)

    state = MockBoardState(instant_throw=args.instant_throw)
    grpc_server, grpc_port = start_grpc_server(state, port=args.grpc_port)
    web_server, web_port = start_web_server(state, port=args.web_port)

    mdns = None
    if not args.no_mdns:
        mdns = MdnsBroadcaster(service_name=args.mdns_name, port=grpc_port)
        mdns.start()

    logging.info(f"Mock Board ready -> Web UI: http://localhost:{web_port} | gRPC: 0.0.0.0:{grpc_port}")

    stop_event = threading.Event()

    def _handle_signal(_signum, _frame):
        stop_event.set()

    signal.signal(signal.SIGINT, _handle_signal)
    signal.signal(signal.SIGTERM, _handle_signal)

    try:
        while not stop_event.is_set():
            stop_event.wait(0.5)
    finally:
        logging.info("Shutting down Mock Board...")
        if mdns is not None:
            mdns.stop()
        web_server.shutdown()
        web_server.server_close()
        grpc_server.stop(grace=2)

    return 0


if __name__ == "__main__":
    sys.exit(main())
