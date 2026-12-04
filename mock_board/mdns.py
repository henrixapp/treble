"""mDNS / Zeroconf service advertisement for the Mock Board."""

import logging
import socket
from typing import Optional

try:
    from zeroconf import ServiceInfo, Zeroconf
except ImportError:
    ServiceInfo = None
    Zeroconf = None

logger = logging.getLogger("mock_board.mdns")


def get_local_ip() -> str:
    """Determine the primary local IPv4 address for mDNS advertisement."""
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        s.connect(("8.8.8.8", 1))
        return s.getsockname()[0]
    except OSError:
        return "127.0.0.1"
    finally:
        s.close()


class MdnsBroadcaster:
    """Registers and unregisters the Mock Board on _grpc._tcp.local."""

    def __init__(self, service_name: str = "TrebleMockBoard", port: int = 50051):
        self.service_name = service_name
        self.port = port
        self._zc: Optional[object] = None
        self._info: Optional[object] = None

    def start(self) -> bool:
        if Zeroconf is None or ServiceInfo is None:
            logger.warning("zeroconf package not installed; skipping mDNS advertisement")
            return False

        hostname = socket.gethostname()
        local_ip = get_local_ip()
        label = self.service_name.replace(".", "-").strip().encode("utf-8")[:63].decode(
            "utf-8", errors="ignore"
        ).strip() or "TrebleMockBoard"
        full_name = f"{label}._grpc._tcp.local."

        self._info = ServiceInfo(
            "_grpc._tcp.local.",
            full_name,
            addresses=[socket.inet_aton(local_ip)],
            port=self.port,
            properties={
                "version": "0.1.0",
                "app": "treble",
                "name": self.service_name,
                "mock": "true",
            },
            server=f"{hostname}.local.",
        )
        self._zc = Zeroconf()
        self._zc.register_service(self._info)
        logger.info(f"Broadcasting mDNS {full_name} on {local_ip}:{self.port}")
        return True

    def stop(self) -> None:
        if self._zc is not None and self._info is not None:
            try:
                self._zc.unregister_service(self._info)
            except Exception as e:
                logger.debug(f"mDNS unregister error: {e}")
            try:
                self._zc.close()
            except Exception as e:
                logger.debug(f"mDNS close error: {e}")
        self._zc = None
        self._info = None
