import os
import re
import subprocess

SLOT_PATTERN = re.compile(r"^\d+-\d+(\.\d+)*$")


def get_camera_usb_slot(dev_spec: str | int) -> str:
    r"""Resolves a camera device specification (integer index, device path, or slot string)

    to a USB port slot identifier string (e.g. "1-1.2").

    If dev_spec is already a slot string (matching pattern `^\d+-\d+(\.\d+)*$`),
    it is returned directly.

    Uses `udevadm info --attribute-walk` (or sysfs fallback) to walk parent USB device nodes.

    Fallback: If udevadm/sysfs fails or returns no match, returns `"cam_" + str(dev_spec)`.
    """
    dev_str = str(dev_spec)
    if SLOT_PATTERN.match(dev_str):
        return dev_str

    if isinstance(dev_spec, int) or dev_str.isdigit():
        dev_path = f"/dev/video{dev_spec}"
        dev_name = f"video{dev_spec}"
    elif dev_str.startswith("/dev/"):
        dev_path = dev_str
        dev_name = os.path.basename(dev_str)
    elif dev_str.startswith("video"):
        dev_path = f"/dev/{dev_str}"
        dev_name = dev_str
    else:
        dev_path = dev_str
        dev_name = os.path.basename(dev_str)

    # 1. Try udevadm info --attribute-walk
    try:
        res = subprocess.run(
            ["udevadm", "info", "--attribute-walk", f"--name={dev_path}"],
            capture_output=True,
            text=True,
            check=False,
        )
        if res.returncode == 0 and res.stdout:
            for line in res.stdout.splitlines():
                match_kernel = re.search(r'KERNELS=="([^"]+)"', line)
                if match_kernel:
                    kernel_val = match_kernel.group(1).split(":")[0]
                    if SLOT_PATTERN.match(kernel_val):
                        return kernel_val
                match_dev = re.search(r"looking at (?:parent )?device '([^']+)'", line)
                if match_dev:
                    node_name = os.path.basename(match_dev.group(1)).split(":")[0]
                    if SLOT_PATTERN.match(node_name):
                        return node_name
    except Exception:
        pass

    # 2. Try sysfs fallback
    try:
        sysfs_path = f"/sys/class/video4linux/{dev_name}/device"
        if os.path.exists(sysfs_path):
            real_path = os.path.realpath(sysfs_path)
            parts = real_path.split("/")
            for part in reversed(parts):
                clean_part = part.split(":")[0]
                if SLOT_PATTERN.match(clean_part):
                    return clean_part
    except Exception:
        pass

    return f"cam_{dev_spec}"
