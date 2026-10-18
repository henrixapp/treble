# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

## Users

- **Primary Users**: Competitive and league dart players standing at the oche playing physical steel-tip darts.
- **Context & Situation**: Standing at the throw line (~2.37m from board) with darts in hand. The mobile device is positioned on an oche shelf, phone stand, or held in one hand between turns.
- **Core Jobs-to-be-Done**:
  - Play standard competitive match formats (X01 301/501, Cricket, Checkout Practice) without manual score punching interruption.
  - Track real-time leg progression, active turn scoring, and situational checkout paths at a distance.
  - Seamlessly practice checkouts against structured ladder sequences.
  - Compete in remote multiplayer matches with synchronized video streams and verified hit detection.

## Product Purpose

- Deliver a zero-touch, automated dart companion app powered by edge computer vision (Treble running on Raspberry Pi) and a dedicated Go remote match server.
- Eliminate the friction of walking to the screen to record darts after every throw via automatic throw ingestion and dart retrieval auto-commit (`OVERMOTION_DETECTED`).
- Provide rapid thumb-reachable manual score fallback and single-dart correction for edge-case bounces or manual games.
- Success means completing entire legs and matches hands-free during active play, with 100% confidence in scoring accuracy and immediate visibility from the oche line.

## Positioning

- Unlike conventional mobile dart scoring apps (Russ Bray, Darts-Scorer 180, My Dart Training) that demand repetitive manual keypad tapping or clunky voice commands after each visit, Treble integrates directly with local multi-camera edge computer vision for zero-touch scoring.
- Unlike proprietary, closed-ecosystem smart dartboards (Target Omni, GranBoard), Treble works with standard steel-tip dartboards using open hardware (Raspberry Pi + USB cameras), local LAN gRPC streaming, and low-latency P2P WebRTC video for remote play.

## Operating Context

- **Physical Environment**: Dartboard setup in home game rooms, garages, pubs, or leagues. Variable lighting with dedicated surround board rings. Visual distance from player to screen is 2.37m – 3.0m.
- **Ecosystem Architecture**:
  - **Local Board Server**: Raspberry Pi running `treble` with multi-camera V4L2 capture, line candidate detection, triangulation, and gRPC service on port 50051 (`service/service.proto`).
  - **Handheld Companion App**: Flutter mobile application (`flutter/`) running on iOS and Android, communicating with the Pi over local gRPC and handling live match orchestration.
  - **Remote Game Server**: Go authoritative game backend (`game_server/`) coordinating match lobbies (6-character Match Codes), deterministic rules engines, user accounts, and WebRTC signaling (`proto/remote_game.proto`).
  - **Web Admin Dashboard**: Dedicated Vue 3 web interface (`web/`) scoped specifically for camera calibration (20 corner points, solvePnP) and computer vision pipeline diagnostics.

## Capabilities and Constraints

- **Game Engine & Rules**:
  - X01 (301, 501, 701, etc.) with configurable In-Rule (Single, Double) and Out-Rule (Single, Double, Master Out), bust calculation, and early turn termination.
  - Dynamic Cricket supporting standard targets (15–20, Bull) or custom target sets, and configurable `needed_to_open` hit thresholds.
  - Checkout Practice with Target Score Sequences, per-player Turn Limits, unawarded leg progression, and sequence completion tracking.
- **Turn Scoring Flow**:
  - Unified `TurnInput` presenting 3 ordered Throw Slots with Visual Slot Cards.
  - Real-time `Auto-Ingestion` of detected throws from `StreamScores` directly into active slots without confirmation dialogs.
  - `Auto-Commit` on `Dart Retrieval`: Transitions into `OVERMOTION_DETECTED` automatically finalize the active turn and switch players.
  - `Slot Correction`: Single-tap selection of an individual Visual Slot Card to edit via the 5×4 Dart Keypad or clear via Backspace without wiping previous valid throws.
- **Remote Multiplayer & Streaming**:
  - Dual-track P2P WebRTC Peer Session streaming both the player's mobile camera (Player Stream) and the Raspberry Pi board video (Board Stream).
  - Active Focus View automatically magnifying the board feed during dart impact events.
  - 60-second disconnect Grace Window with full `MatchSnapshot` recovery.
- **Platform Constraints**:
  - Must deliver authentic native UX across both iOS (HIG compliance, safe area insets, edge-swipe back, 44×44 pt targets, SF Symbols) and Android (Material Design 3, system Back gesture, edge-to-edge window insets, 48×48 dp targets).
  - Camera calibration and low-level computer vision matrix reprojection are intentionally kept in the Web Admin Dashboard (`web/`) and excluded from the Flutter companion app.
  - `service/service.proto` remains the uncopied single source of truth for board hardware and vision services.

## Brand Commitments

- **Name**: Treble (Treble Companion / Treble).
- **Personality & Tone**: Athletic, engineered, authoritative, unobtrusive. Acts as a silent, lightning-fast digital referee.
- **Visual Baseline**: High-contrast dark theme optimized for dart room ambient lighting; ultra-crisp typography and numeric scale legible from the oche; purposeful accent colors for active player turn, multiplier indicators (Double/Treble), and checkout guidance.

## Evidence on Hand

- **Domain Model & Glossary**: [CONTEXT.md](file:///home/henrik/dev/cv/treble/CONTEXT.md) defines ubiquitous language (Turn, Throw, Throw Slot, Visual Slot Card, Dartboard Visualizer, Auto-Ingestion, Dart Retrieval, Auto-Commit, Turn Input, Checkout Practice, etc.).
- **Architectural Decision Records**:
  - [ADR 0001: Threaded Multi-Camera Worker Architecture](file:///home/henrik/dev/cv/treble/docs/adr/0001-threaded-multicamera-worker-architecture.md)
  - [ADR 0002: Flutter Companion & System Status Architecture](file:///home/henrik/dev/cv/treble/docs/adr/0002-flutter-companion-and-system-status-architecture.md)
  - [ADR 0003: Unified Turn Input & Auto-Ingestion Architecture](file:///home/henrik/dev/cv/treble/docs/adr/0003-unified-turn-input-and-auto-ingestion.md)
  - [ADR 0004: Backend Projected Calibration Wireframe](file:///home/henrik/dev/cv/treble/docs/adr/0004-backend-projected-calibration-wireframe.md)
  - [ADR 0005: Remote Game Server & P2P Streaming Architecture](file:///home/henrik/dev/cv/treble/docs/adr/0005-remote-game-server-and-p2p-streaming-architecture.md)
- **Protobuf Schemas**:
  - `service/service.proto` (Vision hardware & status streaming).
  - `proto/remote_game.proto` (Multiplayer game server & WebRTC signaling).
- **Production Codebases**:
  - `flutter/`: Complete Flutter client with BLoC state management (`ClassicalBloc`, `DartboardBloc`, `RemoteGameBloc`).
  - `game_server/`: Go server with Docker/Caddyfile deployment and GORM persistence.
  - `service/`: Python OpenCV vision service with NixOS packaging.

## Product Principles

1. **Zero-Touch Flow at the Oche**: The player's athletic rhythm is paramount. Automatic throw ingestion and physical retrieval auto-commit eliminate the need for manual device interactions during turns.
2. **Unforgiving Oche Legibility**: Scores, remaining checkout targets, throw slots, and opponent video feeds must be effortlessly readable at a glance from 2.4 meters away in subdued lighting.
3. **Instant, Non-Destructive Correction**: Mechanical bounces or vision misidentifications must be correctable with a single tap on the affected slot without resetting the rest of the turn.
4. **Authentic Native Ergonomics**: The companion must feel native on every OS it targets, strictly honoring platform navigation, gestural back, tactile feedback, and accessible touch boundaries.
5. **Fault-Tolerant Resilience**: Temporary Wi-Fi drops, camera frame hiccups, or peer renegotiations must never disrupt an in-progress game state or block manual scoring.

## Accessibility & Inclusion

- **Distance Visibility**: Maximum contrast ratios and bold numeric weights for scoreboards and checkout numbers visible from the oche line.
- **Touch Ergonomics**: All interactive elements (Dart Keypad, slot cards, match controls) adhere to ≥48 dp (Android) and ≥44 pt (iOS) minimum dimensions with generous spacing for thumb operation.
- **Multimodal Feedback**: Visual state transitions complemented by optional audio calls and haptic vibrations on throw detection and turn completion.
- **Dynamic Scale**: Support for system font scaling without text truncations or button clipping.
