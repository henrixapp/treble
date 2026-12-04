# Context: Treble Computer Vision & Line Detection

## Glossary

### Line Candidate
A directed 2D line segment in camera image coordinates running from the flight tail (`a`) to the Tip Point (`b`), representing the orientation and extent of a detected thrown dart.

### Dart Spine
The central longitudinal axis running through a thrown dart's tip, barrel, and shaft, isolated from the surrounding flight wings.
_Avoid_: Dart blob axis, flight centerline

### Tip Point
The 2D image coordinate at the distal end of the Dart Spine where the steel point enters or approaches the dartboard surface.
_Avoid_: Bottom pixel, blob extremum

### Line Finder Strategy
An algorithm (such as PCA, RANSAC, or Contour-Filtered PCA) used to extract a 2D Line Candidate from a motion pixel point cloud.

### Inlier Ratio
The proportion of Dart Spine cross-sectional centroids or motion pixels that fall within a defined spatial tolerance threshold of the estimated 2D Line Candidate.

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
The canonical 3D geometric coordinates representing the 20 radial segment wires and board boundary, used for camera projection overlays.
_Avoid_: Projected wire points, manual sector rays

### Projected Calibration Wireframe
The 2D camera-projected geometric wireframe computed by the backend from candidate or saved corner points (via camera calibration / solvePnP and 3D wire model projection), comprising the radial spoke lines connecting opposite endpoints, the outer double boundary ellipse, and the treble inner and treble outer rings.
_Avoid_: Client-side ellipse approximation, 2D fitted web, Ellipsoid wireframe

### Active Camera
A Dart Camera that is currently connected and calibrated, forming the denominator for quorum and dissent calculations.
_Avoid_: Registered camera, configured slot

### Dissent Budget
The maximum number of Active Cameras permitted to fail or disagree during motion triggering or dart reporting (`MAX_DISSENT`), requiring at least `max(2, active_cameras - MAX_DISSENT)` cameras to concur.
_Avoid_: Fixed consensus threshold, static quorum

### Calibration Corner
A named 2D-to-3D reference correspondence located at the intersection of a radial segment wire with either the outer double ring (`outsideXtoY`) or the outer treble ring (`trebleXtoY`).
_Avoid_: Board node, Vertex marker

### Corner Auto-Detection
The automated estimation of the 20 outer double-ring (`outsideXtoY`) and 20 outer treble-ring (`trebleXtoY`) wire intersections from a single camera frame, producing candidate Calibration Corners and a Projected Calibration Wireframe for user review and adjustment prior to saving.
_Avoid_: Headless calibration, Blind auto-calibration

### Sector Orientation
The discrete rotational alignment mapping the 20 radially symmetric geometric wire intersections to the canonical dartboard numbering sequence anchored at Sector 20.
_Avoid_: Board rotation angle, Number offset

### Corner Label Rotation
The interactive shifting of assigned `outsideXtoY` and `trebleXtoY` corner identifiers in lockstep clockwise or counter-clockwise around the placed 2D corner coordinates, correcting Sector Orientation without altering the underlying pixel coordinates.
_Avoid_: Re-indexing corners, Rotating image

### Constrained Planar Calibration
The estimation of camera focal length, primary radial lens distortion, and 6D camera pose directly from coplanar dartboard Calibration Corners across concentric rings using fixed principal-point and aspect-ratio priors, eliminating the need for an external checkerboard target.
_Avoid_: Unconstrained calibrateCamera, Checkerboard calibration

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
The canonical operational state of the vision pipeline broadcast to clients, detailing current activity (Idle, Continuous Motion Tracking, Dart Detection Phase, Calibration, Overmotion, Triangulation Failed, Error) and per-camera health metrics.
_Avoid_: Board state, Server status, Device status

### Board Server
A networked dartboard host—either physical camera hardware or a Mock Board—that advertises a discoverable identity on the local network and provides dart detection, calibration, and video streams.
_Avoid_: Board host, Pi server, Treble instance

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
The physical removal of thrown darts from the dartboard by a player, identified digitally by the vision pipeline transitioning into `OVERMOTION_DETECTED` (via large-area motion or multi-camera non-dart occlusion) and persisting until the scene dynamically settles.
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

### Aim Assessment
A single- or two-player evaluation mode that evaluates both physical throwing accuracy in millimeters and pure dartboard outcomes across a fixed sequence of scoring Turns and Checkout attempts, producing an Aim Score and a Result Score per player.
_Avoid_: Aim rater, Aim test, Accuracy mode

### Aim Score
The camera-measured physical precision score (0–100) in Aim Assessment derived from Miss Distance across triangulated Throws.
_Avoid_: Physical score, Precision rating

### Result Score
The camera-independent outcome score (0–100) in Aim Assessment derived solely from dartboard results—points scored, Checkouts completed, darts used, and Busts—without millimeter measurements.
_Avoid_: Technical score, Outcome score, Performance score

### Intended Target
The specific dartboard field (sector and multiplicity, e.g., `T20`, `S20`, `D16`, `BULL`) that a player aims for on an individual Throw, defaulting to the recommended checkout or scoring target unless overridden by the player.
_Avoid_: Aimed field, Target hint, Expected throw

### Miss Distance
The shortest Euclidean distance in millimeters from a camera-triangulated Throw's landing point to the nearest boundary of its Intended Target (`0 mm` when hit, and a fixed penalty distance for off-board misses).
_Avoid_: Aim error, Spread, Radial offset

### Dead Target
A configured Cricket target segment that has been opened by every participating player in the match, preventing any further points or Effective Marks from being scored on it.
_Avoid_: Closed-out number, Locked segment

### Effective Mark
A mark (1 for Single, 2 for Double, 3 for Treble) scored on a configured Cricket target that either advances a player toward opening that target or scores points before it becomes a Dead Target.
_Avoid_: Raw hit, Target hit

### Marks Per Turn (MPR)
The average number of Effective Marks scored per Turn in a Cricket match.
_Avoid_: Marks per round, Marks per visit

## Remote Play & Streaming Domain

### Remote Match
A match conducted between players at separate physical dartboards, synchronized through client-replicated turn event relay and state hashing.
_Avoid_: Online game, Network match, Cloud game

### Replicated Turn Relay
A lightweight synchronization architecture where the remote game server relays uncommitted throws, turn commitments, and state hashes between clients without running rules engines.
_Avoid_: Centralized game engine, Authoritative server engine

### State Hash
A deterministic cryptographic checksum computed across a player's local game engine state after each turn, exchanged to verify lockstep synchronization between peer clients.
_Avoid_: Checksum string, Game hash, Sync CRC

### Host Tie-Breaker Snapshot
An authoritative serialized state snapshot emitted exclusively by the match host to force-reconcile guest clients upon detection of a State Hash mismatch.
_Avoid_: State overwrite, Host override dump

### Turn Record
A persisted server record storing an individual committed turn's sequence, player, slot throws, coordinates, and state hash for match replayability and player performance analysis.
_Avoid_: Throw log row, Turn entry

### Match Lobby
A coordinated staging area where players gather, configure game options, and establish connections before launching a Remote Match.
_Avoid_: Game room, Waiting room, Session queue

### Board Stream
The real-time peer-to-peer video feed capturing the active dartboard surface and landed darts during a match.
_Avoid_: Board camera feed, Dart feed, Target stream

### Player Stream
The real-time peer-to-peer video feed capturing the player at the oche.
_Avoid_: Face cam, User stream, Oche cam

### Peer Session
A direct peer-to-peer media and data connection established between Flutter clients within the participant mesh of a Remote Match.
_Avoid_: WebRTC link, Direct pipe, P2P channel

### Local Stream Ingestion
The local network transfer of live board video frames from the board server to the local Flutter client.
_Avoid_: Pi feed pull, Local bridge, Pi stream ingest

### Live Throw Staging
The real-time broadcast and presentation of uncommitted throws within an active turn to the remote opponent before the turn is committed.
_Avoid_: Provisional throw, Uncommitted throw broadcast, Pre-submit preview

### Player Profile
A persistent player identity containing authentication credentials, personal preferences, and historical match performance metrics.
_Avoid_: User account, Player record, Login profile

### Dual Stream Session
A Peer Session concurrently transmitting distinct video tracks for both the Player Stream and the Board Stream.
_Avoid_: Multi-cam link, Split stream

### Active Focus View
A dynamic UI presentation mode in the Flutter match screen that automatically displays the currently throwing participant's feed and prioritizes the Board Stream during dart impacts and scoring events.
_Avoid_: Auto-zoom, Smart switch

### Continuous Board Feed
The uninterrupted low-latency video stream originating from the Dart Camera capturing continuous action around the dartboard.
_Avoid_: Raw board video, Cam stream, Live feed

### Hit Zoom Snapshot
A cropped high-resolution visual capture produced by the vision pipeline centering on the exact sector where a detected dart has landed.
_Avoid_: Dart crop, Hit picture, Impact frame

### Player Identity
A verifiable authentication credential bound to a Player Profile, supporting local credentials or external identity providers (such as Google or Apple).
_Avoid_: User login, Account link, Auth token

### Match Code
A short, human-readable alphanumeric code generated by the game server for players to locate and enter a specific Match Lobby.
_Avoid_: Room code, Game PIN, Lobby ID

### Match Snapshot
The complete authoritative representation of an active Remote Match transmitted by the game server upon match start or client reconnection.
_Avoid_: State dump, Match state object, Sync payload

### Grace Window
The configured duration during which a disconnected player may reconnect and resume an active Remote Match without forfeiting.
_Avoid_: Disconnect timer, Timeout window, Reconnect buffer

### MJPEG Board Endpoint
The HTTP multipart streaming endpoint on the board server serving real-time JPEG frames from Dart Cameras over the local area network.
_Avoid_: Video URL, Cam HTTP feed, MJPEG URL

## Dataset Collection & Feedback Domain

### Throw Staging Buffer
Temporary storage holding newly detected Throw events and their raw frames while awaiting human verification at Turn commit, before either promotion to the Dataset Store or expiration.
_Avoid_: Temp dataset, pending throws dir

### Turn Feedback
The batch of human-verified Throw Outcomes reported by the client upon Turn commit for all camera-detected Throws in that Turn.
_Avoid_: Score correction batch, turn review

### Throw Outcome
The human-verified classification result for a single detected Throw, categorized as Confirmed (accepted as-is), Corrected (re-labeled with ground-truth sector and multiplicity), or False Positive (cleared phantom detection).
_Avoid_: Feedback status, label result

### False Positive Throw
A spurious vision detection triggered without a physical dart landing on the board, cleared by the player during Turn Input.
_Avoid_: Ghost dart, phantom throw, noise hit

### Dataset Sample
A persisted `THROW` event directory within the Dataset Store containing raw camera frames (`before` and `current`), the recorded `CV Debug Event`, and optional ground-truth annotation (`ground_truth.json`).
_Avoid_: Dataset folder, test case dir

### Pipeline Mismatch
A Dataset Sample whose stored ground-truth (or recorded `CV Debug Event` score when unannotated) disagrees with the result produced by re-running the offline vision pipeline on its stored frames.
_Avoid_: Benchmark fail, regression item

### Sample Verification
The human review of a Dataset Sample resulting in either confirming the stored label as verified, correcting its ground-truth score/status (e.g., to `HIT` or `FALSE_POSITIVE`) as verified, or deleting the unusable sample from the Dataset Store.
_Avoid_: Dataset edit, re-labeling only

## Simulation & Testing Domain

### Mock Board
A standalone simulated `TrebleService` gRPC server advertised via mDNS and controlled through an interactive web interface to emit synthetic Throw (`SingleDartScore`) and System Status (including Dart Retrieval / `OVERMOTION_DETECTED`) events without physical cameras.
_Avoid_: Mockup board, fake server, board emulator
