import os
import json
import random
import shutil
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


def _sanitize_id(value: str) -> str:
    return str(value).replace("/", "_").replace(":", "_")


def _get_pb2():
    try:
        from .. import service_pb2
    except ImportError:
        import service_pb2
    return service_pb2


def _get_settings():
    try:
        from .. import settings
        return settings
    except ImportError:
        try:
            import settings
            return settings
        except ImportError:
            return None


def get_datasets_dir() -> str:
    settings = _get_settings()
    base_dir = getattr(settings, "DEBUG_DIR", "debug") if settings else "debug"
    datasets_dir = os.path.join(base_dir, "datasets")
    os.makedirs(datasets_dir, exist_ok=True)
    return datasets_dir


def get_staging_dir(datasets_dir: str | None = None) -> str:
    base = datasets_dir or get_datasets_dir()
    staging_dir = os.path.join(base, "_staging")
    os.makedirs(staging_dir, exist_ok=True)
    return staging_dir


def save_camera_analysis_frames(
    cam_id: str,
    before_frame: np.ndarray | None,
    current_frame: np.ndarray | None,
    event_id: str,
    timestamp_ms: int | None = None,
    target_dir: str | None = None,
) -> tuple[str, str]:
    if timestamp_ms is None:
        timestamp_ms = int(time.time() * 1000)

    safe_cam = _sanitize_id(cam_id)
    safe_event = _sanitize_id(event_id)

    event_dir = target_dir or os.path.join(get_datasets_dir(), safe_event)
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


def _write_event_dir(
    event_dir: str,
    event,
    raw_frames: dict | None = None,
) -> str:
    from google.protobuf.json_format import MessageToJson

    os.makedirs(event_dir, exist_ok=True)

    if raw_frames is not None:
        for cam_id, (before, current) in raw_frames.items():
            save_camera_analysis_frames(
                cam_id,
                before,
                current,
                event.event_id,
                target_dir=event_dir,
            )

    json_path = os.path.join(event_dir, "event.json")
    json_str = MessageToJson(event, indent=2)
    with open(json_path, "w", encoding="utf-8") as f:
        f.write(json_str)

    return event_dir


def save_dataset_event(
    event,
    raw_frames: dict | None = None,
    datasets_dir: str | None = None,
) -> str:
    """
    Saves complete event into a dedicated dataset subfolder:
    datasets/{event_id}/
      ├── event.json (contains camera info)
      ├── cam_{cam_id}_before.png
      └── cam_{cam_id}_current.png
    """
    base = datasets_dir or get_datasets_dir()
    safe_event = _sanitize_id(event.event_id)
    event_dir = os.path.join(base, safe_event)
    return _write_event_dir(event_dir, event, raw_frames=raw_frames)


def stage_dataset_event(
    event,
    raw_frames: dict | None = None,
    datasets_dir: str | None = None,
) -> str:
    """
    Stages a detected throw event in datasets/_staging/{event_id}/ while
    awaiting Turn Feedback from the client.
    """
    staging_dir = get_staging_dir(datasets_dir=datasets_dir)
    safe_event = _sanitize_id(event.event_id)
    event_dir = os.path.join(staging_dir, safe_event)
    return _write_event_dir(event_dir, event, raw_frames=raw_frames)


def cleanup_expired_staging(
    ttl_seconds: float | None = None,
    datasets_dir: str | None = None,
    now: float | None = None,
) -> int:
    """Removes staged throw directories older than ttl_seconds."""
    if ttl_seconds is None:
        settings = _get_settings()
        ttl_seconds = float(getattr(settings, "DATASET_STAGING_TTL_SECONDS", 3600.0)) if settings else 3600.0

    staging_dir = get_staging_dir(datasets_dir=datasets_dir)
    current_time = time.time() if now is None else now
    removed = 0

    for entry in os.scandir(staging_dir):
        if not entry.is_dir():
            continue
        try:
            age = current_time - entry.stat().st_mtime
            if age > ttl_seconds:
                shutil.rmtree(entry.path, ignore_errors=True)
                removed += 1
        except OSError as e:
            logger.warning(f"Failed to inspect/remove staged dir {entry.path}: {e}")
    return removed


def promote_staged_event(
    event_id: str,
    outcome_type: int,
    corrected_multiplicity: int | None = None,
    corrected_section: int | None = None,
    sample_rate: float | None = None,
    datasets_dir: str | None = None,
    rng: random.Random | None = None,
) -> str:
    """
    Resolves a staged throw according to Turn Feedback:
    - CORRECTED / FALSE_POSITIVE: always promoted to datasets/{event_id}/.
    - CONFIRMED: promoted with probability sample_rate; otherwise pruned.
    Writes ground_truth.json in benchmark.py's schema on promotion.
    Returns 'promoted', 'pruned', or 'missing'.
    """
    pb2 = _get_pb2()
    base = datasets_dir or get_datasets_dir()
    staging_dir = get_staging_dir(datasets_dir=base)
    safe_event = _sanitize_id(event_id)
    staged_event_dir = os.path.join(staging_dir, safe_event)

    if not os.path.isdir(staged_event_dir):
        logger.info(f"Staged event {event_id} not found in {staging_dir}; skipping.")
        return "missing"

    if sample_rate is None:
        settings = _get_settings()
        sample_rate = float(getattr(settings, "DATASET_CONFIRMED_SAMPLE_RATE", 0.10)) if settings else 0.10

    rand_val = rng.random() if rng is not None else random.random()

    if outcome_type == pb2.ThrowOutcomeType.CONFIRMED and rand_val >= sample_rate:
        shutil.rmtree(staged_event_dir, ignore_errors=True)
        return "pruned"

    event = load_dataset_event(staged_event_dir)

    dest_dir = os.path.join(base, safe_event)
    if os.path.exists(dest_dir):
        shutil.rmtree(dest_dir, ignore_errors=True)
    shutil.move(staged_event_dir, dest_dir)

    outcome_name = pb2.ThrowOutcomeType.Name(outcome_type)
    gt_payload: dict = {
        "eventId": event.event_id or event_id,
        "type": "THROW",
        "status": "FALSE_POSITIVE" if outcome_type == pb2.ThrowOutcomeType.FALSE_POSITIVE else "HIT",
        "outcome": outcome_name,
        "feedbackSource": "user",
    }

    if outcome_type == pb2.ThrowOutcomeType.CORRECTED:
        mult = corrected_multiplicity if corrected_multiplicity is not None else pb2.Multiplicity.MISS
        sec = corrected_section if corrected_section is not None else pb2.Field.MISSFIELD
        gt_payload["score"] = {
            "multiplicity": pb2.Multiplicity.Name(mult),
            "section": pb2.Field.Name(sec),
        }
    elif outcome_type == pb2.ThrowOutcomeType.CONFIRMED:
        gt_payload["score"] = {
            "multiplicity": pb2.Multiplicity.Name(event.dart_score.multiplicity),
            "section": pb2.Field.Name(event.dart_score.section),
        }

    gt_path = os.path.join(dest_dir, "ground_truth.json")
    with open(gt_path, "w", encoding="utf-8") as f:
        json.dump(gt_payload, f, indent=2)

    return "promoted"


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


