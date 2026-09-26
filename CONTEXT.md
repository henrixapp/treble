# Context: Treble Computer Vision & Line Detection

## Glossary

### Line Candidate
A 2D line segment in camera image coordinates estimated from frame difference pixel motion, representing the orientation and extent of a detected thrown dart.

### Line Finder Strategy
An algorithm (such as PCA, RANSAC, or Contour-Filtered PCA) used to extract a 2D Line Candidate from a motion pixel point cloud.

### Inlier Ratio
The proportion of motion pixels that fall within a defined spatial tolerance threshold of the estimated 2D Line Candidate.

### Triangulated Dart
A 3D ray intersection computed from matching 2D Line Candidates across multiple calibrated camera views.

### Dart Camera
A calibrated video capture device focused on a dartboard area, responsible for acquiring synchronized frames, computing frame deltas, and extracting 2D line candidates.

### Camera Analysis Data
The canonical data record produced from analyzing a single camera's frame difference, containing motion metrics, detected 2D dart line, candidate lines, projected wire lines, and associated debug images.
_Avoid_: CameraDebugData

### CV Debug Event
The canonical timeline event capturing the overall vision pipeline state at a specific stage (such as motion detection, dart detection, or triangulation), containing board triangulation results, dart score, and per-camera Camera Analysis Data records.
_Avoid_: DartAnalysisEvent

### Debug Ring Buffer
An in-memory circular storage buffer holding recent intermediate computer vision artifacts (delta frames, threshold masks) in RAM for live visualization and inspection.
_Avoid_: Temporary debug store, disk debug dump

### Dataset Store
A permanent storage repository where raw input frames (before and current frames) and annotated vision events are saved for offline dataset generation and algorithmic evaluation.
_Avoid_: Dataset dump, permanent debug dir



### Board Wire Model
The canonical 3D geometric coordinates representing the 20 radial segment wires and board boundary, used for camera projection overlays and ROI mask computation.
_Avoid_: Projected wire points, manual sector rays

### Board ROI Mask
A 2D binary spatial mask generated from a camera's calibrated corner points (convex hull / polygon) expanded by a buffer distance, used to isolate the active dartboard area and ignore background motion or artifacts outside the board.

### Camera Worker
A dedicated background thread assigned to a single Dart Camera, responsible for non-blocking V4L2 frame acquisition and lightweight motion tracking.

### Camera Factory
A callable functional interface responsible for instantiating a Dart Camera from a device specification or slot identifier.
_Avoid_: Camera builder, camera provider class

### Continuous Motion Tracking
The high-frequency camera worker phase that evaluates frame differences and pixel counts to detect throw activity without performing line fitting or debug image disk persistence.
_Avoid_: Idle loop, polling loop

### Dart Detection Phase
The triggered computer vision stage executed after motion settles, where line finder strategies fit 2D line candidates and debug artifacts are populated for triangulation.
_Avoid_: Heavy pass, line detection stage

### System Status
The canonical operational state of the vision pipeline broadcast to clients, detailing current activity (Idle, Continuous Motion Tracking, Dart Detection Phase, Calibration, Overmotion, Error) and per-camera health metrics.
_Avoid_: Board state, Server status, Device status

