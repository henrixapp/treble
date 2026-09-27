# Unified Turn Input & Auto-Ingestion Architecture

## Context & Decision
Prior to this decision, the Flutter client split match scoring into two divergent UI trees based on connection status: `TurnDialogSelect` (connected) and `TurnDialog` (offline), each implementing conflicting input flows and rigid screen layouts. In connected mode, camera-detected darts were dumped into an "alternatives" staging tray requiring manual confirmation taps for each dart, defeating the purpose of automated vision scoring.

We decided to replace both dialogs with a single `TurnInput` component operating under an Auto-Ingestion and Dart-Retrieval Auto-Commit model. Camera detections from `StreamScores` directly populate the active Throw Slots without clicks. When all 3 darts have landed (or a checkout/bust occurs), detecting `OVERMOTION_DETECTED` (player retrieving darts) automatically commits the turn and transitions to the next player. Manual entry preserves the 5×4 numeric matrix from `DartPhoneField`, allowing single-tap slot replacements and backspace corrections.

## Status
Accepted

## Considered Options
- **Dual Connected / Disconnected UI Modes**: Rejected due to code duplication, divergent layouts, and poor error recovery when Wi-Fi connection drops mid-leg.
- **Manual Confirmation for Every Vision Dart**: Rejected because requiring players to walk to the screen and tap "accept" after every single throw creates friction and defeats hands-free scoring.
- **Interactive Board Tapping as Primary Input**: Rejected because tapping small double/treble wire rings on mobile touchscreens is prone to fat-finger errors compared to the dedicated 5×4 sector keypad.
- **Unified Auto-Ingesting Turn Input with Retrieval Auto-Commit**: Accepted to provide true zero-touch scoring during camera-assisted games while preserving rapid, thumb-reachable manual scoring and single-dart corrections.

## Consequences
- `TurnDialogSelect` and `TurnDialog` are deprecated and replaced by `TurnInput`.
- `main.dart` removes duplicate `ClassicalInProgress` UI branches in favor of a single responsive layout using `OrientationBuilder`.
- `ClassicalBloc` handles incoming `SingleDartScore` events by auto-populating `syncScores` / active slots and listening to `StreamSystemStatus` for `OVERMOTION_DETECTED` auto-commit triggers.
- Players can play completely hands-free or perform 1-tap slot corrections using the integrated keypad and backspace controls.
