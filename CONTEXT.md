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

### Projected Calibration Wireframe
The 2D camera-projected geometric wireframe computed by the backend from candidate or saved corner points (via camera calibration / solvePnP and 3D wire model projection), comprising the radial spoke lines connecting opposite endpoints, the outer double boundary ellipse, and the treble inner and treble outer rings.
_Avoid_: Client-side ellipse approximation, 2D fitted web, Ellipsoid wireframe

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

## Dart Game & Scoring Domain

### Turn
A sequence of up to three throws made by a player during a single visit to the oche.
_Avoid_: Round, Visit (in codebase), Inning

### Throw
A single dart delivered towards the dartboard, categorized by sector (1-20, 25, or Miss) and multiplicity (Single, Double, Treble, or Miss).
_Avoid_: Shot, Thrw (in domain discussions)

### Throw Slot
One of the three ordered positions (Dart 1, Dart 2, Dart 3) within a Turn representing an individual Throw.
_Avoid_: Slot index, Throw position

### Visual Slot Card
The interactive UI element representing an individual Throw Slot, presenting the resolved Throw (sector, multiplier, points), active focus highlight, and any situational checkout guidance.
_Avoid_: Dart button, Slot tile

### Dartboard Visualizer
The responsive graphical canvas displaying the wire geometry and plotting physical 2D coordinates for camera-triangulated Throws during an active Turn.
_Avoid_: Board canvas, LinePainter view

### Slot Correction
The targeted modification of an individual Throw Slot by selecting its Visual Slot Card and replacing its value via the Dart Keypad or clearing it via Backspace, without resetting preceding Throws.
_Avoid_: Clear and re-enter, Slot wipe

### Checkout
A successful throw sequence that reduces the player's remaining leg score exactly to zero while meeting the required out-rule (Single, Double, or Master), securing the leg.
_Avoid_: Win throw, Out-shot

### Bust
An invalid throw sequence that leaves a negative score, a remainder of one in double-out, or reaches zero without meeting the out-rule, voiding the turn's points and triggering Early Turn Termination.
_Avoid_: Overthrow, Scratch

### Early Turn Termination
The immediate locking and conclusion of an active Turn before all three Throw Slots are consumed, triggered automatically upon a Checkout or Bust.
_Avoid_: Short turn, Premature finish

### Dart Keypad
The persistent input matrix organized as a 5×4 grid of sector buttons (1–20), bottom Bull (25) and Double Bull (50) keys, and a right-flank column for Multiplier toggles (Double 'D', Treble 'T') and Miss ('0').
_Avoid_: DartPhoneField, Phone keypad, Number pad

### Auto-Ingestion
The automatic placement and progression of camera-detected Throws directly into the active Throw Slots without requiring manual per-dart confirmation clicks.
_Avoid_: Auto-commit, Dart auto-fill

### Dart Retrieval
The physical removal of thrown darts from the dartboard by a player, identified digitally by the vision pipeline transitioning into `OVERMOTION_DETECTED`.
_Avoid_: Takeout, Hand pull, Clearing the board

### Auto-Commit
The automated submission and finalization of an active Turn upon detection of Dart Retrieval (or instant checkout), advancing the game state without explicit manual tap confirmation.
_Avoid_: Auto-submit, Silent commit

### Turn Input
The unified user interface component that captures, presents, and stages the up to three Throws of an active Turn, populated interchangeably by automated camera detections or manual user inputs.
_Avoid_: TurnDialogSelect, TurnDialog, PhoneField

### Checkout Practice
A training and competitive game mode where players attempt to check out a sequence of designated target scores (defaulting to sequential progression such as 60 up to 100, or a user-configured list).
_Avoid_: Checkout training, Checkout game

### Target Score Sequence
The ordered list of target scores played sequentially across legs in a Checkout Practice match.
_Avoid_: Target ladder, Score array, Target list

### Turn Limit
The maximum number of individual Turns ($k$) allocated to each player to complete a Checkout in a given leg. If a player exhausts their Turn Limit without checking out, remaining players with unused Turns may still attempt to check out before the leg concludes as an Unawarded Leg.
_Avoid_: Visit limit, Round limit, Max visits

### Unawarded Leg
A leg in Checkout Practice where all participating players exhaust their configured Turn Limit without achieving a Checkout, concluding the leg with zero points awarded to any player and advancing to the next target score.
_Avoid_: Draw leg, Tie leg, Void leg

### Sequence Completion
The end condition for a Checkout Practice match, reached when all target scores in the Target Score Sequence have been played; the player with the highest total legs won is declared the winner.
_Avoid_: Ladder end, Target finish

