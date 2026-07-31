# SPEC: Robust Dart Detection & Line Finding Architecture

**Triage Label:** `ready-for-agent`

## Problem Statement

When throwing darts, motion pixel point clouds derived from frame difference thresholding (`frame_delta`) often include non-shaft artifacts such as board shadows, flight width flares, reflections, and ambient movement. Currently, single-camera dart detection relies solely on unweighted, standard Principal Component Analysis (`PCA(n_components=1)`), which minimizes squared orthogonal distances. A small cluster of shadow or flight flare pixels heavily skews the principal axis direction, resulting in inaccurate 2D line angles.

Furthermore, multi-camera 3D triangulation uses unweighted SVD across all reporting cameras. If one camera's view is corrupted by shadows or glare, or if only a single camera sees motion, the 3D line intersection fails or yields incorrect dartboard scoring coordinates.

## Solution

We introduce a pluggable 2D line-finder strategy architecture along with robust multi-camera 3D triangulation:

1. **Pluggable 2D Line Finder Strategies**:
   - `BaselinePcaLineFinder`: Legacy standard PCA implementation retained for regression testing.
   - `RansacLineFinder`: Iterative 2D RANSAC line estimator that identifies line candidates based on inlier pixel counts within distance tolerance $\epsilon$, making it immune to shadow and flight outliers.
   - `ContourPcaLineFinder`: Filters binary motion blobs to extract the primary elongated contour (using connected components / distance transforms) before performing PCA.
   - `EnsembleLineFinder`: Runs multiple line-finder strategies concurrently, evaluates their angular and centroid agreement, selects the winning candidate by inlier ratio, and logs agreement/disagreement telemetry.

2. **Fault-Tolerant Multi-Camera 3D Triangulation**:
   - Enforces a minimum requirement of 2 valid camera views for 3D triangulation.
   - Measures reprojection error for each camera ray against the calculated 3D line.
   - Automatically drops outlier camera views whose reprojection error exceeds `TRIANGULATION_MAX_REPROJECTION_ERROR_PX` and re-triangulates using remaining views.

3. **Centralized Configuration**:
   - All algorithm thresholds (`RANSAC_DISTANCE_THRESHOLD_PX`, `RANSAC_MIN_INLIER_RATIO`, `RANSAC_MAX_ITERATIONS`, `TRIANGULATION_MAX_REPROJECTION_ERROR_PX`, `LINE_FINDER_STRATEGY`) are stored in `service/settings.py` with environment variable overrides.

## User Stories

1. As a dart player, I want accurate 2D dart line finding even when shadows or flight flares appear in camera frames, so that my throw is scored correctly.
2. As a system administrator, I want to select the line-finding algorithm (`ransac`, `contour_pca`, `pca`, or `ensemble`) via environment variables, so that I can configure the system for different lighting conditions.
3. As a developer, I want an `EnsembleLineFinder` mode that benchmarks RANSAC against Contour PCA on every frame, so that I can analyze algorithm agreement and log disagreement events.
4. As a developer, I want to receive an `inlier_ratio` metric for every detected 2D Line Candidate, so that I can measure the confidence of the 2D line detection.
5. As a system operator, I want multi-camera 3D triangulation to require at least two camera views, so that single-camera false positives are not processed as 3D dart hits.
6. As a dart player, I want multi-camera triangulation to automatically reject an outlier camera view affected by glare or shadow, so that a single bad camera angle does not spoil an otherwise accurate score.
7. As a web interface user, I want debug events to include line candidate confidence scores and strategy disagreement indicators, so that I can visualize algorithm performance in `DebugFrameViewer.vue`.
8. As a test engineer, I want isolated unit tests for `RansacLineFinder` using synthetic noisy point clouds, so that line finding can be verified without hardware dependencies.
9. As a developer, I want baseline PCA preserved as an option, so that I can run side-by-side performance regression benchmarks.

## Implementation Decisions

- **Domain Model Vocabulary**:
  - `Line Candidate`: 2D line segment representing a detected dart in image space.
  - `Line Finder Strategy`: Algorithm used to extract a 2D line candidate from a pixel motion cloud.
  - `Inlier Ratio`: Fraction of motion pixels within pixel distance tolerance $\epsilon$ of the estimated line.
  - `Triangulated Dart`: 3D ray intersection across calibrated camera views.

- **Module Structure**:
  - `service/line_finder.py`: Implements `LineFinderStrategy` abstract base class and concrete classes (`BaselinePcaLineFinder`, `RansacLineFinder`, `ContourPcaLineFinder`, `EnsembleLineFinder`).
  - `service/settings.py`: Contains configurable constants with environment defaults:
    - `LINE_FINDER_STRATEGY` (default: `"ensemble"`)
    - `RANSAC_DISTANCE_THRESHOLD_PX` (default: `3.0`)
    - `RANSAC_MIN_INLIER_RATIO` (default: `0.35`)
    - `RANSAC_MAX_ITERATIONS` (default: `100`)
    - `TRIANGULATION_MAX_REPROJECTION_ERROR_PX` (default: `12.0`)
  - `service/utils/geometry.py`: Enhanced `compute_3d_line_robust(lines)` with reprojection distance calculation and iterative outlier camera removal.
  - `service/board_manager.py`: Integrates `LineFinderStrategy` into `detect_dart()` and uses `compute_3d_line_robust()` in `compute_dart()`.

- **Ensemble Agreement Rules**:
  - Candidates agree if angular difference $< 10.0^\circ$ and centroid distance $< 15.0\text{px}$.
  - Agreement yields high confidence score (`0.9 + 0.1 * inlier_ratio`).
  - Disagreement selects higher inlier ratio candidate (if $\ge 0.35$) with reduced confidence score (`inlier_ratio * 0.7`) and publishes a `line_finder_disagreement` event in `CvDebugEvent`.

- **Multi-Camera Triangulation Rules**:
  - Requires `len(lines) >= 2`.
  - Computes 3D line candidate, measures reprojection error per camera.
  - If $\max(\text{reprojection\_error}) > \text{TRIANGULATION\_MAX\_REPROJECTION\_ERROR\_PX}$, drops the worst camera view and re-solves.

## Testing Decisions

- **Testing Philosophy**:
  - Tests verify external behavior (line angle accuracy, outlier resistance, reprojection filtering) rather than internal iterations.
- **Seam 1 (`LineFinderStrategy` Unit Seam)**:
  - Feed synthetic 2D motion delta masks (synthetic lines + uniform/clustered shadow noise) into `RansacLineFinder`, `ContourPcaLineFinder`, and `EnsembleLineFinder`.
  - Assert angular error $\le 2.0^\circ$ under up to 60% shadow noise ratio.
- **Seam 2 (`compute_3d_line_robust` Integration Seam)**:
  - Test 3D triangulation with 1 camera (assert returns `None`), 2 matching cameras (assert exact 3D line), and 3 cameras with 1 corrupted camera (assert outlier camera rejected and correct 3D point calculated).

## Out of Scope

- Modifying camera hardware driver acquisition loops or gRPC transport protocol definitions (`service.proto` remains untouched).
- Machine-learning based deep neural network dart detection models (YOLO/CNNs).
- Altering the physical dartboard coordinate scoring math in `coords_to_score()`.

## Further Notes

- All python tests and code modifications must execute cleanly within the Nix environment (`nix-shell --run "python3 -m unittest discover service"`).
