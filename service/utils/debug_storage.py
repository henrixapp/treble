import os
import time
import uuid
import threading
import logging
import cv2
import numpy as np

logger = logging.getLogger("debug_storage")


class DebugStorageManager:
    """
    Ring-buffered debug image storage manager.
    Stores debug frames (OpenCV numpy ndarrays or raw JPG/PNG bytes) on disk
    and automatically purges images older than max_age_seconds (default 30 minutes).
    """

    def __init__(
        self,
        storage_dir: str | None = None,
        max_age_seconds: int = 1800,
        cleanup_interval: int = 60,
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

        self.storage_dir = os.path.abspath(storage_dir)
        self.max_age_seconds = max_age_seconds
        self.cleanup_interval = cleanup_interval
        self._lock = threading.Lock()

        os.makedirs(self.storage_dir, exist_ok=True)

        self._stop_event = threading.Event()
        self._cleanup_thread = threading.Thread(
            target=self._periodic_cleanup, daemon=True
        )
        self._cleanup_thread.start()

    def save_debug_frame(
        self, image_bytes_or_ndarray, prefix: str = "debug"
    ) -> str:
        """
        Saves an image frame (numpy ndarray or raw bytes) to disk.
        Returns unique image_id string.
        """
        if image_bytes_or_ndarray is None:
            raise ValueError("Image data cannot be None")

        if isinstance(image_bytes_or_ndarray, np.ndarray):
            success, encoded = cv2.imencode(".jpg", image_bytes_or_ndarray)
            if not success:
                raise ValueError("Failed to encode numpy array to JPG")
            img_bytes = encoded.tobytes()
        elif isinstance(image_bytes_or_ndarray, (bytes, bytearray)):
            img_bytes = bytes(image_bytes_or_ndarray)
        else:
            raise TypeError(
                f"Unsupported image format type: {type(image_bytes_or_ndarray)}"
            )

        image_id = f"{prefix}_{int(time.time() * 1000)}_{uuid.uuid4().hex[:8]}"
        filename = f"{image_id}.jpg"
        filepath = os.path.join(self.storage_dir, filename)

        with self._lock:
            with open(filepath, "wb") as f:
                f.write(img_bytes)

        return image_id

    def get_debug_frame(self, image_id: str) -> bytes | None:
        """
        Retrieves raw byte payload of stored debug image by image_id.
        Returns None if image does not exist or fails to read.
        """
        if not image_id:
            return None

        safe_id = os.path.basename(image_id)
        if safe_id.endswith(".jpg") or safe_id.endswith(".png"):
            filename = safe_id
        else:
            filename = f"{safe_id}.jpg"

        filepath = os.path.join(self.storage_dir, filename)

        if not os.path.isfile(filepath):
            filepath_raw = os.path.join(self.storage_dir, safe_id)
            if os.path.isfile(filepath_raw):
                filepath = filepath_raw
            else:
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


def save_debug_frame(image_bytes_or_ndarray, prefix: str = "debug") -> str:
    return get_default_manager().save_debug_frame(image_bytes_or_ndarray, prefix)


def get_debug_frame(image_id: str) -> bytes | None:
    return get_default_manager().get_debug_frame(image_id)


def cleanup_old_frames() -> int:
    return get_default_manager().cleanup_old_frames()
