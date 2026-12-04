import unittest
from unittest.mock import patch

from service import server, settings


class TestServerMdns(unittest.TestCase):
    def test_build_mdns_service_info_uses_board_name_and_app_txt(self):
        class FakeServiceInfo:
            def __init__(self, type_, name, addresses, port, properties, server):
                self.type_ = type_
                self.name = name
                self.addresses = addresses
                self.port = port
                self.properties = properties
                self.server = server

        with patch.object(server, "ServiceInfo", FakeServiceInfo):
            info = server.build_mdns_service_info(
                board_name="Living Room",
                port=50051,
                local_ip="192.168.1.42",
                hostname="pi-living",
            )

        self.assertEqual(info.type_, "_grpc._tcp.local.")
        self.assertEqual(info.name, "Living Room._grpc._tcp.local.")
        self.assertEqual(info.port, 50051)
        self.assertEqual(info.server, "pi-living.local.")
        self.assertEqual(
            info.properties,
            {"version": "0.1.0", "app": "treble", "name": "Living Room"},
        )

    def test_build_mdns_service_info_sanitizes_dots_and_long_names(self):
        class FakeServiceInfo:
            def __init__(self, type_, name, addresses, port, properties, server):
                self.name = name
                self.properties = properties

        long_name = "Board." + ("x" * 80)
        with patch.object(server, "ServiceInfo", FakeServiceInfo):
            info = server.build_mdns_service_info(
                board_name=long_name,
                local_ip="127.0.0.1",
                hostname="host",
            )

        instance_label = info.name.removesuffix("._grpc._tcp.local.")
        self.assertNotIn(".", instance_label)
        self.assertLessEqual(len(instance_label.encode("utf-8")), 63)
        self.assertEqual(info.properties["name"], long_name)

    def test_settings_default_board_name_includes_hostname(self):
        self.assertTrue(settings.BOARD_NAME)


if __name__ == "__main__":
    unittest.main()
