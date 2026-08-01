# Implementation Plan: Robust Dart Line & Tip Finding with gRPC Debug Overlays

## Problem Statement
When throwing darts, motion pixel point clouds derived from frame difference thresholding (`frame_delta`) include flight flares, shadows, and asymmetric dart shapes (as shown in `bad_example.png`). Standard Principal Component Analysis (`PCA(n_components=1)`) minimizes squared orthogonal distances across all motion pixels, causing wide/asymmetric flights to pull the principal line axis away from the true central shaft and missing the exact dart tip.

## Objective
Implement two new line finding algorithms (**Skeleton PCA** and **Tip-First Multi-Stage Finder**) alongside existing RANSAC and Baseline PCA strategies. Update `service.proto` to stream all candidate lines to the client, and update `DebugFrameViewer.vue` (`CvDebug.vue`) with distinct color overlays for each candidate line.

---

## Architecture & Algorithm Design

### 1. New Line Finder Strategies (`service/line_finder.py`)

1. **`SkeletonPcaLineFinder` (Idea 2)**:
   - Uses distance transform (`cv2.distanceTransform`) or morphological skeletonization on the thresholded motion binary mask to reduce the 2D dart shape to its 1D ridge/spine.
   - Fits PCA component across the skeletonized ridge points, removing flight width skew.
   - Computes candidate endpoints `p1` (flight end) and `p2` (tip end), plus confidence / inlier ratio.

2. **`TipFirstLineFinder` (Idea 3)**:
   - Identifies the candidate tip region first by locating the point in the thresholded motion blob nearest to the dartboard center / furthest along the entry direction.
   - Extracts a localized Region of Interest (ROI) around the thin tip & shaft area, fitting the direction vector strictly on the narrow shaft segment before flight flaring occurs.
   - Extrapolates the line back through the flight area to define `p1` and `p2`.

3. **`EnsembleLineFinder` (Updated)**:
   - Executes `TipFirstLineFinder`, `SkeletonPcaLineFinder`, `RansacLineFinder`, and `BaselinePcaLineFinder` in parallel on each frame.
   - Collects all candidate lines into `details["candidate_lines"]`.
   - **Ensemble Decision Logic**:
     - Evaluates agreement between `TipFirstLineFinder` and `SkeletonPcaLineFinder` ($\Delta\theta < 5^\circ$, tip distance $< 10\text{px}$).
     - If they agree: selects `TipFirstLineFinder` line as the winner with high confidence ($\ge 0.95$).
     - If they disagree: selects the candidate with the highest overall confidence / inlier ratio score and sets `disagreement = True`.

---

## Schema & Communication (`service/service.proto`)

1. **Protobuf Update**:
   - Add `message NamedLine`:
     ```protobuf
     message NamedLine {
       string strategy_name = 1;
       Line line = 2;
       float confidence = 3;
       Coordinate tip_point = 4;
     }
     ```
   - Update `CameraDebugData`:
     ```protobuf
     message CameraDebugData {
       ...
       repeated NamedLine candidate_lines = 10;
     }
     ```

2. **Protobuf Code Generation**:
   - Python: Re-generate `service_pb2.py` and `service_pb2_grpc.py` using nix (`nix-shell --run "python -m grpc_tools.protoc -I. --python_out=. --grpc_python_out=. service/service.proto"`).
   - TypeScript: Run `npm run proto` in `web/` directory to re-generate TS interfaces in `web/src/proto/`.

---

## Backend Integration (`service/board_manager.py`)

- In `BoardManager.detect_dart()` / `get_camera_debug_data()`, convert line candidates from `LineCandidateResult.details["candidate_lines"]` into `service_pb2.NamedLine` instances and attach them to `CameraDebugData.candidate_lines`.

---

## Web UI Overlay (`web/src/components/DebugFrameViewer.vue`)

- Update `DebugFrameCard` in `DebugFrameViewer.vue`:
  - Render each `candidate_line` using distinct color coding:
    - **Tip-First**: Magenta (`#ec4899`)
    - **Skeleton PCA**: Cyan (`#06b6d4`)
    - **RANSAC**: Lime / Green (`#84cc16`)
    - **Baseline PCA**: Red (`#f43f5e`)
  - Render individual tip markers (`tip_point`) for each candidate algorithm.
  - Add individual toggle checkboxes in the overlay control bar for candidate strategies so users can toggle specific lines on/off.

---

## Verification & Testing Strategy

1. **Unit Tests (`service/test_line_finder.py`)**:
   - Test `SkeletonPcaLineFinder` on synthetic asymmetric dart masks (wide flight flare + thin shaft).
   - Test `TipFirstLineFinder` on asymmetric dart masks.
   - Test `EnsembleLineFinder` agreement & fallback logic.
   - Run tests via `nix-shell --run "python3 -m unittest discover service"`.

2. **Frontend Build & Lint Verification**:
   - Clean up build artifacts per project rules: `rm -rf web/{dist,node_modules}`.
   - Verify TypeScript compilation via `npm run build` in `web`.

3. **Git Commit Message**:
   - Suggest structured commit message upon completion.
