# Implementation Plan: Board ROI Masking for Camera Input

## Problem Statement
Background motion outside the active dartboard area (such as room lighting changes, spectator movement, or reflections) triggers false positive motion events (`changed_pixels > MIN_PIXEL_CHANGE`) and introduces noise into 2D dart line candidate fitting.

## Objective
Implement a 2D binary spatial mask (**Board ROI Mask**) generated from each camera's calibrated corner points (`camera_config.corners`). The mask is expanded by a configurable buffer distance using morphological dilation, cached on `DartCamera`, and applied directly to frame inputs in `DartCamera.detect_motion()` before passing them to `ImageAnalyzer.analyze()`.

---

## 1. Architecture & Design Decisions

### 1. Mask Boundary Construction
- Extract 2D image coordinates `(x, y)` from `camera_config.corners`.
- If fewer than 3 corners are defined, return `None` (full-frame processing fallback).
- Compute the 2D convex hull of corner points using `cv2.convexHull()`.
- Render the convex hull as a solid white polygon (`255`) on a black background (`0`) of shape `(CAMERA_HEIGHT, CAMERA_WIDTH)` using `cv2.fillPoly()`.

### 2. Buffer Expansion (`TREBLE_MASK_BUFFER_PX`)
- Add environment setting in `service/settings.py`:
  ```python
  TREBLE_MASK_BUFFER_PX = int(os.environ.get("TREBLE_MASK_BUFFER_PX", 40))
  ```
- Expand the drawn polygon mask using morphological dilation (`cv2.dilate`) with an elliptical structuring element (`cv2.MORPH_ELLIPSE`) of size `(2 * buffer_px + 1, 2 * buffer_px + 1)`.

### 3. Caching & Lifecycle on `DartCamera`
- Maintain `self.roi_mask` attribute on `DartCamera`.
- Compute/update `self.roi_mask` during `DartCamera.__init__()` when `self.camera_config` is loaded, and update it inside `DartCamera.configure()` whenever new calibration corners are saved.

### 4. Frame Masking Integration
- In `DartCamera.detect_motion()`, if `self.roi_mask` is present:
  - Apply `masked_current = cv2.bitwise_and(current_frame, current_frame, mask=self.roi_mask)`
  - Apply `masked_before = cv2.bitwise_and(before_frame, before_frame, mask=self.roi_mask)`
- Pass `current_frame=masked_current` and `before_frame=masked_before` into `ImageAnalyzer.analyze()`.
- `ImageAnalyzer` remains completely stateless with no signature changes.

---

## 2. Detailed Implementation Steps

### Phase 1: Settings & Mask Construction Helper
- [ ] **`service/settings.py`**: Add `TREBLE_MASK_BUFFER_PX = int(os.environ.get("TREBLE_MASK_BUFFER_PX", 40))`.
- [ ] **`service/board_camera.py`**: Add helper method `_update_roi_mask()`:
  - Reads `self.camera_config.corners`.
  - Checks if `len(corners) >= 3`.
  - Builds and dilates binary mask `(h, w)` with `uint8` dtype (255 inside board + buffer, 0 outside).
  - Assigns to `self.roi_mask`.

### Phase 2: `DartCamera` Lifecycle Integration
- [ ] **`DartCamera.__init__()`**: Call `self._update_roi_mask()` after `self.camera_config` is parsed.
- [ ] **`DartCamera.configure()`**: Call `self._update_roi_mask()` after updating `self.camera_config`.
- [ ] **`DartCamera.detect_motion()`**:
  - Mask `current_frame` and `before_frame` with `self.roi_mask` using `cv2.bitwise_and()` before calling `ImageAnalyzer.analyze()`.

### Phase 3: Unit & Integration Tests
- [ ] **`service/test_board_roi_mask.py`**:
  - Test convex hull calculation with 4 corner points.
  - Test buffer dilation expands the ROI boundary.
  - Test fallback to `None` when corners `< 3`.
  - Verify background motion outside the ROI mask is ignored while motion inside is detected.

---

## 3. Verification Plan

### Automated Tests
Run python tests using nix:
```bash
nix-shell --run "pytest service/test_board_roi_mask.py"
```

### Empirical Verification
- Feed input frames containing synthetic motion outside the board corners: verify `changed_pixels == 0`.
- Feed input frames with motion inside the board corners: verify motion and lines are detected normally.
