"""Dataset Store review and offline pipeline mismatch comparison."""

import json
import logging
import math
import os
import shutil
import threading
from typing import Optional

import cv2
import numpy as np

try:
    from service import service_pb2
    from service.benchmark import BenchmarkCamera
    from service.board_manager import BoardManager
    from service.utils.darts import coords_to_score
    from service.utils.debug_storage import (
        _sanitize_id,
        get_datasets_dir,
        load_dataset_event,
    )
except ImportError:
    import service_pb2
    from benchmark import BenchmarkCamera
    from board_manager import BoardManager
    from utils.darts import coords_to_score
    from utils.debug_storage import (
        _sanitize_id,
        get_datasets_dir,
        load_dataset_event,
    )

logger = logging.getLogger("dataset_review")

_CACHE_LOCK = threading.Lock()
_RERUN_CACHE: dict[str, tuple[service_pb2.DatasetLabel, str]] = {}


def _enum_from_name(enum_cls, name: Optional[str], default: int) -> int:
    if not name:
        return default
    upper = name.strip().upper()
    if upper == "NONE":
        return default
    try:
        return enum_cls.Value(upper)
    except ValueError:
        return default


def _score_value(mult: int, sec: int) -> int:
    if mult == service_pb2.Multiplicity.MISS or sec == service_pb2.Field.MISSFIELD:
        return 0
    if sec == service_pb2.Field.SINGLEBULL:
        return 50 if mult == service_pb2.Multiplicity.DOUBLE else 25
    return int(mult) * int(sec)


def _read_ground_truth_dict(event_dir: str) -> Optional[dict]:
    gt_path = os.path.join(event_dir, "ground_truth.json")
    if not os.path.exists(gt_path):
        return None
    with open(gt_path, "r", encoding="utf-8") as f:
        return json.load(f)


def _stored_label_from_files(
    event_dir: str,
    recorded_event: service_pb2.CvDebugEvent,
) -> tuple[service_pb2.DatasetLabel, str]:
    """Returns (DatasetLabel, event_type) from ground_truth.json or recorded_event."""
    gt_data = _read_ground_truth_dict(event_dir)
    if gt_data is not None:
        event_type = gt_data.get("type", "THROW")
        status = gt_data.get("status", "HIT")
        score_obj = gt_data.get("score") or {}
        mult = _enum_from_name(
            service_pb2.Multiplicity,
            score_obj.get("multiplicity"),
            service_pb2.Multiplicity.MISS,
        )
        sec = _enum_from_name(
            service_pb2.Field,
            score_obj.get("section"),
            service_pb2.Field.MISSFIELD,
        )
        coords_data = gt_data.get("coords")
        coords = (
            service_pb2.Coordinate(
                x=float(coords_data["x"]),
                y=float(coords_data["y"]),
            )
            if coords_data
            else service_pb2.Coordinate(
                x=recorded_event.board_2d_point.x,
                y=recorded_event.board_2d_point.y,
            )
            if recorded_event.HasField("board_2d_point")
            else None
        )
        label = service_pb2.DatasetLabel(
            status=status,
            multiplicity=mult,
            section=sec,
            verified=bool(gt_data.get("verified", False)),
            notes=str(gt_data.get("notes", "")),
            feedback_source=str(gt_data.get("feedbackSource", "")),
        )
        if coords is not None:
            label.coords.CopyFrom(coords)
        return label, event_type

    dart = recorded_event.dart_score
    status = "HIT" if dart.section != service_pb2.Field.MISSFIELD else "MISS"
    label = service_pb2.DatasetLabel(
        status=status,
        multiplicity=dart.multiplicity,
        section=dart.section,
        verified=False,
        notes="",
        feedback_source="recorded",
    )
    if recorded_event.HasField("board_2d_point"):
        label.coords.CopyFrom(recorded_event.board_2d_point)
    return label, "THROW"


def _rerun_pipeline_for_event(
    event_dir: str,
    event_id: str,
    recorded_event: service_pb2.CvDebugEvent,
) -> tuple[service_pb2.DatasetLabel, str]:
    """Re-runs the offline vision pipeline on stored frames without side effects."""
    cam_ids = [ca.cam_id for ca in recorded_event.camera_analyses if ca.cam_id]
    if not cam_ids:
        cam_ids = ["1-1", "1-2", "3-1", "3-2"]

    bm = BoardManager(
        logger,
        cam_ids,
        camera_factory=lambda spec, log: BenchmarkCamera(spec, log),
        enable_dataset_staging=False,
    )

    for ca in recorded_event.camera_analyses:
        cid = ca.cam_id
        if cid not in bm.cameras:
            continue
        cam = bm.cameras[cid]
        cal = ca.calibration
        if len(cal.camera_matrix) == 9 and len(cal.dist_coeffs) > 0:
            cam.camera_matrix = np.array(cal.camera_matrix, dtype=np.float32).reshape(
                3, 3
            )
            cam.dist_coeffs = np.array(cal.dist_coeffs, dtype=np.float32)
            cam.rvec = np.array(cal.rvec, dtype=np.float32)
            cam.tvec = np.array(cal.tvec, dtype=np.float32)
            cam.configured = True

        cam.camera_config = ca.camera_config
        cam._update_roi_mask()
        cam._update_projected_wires()

    for cid in cam_ids:
        cam = bm.cameras[cid]
        before_file = os.path.join(event_dir, f"cam_{cid}_before.png")
        current_file = os.path.join(event_dir, f"cam_{cid}_current.png")
        if os.path.exists(before_file) and os.path.exists(current_file):
            b_img = cv2.imread(before_file)
            c_img = cv2.imread(current_file)
            if b_img is not None and c_img is not None:
                cam.h, cam.w = b_img.shape[:2]
                cam.clear_camera(frame=b_img)
                cam.detect_motion(frame=c_img)
                cam.detect_dart()

    _, sub_scores = bm.subscribe("scores", f"review_score_{event_id}")
    _, sub_cv = bm.subscribe("cv_debug", f"review_cv_{event_id}")

    bm.compute_dart(event_id=event_id)

    pred_score = sub_scores.get_nowait() if not sub_scores.empty() else None
    pred_cv = sub_cv.get_nowait() if not sub_cv.empty() else None
    stage_name = pred_cv.stage_name if pred_cv else "no_event"

    pred_mult = service_pb2.Multiplicity.MISS
    pred_sec = service_pb2.Field.MISSFIELD
    pred_coords = None
    status = "FALSE_POSITIVE"

    if pred_score is not None:
        pred_mult = pred_score.multiplicity
        pred_sec = pred_score.section
        if pred_score.HasField("coords"):
            pred_coords = pred_score.coords
        status = (
            "HIT" if pred_sec != service_pb2.Field.MISSFIELD else "MISS"
        )
    elif pred_cv is not None and pred_cv.HasField("board_2d_point"):
        p = np.array([pred_cv.board_2d_point.x, pred_cv.board_2d_point.y])
        pred_mult, pred_sec = coords_to_score(p)
        pred_coords = service_pb2.Coordinate(x=float(p[0]), y=float(p[1]))
        status = (
            "HIT" if pred_sec != service_pb2.Field.MISSFIELD else "MISS"
        )

    prediction = service_pb2.DatasetLabel(
        status=status,
        multiplicity=pred_mult,
        section=pred_sec,
    )
    if pred_coords is not None:
        prediction.coords.CopyFrom(pred_coords)
    return prediction, stage_name


def _is_mismatch(
    stored: service_pb2.DatasetLabel,
    rerun: service_pb2.DatasetLabel,
) -> bool:
    if stored.status in ("FALSE_POSITIVE", "MISS"):
        if rerun.status != "HIT":
            return False
        if rerun.HasField("coords"):
            return math.hypot(rerun.coords.x, rerun.coords.y) <= 1.0
        return True
    return (
        rerun.status != stored.status
        or rerun.multiplicity != stored.multiplicity
        or rerun.section != stored.section
    )


def _build_summary(
    event_dir: str,
    event_id: str,
    force_rerun: bool = False,
) -> Optional[service_pb2.DatasetSampleSummary]:
    event_json_path = os.path.join(event_dir, "event.json")
    if not os.path.exists(event_json_path):
        return None

    recorded_event = load_dataset_event(event_dir)
    stored_label, event_type = _stored_label_from_files(event_dir, recorded_event)
    if event_type == "REMOVAL":
        return None

    with _CACHE_LOCK:
        cached = None if force_rerun else _RERUN_CACHE.get(event_id)

    has_rerun = cached is not None or force_rerun
    if force_rerun:
        rerun_pred, stage_name = _rerun_pipeline_for_event(
            event_dir, event_id, recorded_event
        )
        with _CACHE_LOCK:
            _RERUN_CACHE[event_id] = (rerun_pred, stage_name)
    elif cached is not None:
        rerun_pred, stage_name = cached
    else:
        rerun_pred = service_pb2.DatasetLabel()
        stage_name = "not_run"

    mismatch = _is_mismatch(stored_label, rerun_pred) if has_rerun else False
    cam_ids = [ca.cam_id for ca in recorded_event.camera_analyses if ca.cam_id]

    return service_pb2.DatasetSampleSummary(
        event_id=event_id,
        timestamp_ms=recorded_event.timestamp_ms,
        stored_label=stored_label,
        rerun_prediction=rerun_pred,
        is_mismatch=mismatch,
        rerun_stage_name=stage_name,
        cam_ids=cam_ids,
        has_rerun=has_rerun,
    )


def list_dataset_samples(
    filter_mode: int = service_pb2.DatasetFilter.UNVERIFIED_MISMATCHES,
    datasets_dir: Optional[str] = None,
) -> service_pb2.ListDatasetSamplesResponse:
    base = datasets_dir or get_datasets_dir()
    if not os.path.isdir(base):
        return service_pb2.ListDatasetSamplesResponse()

    all_summaries: list[service_pb2.DatasetSampleSummary] = []
    for entry_name in sorted(os.listdir(base), reverse=True):
        if entry_name.startswith("_"):
            continue
        event_dir = os.path.join(base, entry_name)
        if not os.path.isdir(event_dir):
            continue
        try:
            summary = _build_summary(event_dir, entry_name, force_rerun=False)
            if summary is not None:
                all_summaries.append(summary)
        except Exception as e:
            logger.warning(f"Skipping dataset sample {entry_name}: {e}")

    total_samples = len(all_summaries)
    total_mismatches = sum(1 for s in all_summaries if s.is_mismatch)
    unverified_mismatches = sum(
        1 for s in all_summaries if s.is_mismatch and not s.stored_label.verified
    )

    if filter_mode == service_pb2.DatasetFilter.UNVERIFIED_MISMATCHES:
        filtered = [
            s
            for s in all_summaries
            if s.is_mismatch and not s.stored_label.verified
        ]
    elif filter_mode == service_pb2.DatasetFilter.ALL_MISMATCHES:
        filtered = [s for s in all_summaries if s.is_mismatch]
    else:
        filtered = all_summaries

    return service_pb2.ListDatasetSamplesResponse(
        samples=filtered,
        total_samples=total_samples,
        total_mismatches=total_mismatches,
        unverified_mismatches=unverified_mismatches,
    )


def get_dataset_sample(
    event_id: str,
    datasets_dir: Optional[str] = None,
    include_images: bool = True,
) -> Optional[service_pb2.GetDatasetSampleResponse]:
    base = datasets_dir or get_datasets_dir()
    safe_id = _sanitize_id(event_id)
    event_dir = os.path.join(base, safe_id)
    if not os.path.isdir(event_dir):
        return None

    recorded_event = load_dataset_event(event_dir)
    summary = _build_summary(event_dir, safe_id, force_rerun=False)
    if summary is None:
        return None

    frames: list[service_pb2.DatasetCameraFrame] = []
    if include_images:
        cam_ids = list(summary.cam_ids) or ["1-1", "1-2", "3-1", "3-2"]
        for cid in cam_ids:
            before_path = os.path.join(event_dir, f"cam_{cid}_before.png")
            current_path = os.path.join(event_dir, f"cam_{cid}_current.png")
            before_bytes = b""
            current_bytes = b""
            if os.path.exists(before_path):
                with open(before_path, "rb") as f:
                    before_bytes = f.read()
            if os.path.exists(current_path):
                with open(current_path, "rb") as f:
                    current_bytes = f.read()
            frames.append(
                service_pb2.DatasetCameraFrame(
                    cam_id=cid,
                    before_image=service_pb2.Picture(
                        data=before_bytes, encoding="png"
                    ),
                    current_image=service_pb2.Picture(
                        data=current_bytes, encoding="png"
                    ),
                )
            )

    return service_pb2.GetDatasetSampleResponse(
        summary=summary,
        recorded_event=recorded_event,
        camera_frames=frames,
    )


def rerun_dataset_sample(
    event_id: str,
    datasets_dir: Optional[str] = None,
) -> Optional[service_pb2.DatasetSampleSummary]:
    """Run the CV pipeline for a single recorded dataset sample and return its updated summary."""
    base = datasets_dir or get_datasets_dir()
    safe_id = _sanitize_id(event_id)
    if not safe_id:
        return None
    event_dir = os.path.join(base, safe_id)
    if not os.path.isdir(event_dir):
        return None
    return _build_summary(event_dir, safe_id, force_rerun=True)


def get_dataset_sample_image(
    event_id: str,
    cam_id: str,
    frame_type: int = 0,
    datasets_dir: Optional[str] = None,
) -> Optional[service_pb2.Picture]:
    """Load a single camera PNG (current or before) for a recorded dataset sample."""
    base = datasets_dir or get_datasets_dir()
    safe_id = _sanitize_id(event_id)
    safe_cam_id = _sanitize_id(cam_id)
    if not safe_id or not safe_cam_id:
        return None
    event_dir = os.path.join(base, safe_id)
    if not os.path.isdir(event_dir):
        return None

    suffix = (
        "before"
        if frame_type == service_pb2.DatasetFrameType.DATASET_FRAME_BEFORE
        else "current"
    )
    img_path = os.path.join(event_dir, f"cam_{safe_cam_id}_{suffix}.png")
    if not os.path.exists(img_path):
        return None

    with open(img_path, "rb") as f:
        return service_pb2.Picture(data=f.read(), encoding="png")


def verify_dataset_sample(
    event_id: str,
    delete_sample: bool = False,
    updated_label: Optional[service_pb2.DatasetLabel] = None,
    datasets_dir: Optional[str] = None,
) -> tuple[bool, str]:
    base = datasets_dir or get_datasets_dir()
    safe_id = _sanitize_id(event_id)
    event_dir = os.path.join(base, safe_id)
    if not os.path.isdir(event_dir):
        return False, f"Dataset sample '{event_id}' not found"

    if delete_sample:
        shutil.rmtree(event_dir, ignore_errors=True)
        with _CACHE_LOCK:
            _RERUN_CACHE.pop(safe_id, None)
        return True, f"Deleted dataset sample '{safe_id}'"

    existing_gt = _read_ground_truth_dict(event_dir) or {}
    label = updated_label or service_pb2.DatasetLabel(status="HIT")
    status = label.status or "HIT"

    gt_payload: dict = {
        "eventId": existing_gt.get("eventId", safe_id),
        "type": existing_gt.get("type", "THROW"),
        "status": status,
        "verified": True,
        "feedbackSource": "review",
        "notes": label.notes,
    }
    if "outcome" in existing_gt:
        gt_payload["outcome"] = existing_gt["outcome"]
    if "coords" in existing_gt:
        gt_payload["coords"] = existing_gt["coords"]
    elif label.HasField("coords"):
        gt_payload["coords"] = {
            "x": label.coords.x,
            "y": label.coords.y,
        }

    if status != "FALSE_POSITIVE":
        gt_payload["score"] = {
            "multiplicity": service_pb2.Multiplicity.Name(label.multiplicity),
            "section": service_pb2.Field.Name(label.section),
            "value": _score_value(label.multiplicity, label.section),
        }

    gt_path = os.path.join(event_dir, "ground_truth.json")
    with open(gt_path, "w", encoding="utf-8") as f:
        json.dump(gt_payload, f, indent=2)

    return True, f"Verified dataset sample '{safe_id}'"
