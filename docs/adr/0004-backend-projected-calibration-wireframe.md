# Backend-Projected Calibration Wireframe

## Context & Decision
The camera calibrator interface previously drew an unprojected 20-gon straight line polygon connecting adjacent calibration points. The user requested an ellipsoid boundary, lines connecting opposite endpoints, and explicit markings for the treble inner and outer rings. Client-side geometric approximations (such as 2D ellipse fitting or planar homography) diverge from the backend's real camera intrinsics, distortion coefficients, and 3D wire model used during live dart tracking. We decided to introduce a dedicated `GetCalibrationWireframe` endpoint in `service.proto` that computes the `Projected Calibration Wireframe` directly on the backend via OpenCV `solvePnP` / camera calibration and `projectPoints`, returning sampled 2D ring loops and radial lines with exact backend fidelity.

## Status
Accepted

## Considered Options
- **Client-Side 2D Ellipse Fitting**: Fitting an algebraic 2D ellipse directly in Javascript to the placed points. Rejected because uniform radial scaling fails to capture perspective foreshortening (concentric circles project to non-concentric conics under tilt) and completely ignores camera lens distortion.
- **Client-Side Planar Homography**: Calculating a 3x3 homography in the frontend. Rejected because it duplicates geometric wire constants from Python and cannot model radial/tangential lens distortion parameters.
- **Backend-Projected Calibration Wireframe via `GetCalibrationWireframe` RPC**: Accepted because it reuses the canonical 3D `Board Wire Model` and OpenCV projection pipeline (`cv2.projectPoints`), ensuring 100% parity between calibration preview and backend scoring/tracking.

## Consequences
- The calibration UI reflects the exact 3D-to-2D projection and distortion model used by the computer vision detection pipeline.
- The UI gracefully falls back to straight connection lines until sufficient corners (>= 6) are placed to solve the camera pose.
- Interactive dragging and nudging triggers debounced (150ms) RPC requests to keep UI interaction smooth without overloading the backend service.
