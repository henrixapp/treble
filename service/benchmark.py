#!/usr/bin/env python3
"""
Benchmark Harness for Treble CV Pipeline.

Evaluates dart detection and triangulation accuracy against ground truth annotations
using recorded multi-camera dataset events.

Run via:
    nix-shell --run "python3 -m service.benchmark --dataset dataset"
"""

import argparse
import json
import logging
import math
import os
import sys
import threading
import time
from dataclasses import asdict, dataclass, field
from typing import Any, Dict, List, Optional, Tuple

import cv2
import numpy as np

# Ensure repository root is on sys.path
repo_root = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
if repo_root not in sys.path:
    sys.path.insert(0, repo_root)

from service import board_manager, service_pb2
from service.board_camera import DartCamera
from service.board_manager import BoardManager
from service.line_finder import get_line_finder_strategy
from service.utils.darts import coords_to_score

# Dartboard radius in millimeters (double outer wire standard radius is 170mm)
BOARD_RADIUS_MM = 170.0

MULTIPLICITY_MAP = {
    0: "NONE",
    1: "SINGLE",
    2: "DOUBLE",
    3: "TREBLE",
    service_pb2.MISS: "NONE",
    service_pb2.SINGLE: "SINGLE",
    service_pb2.DOUBLE: "DOUBLE",
    service_pb2.TREBLE: "TREBLE",
}

SECTION_MAP = {
    0: "MISS",
    1: "ONE",
    2: "TWO",
    3: "THREE",
    4: "FOUR",
    5: "FIVE",
    6: "SIX",
    7: "SEVEN",
    8: "EIGHT",
    9: "NINE",
    10: "TEN",
    11: "ELEVEN",
    12: "TWELVE",
    13: "THIRTEEN",
    14: "FOURTEEN",
    15: "FIFTEEN",
    16: "SIXTEEN",
    17: "SEVENTEEN",
    18: "EIGHTEEN",
    19: "NINETEEN",
    20: "TWENTY",
    25: "BULL",
}


class BenchmarkCamera(DartCamera):
    """Headless camera implementation for deterministic offline replay without V4L2 devices."""

    def __init__(self, slot_id: str, logger: logging.Logger):
        self.slot_id = str(slot_id)
        self.cam_id = str(slot_id)
        self.logger = logger
        self.h, self.w = 720, 1280
        self.grabbed = True
        self.stream = None
        self.worker = None
        self._lock = threading.Lock()
        self._latest_status = {}
        self.data = {
            "frame_delta": np.zeros((self.h, self.w), dtype=np.uint8),
            "frame": None,
            "before_frame": None,
            "motion_detected": False,
            "ref_frame_float": None,
            "total_pixels": 0,
        }
        self.safe_slot = str(slot_id).replace("/", "_").replace(":", "_")
        self.camera_matrix = None
        self.dist_coeffs = None
        self.rvec = None
        self.tvec = None
        self.current_dart_line = None
        self.line_finder = get_line_finder_strategy()
        self.current_dart_inlier_ratio = 0.0
        self.current_dart_disagreement = False
        self.current_dart_confidence = 0.0
        self.current_dart_details = {}
        self.last_debug_image_id = ""
        self.configured = False
        self.camera_config = None
        self._projected_wires = []
        self._roi_mask = None


@dataclass
class EventBenchmarkResult:
    event_id: str
    event_type: str  # "THROW" or "REMOVAL"
    status: str  # "HIT", "MISS", "NO_DART"
    triangulation_success: bool
    stage_name: str
    has_disagreement: bool
    true_multiplicity: Optional[str]
    true_section: Optional[str]
    true_coords: Optional[Tuple[float, float]]
    pred_multiplicity: Optional[str]
    pred_section: Optional[str]
    pred_coords: Optional[Tuple[float, float]]
    section_match: bool
    multiplicity_match: bool
    exact_match: bool
    distance_error_normalized: Optional[float]
    distance_error_mm: Optional[float]
    execution_time_ms: float
    cam_dart_detected: Dict[str, bool] = field(default_factory=dict)


@dataclass
class BenchmarkSummary:
    total_samples: int
    evaluated_throws: int
    removal_events: int
    triangulation_successes: int
    triangulation_success_rate: float
    exact_score_matches: int
    exact_score_accuracy: float
    section_matches: int
    section_accuracy: float
    multiplicity_matches: int
    multiplicity_accuracy: float
    mean_distance_error_norm: float
    median_distance_error_norm: float
    mean_distance_error_mm: float
    median_distance_error_mm: float
    max_distance_error_mm: float
    total_execution_time_s: float
    results: List[EventBenchmarkResult] = field(default_factory=list)


def normalize_label(val: Any, mapping: Dict[Any, str]) -> Optional[str]:
    """Helper to convert int/enum representation to standard string label."""
    if val is None:
        return None
    if isinstance(val, str):
        return val.upper()
    return mapping.get(val, str(val))


def evaluate_event(
    event_dir: str,
    logger: logging.Logger,
) -> Optional[EventBenchmarkResult]:
    """Evaluates a single recorded event against ground_truth.json."""
    event_json_path = os.path.join(event_dir, "event.json")
    gt_json_path = os.path.join(event_dir, "ground_truth.json")

    if not os.path.exists(event_json_path) or not os.path.exists(gt_json_path):
        return None

    with open(event_json_path, "r") as f:
        ev_data = json.load(f)
    with open(gt_json_path, "r") as f:
        gt_data = json.load(f)

    event_id = gt_data.get("eventId", os.path.basename(event_dir))
    event_type = gt_data.get("type", "THROW")
    status = gt_data.get("status", "HIT")

    gt_score = gt_data.get("score") or {}
    true_mult = gt_score.get("multiplicity")
    true_sec = gt_score.get("section")
    gt_coords = gt_data.get("coords")
    true_coords = (float(gt_coords["x"]), float(gt_coords["y"])) if gt_coords else None

    # Discover camera IDs present in this event
    cam_analyses = ev_data.get("cameraAnalyses", [])
    cam_ids = [ca["camId"] for ca in cam_analyses if "camId" in ca]
    if not cam_ids:
        cam_ids = ["1-1", "1-2", "3-1", "3-2"]

    # Disable disk persistence of benchmark events
    board_manager.save_dataset_event = lambda *args, **kwargs: None
    board_manager.stage_dataset_event = lambda *args, **kwargs: None
    board_manager.cleanup_expired_staging = lambda *args, **kwargs: 0

    bm = BoardManager(
        logger, cam_ids, camera_factory=lambda spec, log: BenchmarkCamera(spec, log)
    )

    # Configure cameras with calibration parameters and ROI from event
    for ca in cam_analyses:
        cid = ca.get("camId")
        if cid not in bm.cameras:
            continue
        cam = bm.cameras[cid]
        cal = ca.get("calibration", {})
        if "cameraMatrix" in cal and "distCoeffs" in cal:
            cam.camera_matrix = np.array(cal["cameraMatrix"], dtype=np.float32).reshape(3, 3)
            cam.dist_coeffs = np.array(cal["distCoeffs"], dtype=np.float32)
            cam.rvec = np.array(cal["rvec"], dtype=np.float32)
            cam.tvec = np.array(cal["tvec"], dtype=np.float32)
            cam.configured = True

        cfg = ca.get("cameraConfig", {})
        corners = []
        for c in cfg.get("corners", []):
            corners.append(
                service_pb2.Corner(
                    name=c["name"],
                    image_coord=service_pb2.Coordinate(
                        x=c["imageCoord"]["x"], y=c["imageCoord"]["y"]
                    ),
                )
            )
        cam.camera_config = service_pb2.CameraConfig(cam_id=cid, corners=corners)
        cam._update_roi_mask()
        cam._update_projected_wires()

    # Replay before & current frames through cameras
    start_time = time.time()
    cam_dart_detected = {}

    for cid in cam_ids:
        cam = bm.cameras[cid]
        before_file = os.path.join(event_dir, f"cam_{cid}_before.png")
        current_file = os.path.join(event_dir, f"cam_{cid}_current.png")
        if os.path.exists(before_file) and os.path.exists(current_file):
            b_img = cv2.imread(before_file)
            c_img = cv2.imread(current_file)
            cam.h, cam.w = b_img.shape[:2]
            cam.clear_camera(frame=b_img)
            cam.detect_motion(frame=c_img)
            cam.detect_dart()
            cam_dart_detected[cid] = bool(cam.has_valid_dart())
        else:
            cam_dart_detected[cid] = False

    # Subscribe to outputs
    _, sub_scores = bm.subscribe("scores", f"bm_score_{event_id}")
    _, sub_cv = bm.subscribe("cv_debug", f"bm_cv_{event_id}")

    # Run board manager computation
    bm.compute_dart(event_id=event_id)

    pred_score = sub_scores.get_nowait() if not sub_scores.empty() else None
    pred_cv = sub_cv.get_nowait() if not sub_cv.empty() else None

    exec_time_ms = (time.time() - start_time) * 1000.0

    triangulation_success = (
        pred_cv is not None and pred_cv.stage_name == "triangulation_success"
    )
    stage_name = pred_cv.stage_name if pred_cv else "no_event"
    has_disagreement = pred_cv.has_disagreement if pred_cv else False

    pred_mult = None
    pred_sec = None
    pred_coords = None

    if pred_score is not None:
        pred_mult = normalize_label(pred_score.multiplicity, MULTIPLICITY_MAP)
        pred_sec = normalize_label(pred_score.section, SECTION_MAP)
        if pred_score.HasField("coords"):
            pred_coords = (float(pred_score.coords.x), float(pred_score.coords.y))
    elif pred_cv is not None and pred_cv.HasField("board_2d_point"):
        p = np.array([pred_cv.board_2d_point.x, pred_cv.board_2d_point.y])
        m_calc, s_calc = coords_to_score(p)
        pred_mult = normalize_label(m_calc, MULTIPLICITY_MAP)
        pred_sec = normalize_label(s_calc, SECTION_MAP)
        pred_coords = (float(p[0]), float(p[1]))

    # Compute matches and spatial error
    if status == "MISS":
        # A miss is correct if detected as miss/none or outside radius > 1.0
        is_outside = (
            pred_coords is not None
            and math.hypot(pred_coords[0], pred_coords[1]) > 1.0
        )
        exact_match = (pred_mult is None and pred_sec is None) or is_outside
        section_match = exact_match
        multiplicity_match = exact_match
    elif event_type == "REMOVAL":
        # Removals should either fail triangulation or result in out-of-bounds coords
        is_outside = (
            pred_coords is not None
            and math.hypot(pred_coords[0], pred_coords[1]) > 1.0
        )
        exact_match = (not triangulation_success) or is_outside
        section_match = exact_match
        multiplicity_match = exact_match
    else:
        section_match = pred_sec == true_sec
        multiplicity_match = pred_mult == true_mult
        exact_match = section_match and multiplicity_match

    dist_norm = None
    dist_mm = None
    if true_coords is not None and pred_coords is not None:
        dist_norm = math.hypot(
            pred_coords[0] - true_coords[0], pred_coords[1] - true_coords[1]
        )
        dist_mm = dist_norm * BOARD_RADIUS_MM

    return EventBenchmarkResult(
        event_id=event_id,
        event_type=event_type,
        status=status,
        triangulation_success=triangulation_success,
        stage_name=stage_name,
        has_disagreement=has_disagreement,
        true_multiplicity=true_mult,
        true_section=true_sec,
        true_coords=true_coords,
        pred_multiplicity=pred_mult,
        pred_section=pred_sec,
        pred_coords=pred_coords,
        section_match=section_match,
        multiplicity_match=multiplicity_match,
        exact_match=exact_match,
        distance_error_normalized=dist_norm,
        distance_error_mm=dist_mm,
        execution_time_ms=exec_time_ms,
        cam_dart_detected=cam_dart_detected,
    )


def run_benchmark(
    dataset_dir: str,
    filter_substr: Optional[str] = None,
    include_removals: bool = False,
    logger: Optional[logging.Logger] = None,
) -> BenchmarkSummary:
    """Runs benchmark across all event folders in dataset_dir."""
    if logger is None:
        logger = logging.getLogger("Benchmark")
        logger.setLevel(logging.WARNING)

    subdirs = sorted(os.listdir(dataset_dir))
    results: List[EventBenchmarkResult] = []
    total_start = time.time()

    for sub in subdirs:
        if filter_substr and filter_substr not in sub:
            continue
        ev_path = os.path.join(dataset_dir, sub)
        if not os.path.isdir(ev_path):
            continue

        res = evaluate_event(ev_path, logger)
        if res is not None:
            results.append(res)

    total_time = time.time() - total_start

    # Separate throws vs removals
    throw_results = [r for r in results if r.event_type == "THROW"]
    eval_results = results if include_removals else throw_results

    n_eval = len(eval_results)
    n_triang_succ = sum(1 for r in eval_results if r.triangulation_success)
    n_exact = sum(1 for r in eval_results if r.exact_match)
    n_sec = sum(1 for r in eval_results if r.section_match)
    n_mult = sum(1 for r in eval_results if r.multiplicity_match)

    dist_errors_norm = [
        r.distance_error_normalized
        for r in eval_results
        if r.distance_error_normalized is not None
    ]
    dist_errors_mm = [
        r.distance_error_mm
        for r in eval_results
        if r.distance_error_mm is not None
    ]

    mean_norm = float(np.mean(dist_errors_norm)) if dist_errors_norm else 0.0
    median_norm = float(np.median(dist_errors_norm)) if dist_errors_norm else 0.0
    mean_mm = float(np.mean(dist_errors_mm)) if dist_errors_mm else 0.0
    median_mm = float(np.median(dist_errors_mm)) if dist_errors_mm else 0.0
    max_mm = float(np.max(dist_errors_mm)) if dist_errors_mm else 0.0

    return BenchmarkSummary(
        total_samples=len(results),
        evaluated_throws=len(throw_results),
        removal_events=len(results) - len(throw_results),
        triangulation_successes=n_triang_succ,
        triangulation_success_rate=(n_triang_succ / n_eval * 100.0) if n_eval else 0.0,
        exact_score_matches=n_exact,
        exact_score_accuracy=(n_exact / n_eval * 100.0) if n_eval else 0.0,
        section_matches=n_sec,
        section_accuracy=(n_sec / n_eval * 100.0) if n_eval else 0.0,
        multiplicity_matches=n_mult,
        multiplicity_accuracy=(n_mult / n_eval * 100.0) if n_eval else 0.0,
        mean_distance_error_norm=mean_norm,
        median_distance_error_norm=median_norm,
        mean_distance_error_mm=mean_mm,
        median_distance_error_mm=median_mm,
        max_distance_error_mm=max_mm,
        total_execution_time_s=total_time,
        results=results,
    )


def print_summary_table(summary: BenchmarkSummary, verbose: bool = False):
    """Prints a structured summary table to console."""
    sep = "=" * 80
    print(sep)
    print(" TREBLE COMPUTER VISION BENCHMARK REPORT ")
    print(sep)
    print(f"Total dataset samples : {summary.total_samples}")
    print(f"Evaluated dart throws : {summary.evaluated_throws}")
    print(f"Dart removal events   : {summary.removal_events}")
    print(f"Total benchmark time  : {summary.total_execution_time_s:.2f} s")
    print("-" * 80)
    print("PERFORMANCE METRICS:")
    print(
        f"  Triangulation Success Rate : {summary.triangulation_success_rate:6.2f}% "
        f"({summary.triangulation_successes}/{summary.evaluated_throws})"
    )
    print(
        f"  Exact Score Accuracy       : {summary.exact_score_accuracy:6.2f}% "
        f"({summary.exact_score_matches}/{summary.evaluated_throws})"
    )
    print(
        f"  Section Match Accuracy     : {summary.section_accuracy:6.2f}% "
        f"({summary.section_matches}/{summary.evaluated_throws})"
    )
    print(
        f"  Multiplicity Match Accuracy: {summary.multiplicity_accuracy:6.2f}% "
        f"({summary.multiplicity_matches}/{summary.evaluated_throws})"
    )
    print("-" * 80)
    print("BOARD COORDINATE ERROR (against ground truth):")
    print(f"  Mean Euclidean Error   : {summary.mean_distance_error_mm:6.2f} mm  (norm: {summary.mean_distance_error_norm:.4f})")
    print(f"  Median Euclidean Error : {summary.median_distance_error_mm:6.2f} mm  (norm: {summary.median_distance_error_norm:.4f})")
    print(f"  Max Euclidean Error    : {summary.max_distance_error_mm:6.2f} mm")
    print(sep)

    print("\nPER-EVENT BREAKDOWN:")
    header = (
        f"{'Event ID':<26} | {'True Score':<14} | {'Pred Score':<14} | "
        f"{'Err (mm)':<8} | {'Triang':<6} | {'Match'}"
    )
    print(header)
    print("-" * len(header))

    for r in summary.results:
        true_s = f"{r.true_multiplicity or ''} {r.true_section or ''}".strip()
        if not true_s:
            true_s = r.status
        pred_s = f"{r.pred_multiplicity or ''} {r.pred_section or ''}".strip()
        if not pred_s:
            pred_s = "MISS/NONE"
        err_str = f"{r.distance_error_mm:.1f}" if r.distance_error_mm is not None else "-"
        tri_str = "OK" if r.triangulation_success else "FAIL"
        match_str = "✓" if r.exact_match else "✗"
        print(
            f"{r.event_id:<26} | {true_s:<14} | {pred_s:<14} | "
            f"{err_str:>8} | {tri_str:^6} | {match_str:^5}"
        )
        if verbose and not r.exact_match:
            print(
                f"   └─ True: {r.true_coords} Pred: {r.pred_coords} "
                f"Cams: {r.cam_dart_detected} Stage: {r.stage_name}"
            )
    print(sep)


def export_markdown_report(summary: BenchmarkSummary, path: str):
    """Exports benchmark results to a formatted Markdown file."""
    lines = [
        "# Treble CV Benchmark Report\n",
        f"- **Date**: {time.strftime('%Y-%m-%d %H:%M:%S')}",
        f"- **Total Dataset Samples**: {summary.total_samples}",
        f"- **Evaluated Dart Throws**: {summary.evaluated_throws}",
        f"- **Removal Events**: {summary.removal_events}",
        f"- **Execution Time**: {summary.total_execution_time_s:.2f} s\n",
        "## Summary Metrics\n",
        "| Metric | Value |",
        "| :--- | :--- |",
        f"| **Triangulation Success Rate** | **{summary.triangulation_success_rate:.2f}%** ({summary.triangulation_successes}/{summary.evaluated_throws}) |",
        f"| **Exact Score Accuracy (Mult + Sec)** | **{summary.exact_score_accuracy:.2f}%** ({summary.exact_score_matches}/{summary.evaluated_throws}) |",
        f"| **Section Match Rate** | {summary.section_accuracy:.2f}% ({summary.section_matches}/{summary.evaluated_throws}) |",
        f"| **Multiplicity Match Rate** | {summary.multiplicity_accuracy:.2f}% ({summary.multiplicity_matches}/{summary.evaluated_throws}) |",
        f"| **Mean Euclidean Error** | {summary.mean_distance_error_mm:.2f} mm |",
        f"| **Median Euclidean Error** | {summary.median_distance_error_mm:.2f} mm |",
        f"| **Max Euclidean Error** | {summary.max_distance_error_mm:.2f} mm |\n",
        "## Detailed Results\n",
        "| Event ID | Type | Ground Truth | Detected Score | Error (mm) | Triangulation | Match |",
        "| :--- | :---: | :--- | :--- | :---: | :---: | :---: |",
    ]

    for r in summary.results:
        true_s = f"{r.true_multiplicity or ''} {r.true_section or ''}".strip() or r.status
        pred_s = f"{r.pred_multiplicity or ''} {r.pred_section or ''}".strip() or "MISS/NONE"
        err_str = f"{r.distance_error_mm:.2f}" if r.distance_error_mm is not None else "-"
        tri_str = "OK" if r.triangulation_success else "FAIL"
        match_str = "PASSED" if r.exact_match else "FAILED"
        lines.append(
            f"| `{r.event_id}` | {r.event_type} | {true_s} | {pred_s} | {err_str} | {tri_str} | {match_str} |"
        )

    with open(path, "w") as f:
        f.write("\n".join(lines) + "\n")


def json_serialize_fallback(o: Any) -> Any:
    if isinstance(o, (np.bool_, np.bool)):
        return bool(o)
    if isinstance(o, (np.integer, np.int64, np.int32)):
        return int(o)
    if isinstance(o, (np.floating, np.float64, np.float32)):
        return float(o)
    if isinstance(o, np.ndarray):
        return o.tolist()
    return str(o)


def main():
    parser = argparse.ArgumentParser(description="Treble Benchmark Harness")
    parser.add_argument(
        "--dataset",
        type=str,
        default="dataset",
        help="Path to dataset directory containing event folders",
    )
    parser.add_argument(
        "--filter",
        type=str,
        default=None,
        help="Optional filter substring to run on a subset of events",
    )
    parser.add_argument(
        "--include-removals",
        action="store_true",
        help="Include dart removal events in accuracy computation",
    )
    parser.add_argument(
        "--output-json",
        type=str,
        default=None,
        help="Path to export benchmark results as JSON",
    )
    parser.add_argument(
        "--output-md",
        type=str,
        default=None,
        help="Path to export benchmark results as Markdown",
    )
    parser.add_argument(
        "-v", "--verbose",
        action="store_true",
        help="Enable verbose output",
    )

    args = parser.parse_args()

    log_level = logging.DEBUG if args.verbose else logging.WARNING
    logging.basicConfig(level=log_level, format="%(levelname)s: %(message)s")
    logger = logging.getLogger("Benchmark")

    if not os.path.isdir(args.dataset):
        print(f"Error: Dataset directory '{args.dataset}' does not exist.")
        sys.exit(1)

    summary = run_benchmark(
        dataset_dir=args.dataset,
        filter_substr=args.filter,
        include_removals=args.include_removals,
        logger=logger,
    )

    print_summary_table(summary, verbose=args.verbose)

    if args.output_json:
        with open(args.output_json, "w") as f:
            json.dump(asdict(summary), f, indent=2, default=json_serialize_fallback)
        print(f"Exported JSON report to {args.output_json}")

    if args.output_md:
        export_markdown_report(summary, args.output_md)
        print(f"Exported Markdown report to {args.output_md}")


if __name__ == "__main__":
    main()
