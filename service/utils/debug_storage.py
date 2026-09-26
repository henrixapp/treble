import os
import time
import uuid
import threading
import logging
import cv2
import numpy as np

from collections import OrderedDict

logger = logging.getLogger("debug_storage")


class DebugStorageManager:
    """
    Ring-buffered debug image storage manager.
    Stores recent debug frames in an in-memory ring buffer (RAM) for fast live visualization
    and serves them with zero disk I/O. Optionally persists to disk and purges old files.
    """

    def __init__(
        self,
        storage_dir: str | None = None,
        max_age_seconds: int = 1800,
        cleanup_interval: int = 60,
        max_memory_frames: int = 100,
    ):
        if storage_dir is None:
            try:
                import settings

                storage_dir = getattr(settings, "DEBUG_DIR", None)
            except ImportError:
                storage_dir = None

            if not storage_dir:
                base_dir = os.path.dirname(
                    os.path.dirname(os.path.abspath(__file__))
                )
                storage_dir = os.path.join(base_dir, "debug")
        if not os.path.exists(storage_dir):
            os.makedirs(storage_dir, exist_ok=True)
        self.storage_dir = os.path.abspath(storage_dir)
        self.max_age_seconds = max_age_seconds
        self.cleanup_interval = cleanup_interval
        self.max_memory_frames = max_memory_frames
        self._memory_ring_buffer = OrderedDict()
        self._lock = threading.Lock()

        os.makedirs(self.storage_dir, exist_ok=True)

        self._stop_event = threading.Event()
        self._cleanup_thread = threading.Thread(
            target=self._periodic_cleanup, daemon=True
        )
        self._cleanup_thread.start()

    def save_debug_frame(
        self,
        image_bytes_or_ndarray,
        prefix: str = "debug",
        persist_disk: bool = False,
        encoding: str = "jpg",
    ) -> str:
        """
        Saves an image frame into the in-memory ring buffer (RAM).
        Only writes to disk if persist_disk is True.
        Returns unique image_id string.
        """
        if image_bytes_or_ndarray is None:
            raise ValueError("Image data cannot be None")

        if isinstance(image_bytes_or_ndarray, np.ndarray):
            ext = ".jpg" if encoding == "jpg" else ".png"
            params = [cv2.IMWRITE_JPEG_QUALITY, 85] if encoding == "jpg" else []
            success, encoded = cv2.imencode(ext, image_bytes_or_ndarray, params)
            if not success:
                raise ValueError(f"Failed to encode numpy array to {encoding}")
            img_bytes = encoded.tobytes()
        elif isinstance(image_bytes_or_ndarray, (bytes, bytearray)):
            img_bytes = bytes(image_bytes_or_ndarray)
        else:
            raise TypeError(
                f"Unsupported image format type: {type(image_bytes_or_ndarray)}"
            )

        image_id = f"{prefix}_{int(time.time() * 1000)}_{uuid.uuid4().hex[:8]}"

        with self._lock:
            self._memory_ring_buffer[image_id] = img_bytes
            if len(self._memory_ring_buffer) > self.max_memory_frames:
                self._memory_ring_buffer.popitem(last=False)

            if persist_disk:
                filename = f"{image_id}.{encoding}"
                filepath = os.path.join(self.storage_dir, filename)
                with open(filepath, "wb") as f:
                    f.write(img_bytes)

        return image_id

    def get_debug_frame(self, image_id: str) -> bytes | None:
        """
        Retrieves raw byte payload of stored debug image by image_id.
        Checks in-memory ring buffer first, then falls back to disk.
        Returns None if image does not exist or fails to read.
        """
        if not image_id:
            return None

        with self._lock:
            if image_id in self._memory_ring_buffer:
                return self._memory_ring_buffer[image_id]
            base_id = os.path.splitext(image_id)[0]
            if base_id in self._memory_ring_buffer:
                return self._memory_ring_buffer[base_id]

        safe_id = os.path.basename(image_id)
        if safe_id.endswith(".png") or safe_id.endswith(".jpg"):
            filename = safe_id
        else:
            filename = f"{safe_id}.png"

        filepath = os.path.join(self.storage_dir, filename)

        if not os.path.isfile(filepath):
            # Fallback check for .jpg if .png wasn't found
            if not safe_id.endswith(".jpg"):
                jpg_path = os.path.join(self.storage_dir, f"{safe_id}.jpg")
                if os.path.isfile(jpg_path):
                    filepath = jpg_path
            filepath_raw = os.path.join(self.storage_dir, safe_id)
            if not os.path.isfile(filepath) and os.path.isfile(filepath_raw):
                filepath = filepath_raw

        if not os.path.isfile(filepath):
            return None

        try:
            with self._lock:
                with open(filepath, "rb") as f:
                    return f.read()
        except OSError as e:
            logger.error(f"Error reading debug frame '{image_id}': {e}")
            return None

    def cleanup_old_frames(self) -> int:
        """
        Purges debug files older than max_age_seconds from storage directory.
        Returns count of purged files.
        """
        now = time.time()
        purged_count = 0
        with self._lock:
            if not os.path.exists(self.storage_dir):
                return 0
            for fname in os.listdir(self.storage_dir):
                fpath = os.path.join(self.storage_dir, fname)
                if os.path.isfile(fpath):
                    try:
                        mtime = os.path.getmtime(fpath)
                        if now - mtime > self.max_age_seconds:
                            os.remove(fpath)
                            purged_count += 1
                    except OSError as e:
                        logger.warning(
                            f"Failed to remove old debug frame '{fpath}': {e}"
                        )
        return purged_count

    def _periodic_cleanup(self):
        while not self._stop_event.is_set():
            self._stop_event.wait(self.cleanup_interval)
            if self._stop_event.is_set():
                break
            try:
                self.cleanup_old_frames()
            except Exception as e:
                logger.error(f"Error during debug storage cleanup: {e}")

    def stop(self):
        self._stop_event.set()


_default_manager = None
_default_manager_lock = threading.Lock()


def get_default_manager() -> DebugStorageManager:
    global _default_manager
    if _default_manager is None:
        with _default_manager_lock:
            if _default_manager is None:
                _default_manager = DebugStorageManager()
    return _default_manager


def save_debug_frame(
    image_bytes_or_ndarray,
    prefix: str = "debug",
    persist_disk: bool = False,
    encoding: str = "jpg",
) -> str:
    return get_default_manager().save_debug_frame(
        image_bytes_or_ndarray,
        prefix=prefix,
        persist_disk=persist_disk,
        encoding=encoding,
    )


def get_debug_frame(image_id: str) -> bytes | None:
    return get_default_manager().get_debug_frame(image_id)


def cleanup_old_frames() -> int:
    return get_default_manager().cleanup_old_frames()


def get_datasets_dir() -> str:
    try:
        import settings

        base_dir = getattr(settings, "DEBUG_DIR", "debug")
    except ImportError:
        base_dir = "debug"
    datasets_dir = os.path.join(base_dir, "datasets")
    os.makedirs(datasets_dir, exist_ok=True)
    return datasets_dir


def save_camera_analysis_frames(
    cam_id: str,
    before_frame: np.ndarray | None,
    current_frame: np.ndarray | None,
    event_id: str,
    timestamp_ms: int | None = None,
) -> tuple[str, str]:
    if timestamp_ms is None:
        timestamp_ms = int(time.time() * 1000)

    datasets_dir = get_datasets_dir()
    safe_cam = str(cam_id).replace("/", "_").replace(":", "_")
    safe_event = str(event_id).replace("/", "_").replace(":", "_")

    event_dir = os.path.join(datasets_dir, safe_event)
    os.makedirs(event_dir, exist_ok=True)

    before_fname = f"cam_{safe_cam}_before.png"
    current_fname = f"cam_{safe_cam}_current.png"

    before_path = os.path.join(event_dir, before_fname)
    current_path = os.path.join(event_dir, current_fname)

    if before_frame is not None:
        cv2.imwrite(before_path, before_frame)
    if current_frame is not None:
        cv2.imwrite(current_path, current_frame)

    rel_before = os.path.join("datasets", safe_event, before_fname)
    rel_current = os.path.join("datasets", safe_event, current_fname)
    return rel_before, rel_current


def save_dataset_event(
    event,
    raw_frames: dict | None = None,
) -> str:
    """
    Saves complete event into a dedicated dataset subfolder:
    datasets/{event_id}/
      ├── event.json (contains camera info)
      ├── cam_{cam_id}_before.png
      └── cam_{cam_id}_current.png
    """
    from google.protobuf.json_format import MessageToJson

    datasets_dir = get_datasets_dir()
    safe_event = str(event.event_id).replace("/", "_").replace(":", "_")
    event_dir = os.path.join(datasets_dir, safe_event)
    os.makedirs(event_dir, exist_ok=True)

    if raw_frames is not None:
        for cam_id, (before, current) in raw_frames.items():
            save_camera_analysis_frames(cam_id, before, current, safe_event)


    json_path = os.path.join(event_dir, "event.json")
    json_str = MessageToJson(event, indent=2)
    with open(json_path, "w", encoding="utf-8") as f:
        f.write(json_str)

    return event_dir


def load_dataset_event(event_dir_or_json_path: str):
    from google.protobuf.json_format import Parse

    try:
        from .. import service_pb2
    except ImportError:
        import service_pb2

    if os.path.isdir(event_dir_or_json_path):
        json_path = os.path.join(event_dir_or_json_path, "event.json")
    else:
        json_path = event_dir_or_json_path

    with open(json_path, "r", encoding="utf-8") as f:
        content = f.read()

    event = service_pb2.CvDebugEvent()
    Parse(content, event)
    return event


