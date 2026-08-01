# Implementation Plan: Camera Calibration UI Improvements

## Overview
This document outlines the step-by-step implementation plan for enhancing the Camera Calibration UI in [CameraCalibrator.vue](file:///home/henrik/dev/cv/treble/web/src/components/CameraCalibrator.vue). The goal is to provide an intuitive, high-precision calibration experience while preserving original image aspect ratios and providing power-user tools like interactive zoom, pan, floating magnifier, keyboard nudging, and polygon wireframe visual aids.

---

## Architectural & Design Decisions

| Feature Area | Decision Summary |
| :--- | :--- |
| **Aspect Ratio & Coordinates** | Canvas pixel dimensions match the loaded image's natural dimensions ($W \times H$). CSS container enforces aspect ratio preservation. All corner point coordinates are stored and manipulated in native image pixel space. |
| **Pan & Zoom Engine** | Continuous mouse wheel zoom (centered on cursor) combined with Middle-Click / Space+Drag / Pan Mode toggle. Quick preset controls: `Fit to Screen`, `100%`, `200%`, `400%`. |
| **Magnifier Loupe** | Floating circular loupe following the mouse cursor on hover or drag with configurable magnification (2.5x – 4x) and high-contrast precision crosshair. |
| **Marker Interaction & Nudging** | Direct drag-and-drop of markers on canvas. Focused corner points can be nudged with pixel precision using Keyboard Arrow Keys (`1px` default, `10px` with `Shift`). |
| **Workflow & Polygon Wireframe** | Auto-advancing active corner selection upon setting a point. Rendering connecting wireframe polygon lines between ordered calibration reference points. |

---

## Step-by-Step Implementation Steps

### Step 1: Dynamic Image Loading & Aspect Ratio Preservation
- Modify [CameraCalibrator.vue](file:///home/henrik/dev/cv/treble/web/src/components/CameraCalibrator.vue) `loadCameraData`:
  - Dynamically load `Image()` object from base64 data URL.
  - Set `<canvas>` element's internal `width` and `height` attributes to `img.naturalWidth` and `img.naturalHeight` (e.g., 1920x1080, 1280x720).
  - Wrap canvas in a responsive CSS container (`aspect-ratio: auto` or CSS object-fit styled container) to ensure no visual stretching occurs regardless of window size.

### Step 2: Pan & Zoom Transformation Layer
- Introduce reactive zoom state (`scale`, `offsetX`, `offsetY`, `isPanning`).
- Add canvas matrix transformation (`ctx.transform(...)` or `ctx.scale(...)` / `ctx.translate(...)`):
  - Convert viewport mouse events `(clientX, clientY)` to world/image pixel coordinates `(imgX, imgY)`.
  - Handle `wheel` event for smooth zoom relative to cursor position.
  - Support middle-mouse drag, `Space` key held + drag, or Pan mode toggle button.
  - Add toolbar with quick zoom presets (`Fit`, `100%`, `200%`, `400%`).

### Step 3: Interactive Draggable Markers & Keyboard Nudging
- Implement pointer hit-testing for existing corner markers on canvas (`hitRadius` scaled by current zoom level).
- Enable dragging markers directly on canvas using `pointerdown`, `pointermove`, and `pointerup`.
- Listen for keyboard navigation (`ArrowUp`, `ArrowDown`, `ArrowLeft`, `ArrowRight`):
  - Arrow key: move active corner `(x, y)` by `±1px`.
  - `Shift` + Arrow key: move active corner `(x, y)` by `±10px`.
- Add numeric input fields `(X, Y)` in the sidebar list items for manual precision editing.

### Step 4: Floating Magnifier Loupe Layer
- Render floating circular magnifier loupe on top of canvas when hovering or dragging.
- Sample 32x32 to 64x64 pixel region around current cursor position from offscreen image buffer.
- Draw magnified circular view with:
  - Concentric border and backdrop blur / shadow.
  - High-contrast precision crosshair target.
  - Coordinate badge displaying exact sub-pixel/pixel `(X, Y)`.

### Step 5: Polygon Wireframe Overlay & Auto-Advance Workflow
- Connect corner markers in sequential order (`outside1to20` $\rightarrow$ `outside20to5` $\rightarrow$ ...) with a semi-transparent cyan wireframe line (`ctx.lineTo()`).
- Fill calibration perimeter with subtle color wash (`rgba(0, 242, 254, 0.08)`).
- When clicking to place a point, auto-advance `activeCorner` to the next unplaced or subsequent corner in `CORNER_NAMES`.

### Step 6: Visual Polish & Sidebar UI Enhancements
- Modernize control toolbar above canvas: Zoom levels, Pan toggle, Reset view button, Magnifier zoom factor selector.
- Highlight active corner card in the sidebar with glowing border, step counter (`X / 20`), and status badges.
- Ensure full keyboard accessibility and touch device safety.

---

## Verification & Testing Plan

1. **Aspect Ratio Verification**:
   - Test loading camera feeds of different resolutions (e.g., 4:3, 16:9). Confirm zero image distortion or stretching.
2. **Coordinate Precision Test**:
   - Click/drag points at various zoom levels (50%, 100%, 400%). Verify saved coordinates match exact image pixel positions.
3. **Nudging Test**:
   - Use arrow keys to adjust selected corner point coordinates. Confirm `1px` and `10px` increments update state and backend payload accurately.
4. **Magnifier & Dragging Test**:
   - Verify smooth 60fps tracking of magnifier loupe while moving mouse over high-contrast features.
5. **Build & Type Checking**:
   - Run `npm run build` or `vue-tsc --noEmit` in `web/` directory to ensure zero build or TypeScript errors.
