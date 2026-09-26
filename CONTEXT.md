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
A short-lived storage buffer for intermediate computer vision artifacts (delta frames, threshold masks) used for live visualization and inspection.
_Avoid_: Temporary debug store

### Dataset Store
A permanent storage repository where raw input frames (before and current frames) and annotated vision events are saved for offline dataset generation and algorithmic evaluation.
_Avoid_: Dataset dump, permanent debug dir



### Board Wire Model
The canonical 3D geometric coordinates representing the 20 radial segment wires and board boundary, used for camera projection overlays and ROI mask computation.
_Avoid_: Projected wire points, manual sector rays

### Board ROI Mask
A 2D binary spatial mask generated from a camera's calibrated corner points (convex hull / polygon) expanded by a buffer distance, used to isolate the active dartboard area and ignore background motion or artifacts outside the board.

