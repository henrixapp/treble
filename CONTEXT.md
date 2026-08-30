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

### Board ROI Mask
A 2D binary spatial mask generated from a camera's calibrated corner points (convex hull / polygon) expanded by a buffer distance, used to isolate the active dartboard area and ignore background motion or artifacts outside the board.


