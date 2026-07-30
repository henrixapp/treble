import unittest
from unittest.mock import MagicMock, patch

from service.utils.udev import get_camera_usb_slot


class TestUdevUtils(unittest.TestCase):

    def test_direct_slot_strings(self):
        """If input is already a valid slot string, return it directly."""
        self.assertEqual(get_camera_usb_slot("1-1.2"), "1-1.2")
        self.assertEqual(get_camera_usb_slot("3-2"), "3-2")
        self.assertEqual(get_camera_usb_slot("1-1.4.3"), "1-1.4.3")

    @patch("subprocess.run")
    def test_udevadm_success(self, mock_run):
        """Test resolving device index/path via udevadm output."""
        mock_output = """
looking at device '/devices/platform/soc/3f980000.usb/usb1/1-1/1-1.2/1-1.2:1.0/video4linux/video0':
    KERNEL=="video0"
    SUBSYSTEM=="video4linux"

looking at parent device '/devices/platform/soc/3f980000.usb/usb1/1-1/1-1.2/1-1.2:1.0':
    KERNELS=="1-1.2:1.0"
    SUBSYSTEMS=="usb"

looking at parent device '/devices/platform/soc/3f980000.usb/usb1/1-1/1-1.2':
    KERNELS=="1-1.2"
    SUBSYSTEMS=="usb"
"""
        mock_run.return_value = MagicMock(returncode=0, stdout=mock_output)

        # Test integer dev_spec
        slot = get_camera_usb_slot(0)
        self.assertEqual(slot, "1-1.2")
        mock_run.assert_called_with(
            ["udevadm", "info", "--attribute-walk", "--name=/dev/video0"],
            capture_output=True,
            text=True,
            check=False,
        )

        # Test dev path string
        slot_path = get_camera_usb_slot("/dev/video0")
        self.assertEqual(slot_path, "1-1.2")

    @patch("os.path.realpath")
    @patch("os.path.exists")
    @patch("subprocess.run")
    def test_sysfs_fallback(self, mock_run, mock_exists, mock_realpath):
        """Test fallback to sysfs if udevadm fails."""
        mock_run.return_value = MagicMock(returncode=1, stdout="")
        mock_exists.return_value = True
        mock_realpath.return_value = (
            "/sys/devices/platform/soc/3f980000.usb/usb1/1-1/1-1.3/1-1.3:1.0/video4linux/video2"
        )

        slot = get_camera_usb_slot(2)
        self.assertEqual(slot, "1-1.3")

    @patch("subprocess.run", side_effect=FileNotFoundError("udevadm not found"))
    @patch("os.path.exists", return_value=False)
    def test_udevadm_absent_fallback(self, mock_exists, mock_run):
        """Test fallback when udevadm binary is absent and sysfs does not exist."""
        self.assertEqual(get_camera_usb_slot(0), "cam_0")
        self.assertEqual(get_camera_usb_slot("/dev/video2"), "cam_/dev/video2")

    @patch("subprocess.run")
    @patch("os.path.exists", return_value=False)
    def test_no_matching_slot_fallback(self, mock_exists, mock_run):
        """Test fallback when udevadm output contains no matching slot pattern."""
        mock_output = """
looking at device '/devices/virtual/video0':
    KERNEL=="video0"
"""
        mock_run.return_value = MagicMock(returncode=0, stdout=mock_output)
        self.assertEqual(get_camera_usb_slot(0), "cam_0")


if __name__ == "__main__":
    unittest.main()
