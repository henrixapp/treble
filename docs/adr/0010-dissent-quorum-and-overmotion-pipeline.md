# Dissent-Based Camera Quorum, Dynamic Overmotion, and Tiered Pipeline Optimization

## Context & Decision
Treble previously relied on a fixed `CONSENSUS_THRESHOLD` of `2` cameras, a blind `3.0s` `OVERMOTION_TIME` sleep for **Dart Retrieval**, unused `Board ROI Mask` helpers, and unoptimized full-frame CPU passes on `1280x720` images. To support 3-camera rigs without losing fault tolerance on 4-camera rigs, prevent reference-frame contamination during hand occlusion, distinguish failed throws from Dart Retrieval, and stay within Raspberry Pi CPU budgets, we decided to:
1. Replace `CONSENSUS_THRESHOLD` with a **Dissent Budget** (`MAX_DISSENT = 1`), requiring `max(2, active_cameras - MAX_DISSENT)` **Active Cameras** for both motion triggering and triangulation reporting, while keeping `compute_3d_line_robust` at `>= 2` geometric inliers and rejecting 2-camera pairs above `TRIANGULATION_MAX_REPROJECTION_ERROR_PX`.
2. Remove the **Board ROI Mask** and keep full-frame analysis so hands approaching the board and flights extending beyond the double wire are never clipped.
3. Replace fixed-duration overmotion sleeps with dynamic frame-to-frame settle-exit recovery, trigger `OVERMOTION_DETECTED` on either `>= 1` camera exceeding `MAX_PERCENT_CHANGE` or `>= 2` cameras failing hand-like geometry checks, and introduce `SystemStatus.TRIANGULATION_FAILED = 7` (with a non-blocking hold and camera reset) for genuine non-hand triangulation failures.
4. Downscale **Continuous Motion Tracking** (`640x360`), isolate **Dart Detection Phase** morphology to padded dart ROIs, make `EnsembleLineFinder` conditional fallback-only, and skip debug JPEG encoding when no `cv_debug` subscribers exist.

## Status
Accepted

## Considered Options
- **Fixed `CONSENSUS_THRESHOLD` & Board ROI Masking**: Rejected because a static threshold of `2` does not scale between 3- and 4-camera setups, and masking risks clipping angled flights or delaying hand detection.
- **Unconditional `OVERMOTION_DETECTED` on all triangulation failures**: Rejected because Flutter clients interpret `OVERMOTION_DETECTED` as **Dart Retrieval** (`Auto-Commit`), which would prematurely commit active turns during Remote Matches.

## Consequences
- 3-camera rigs tolerate 1 occluded/missing camera (`required = 2`), while 4-camera rigs require `3` active cameras unless one disconnects.
- Failed dart throws report `TRIANGULATION_FAILED` instead of silently falsifying **Dart Retrieval** or leaving stale motion in the reference frame.
- Dataset staging no longer runs `EnsembleLineFinder` or debug JPEG encoding when `DartLineDetector` succeeds cleanly without active `cv_debug` subscribers.
