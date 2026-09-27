# Flutter Companion & System Status Architecture

## Context & Decision
The repository provides two client applications communicating with the Raspberry Pi dartboard server via gRPC: a Vue web dashboard and a Flutter mobile app. We decided to scope the Flutter client exclusively as a handheld Game & Status Companion (consuming `StreamScores` and `StreamSystemStatus`), while retaining camera calibration and low-level computer vision inspection in the web dashboard. To support this without connection fragmentation, we unified gRPC channel lifecycle and auto-reconnect logic inside a single shared `DartboardRepository` that powers both `ClassicalBloc` and `DartboardBloc`.

## Status
Accepted

## Considered Options
- **Full Parity with Web in Flutter**: Rejected because implementing complex OpenCV matrix reprojections, polygon wire labelers, and high-frequency delta frame visualizers in Flutter duplicates work already maintained in Vue without providing value during handheld match play.
- **Multiple Independent gRPC Channels**: Rejected because having `ClassicalBloc` and `DartboardBloc` independently open `ClientChannel` connections to the Raspberry Pi causes duplicate TCP streams, redundant mDNS scans, and disjoint connection indicators.
- **Unified Single-Repository Architecture**: Accepted to provide clean separation of concerns, persistent mDNS auto-recovery on Wi-Fi blips, and ambient live vision status (`Ready`, `Motion`, `Scoring`, `Movement Warning`) via an interactive AppBar status pill.

## Consequences
- Protobuf stubs for Dart are generated directly from the single source of truth (`service/service.proto`) into `flutter/lib/generated/` via the root `./generate_proto_dart.sh` script without copying `service.proto`.
- Camera identifiers (`cam_id`) throughout the Flutter repository, blocs, and management widgets are migrated from integers to strings.
- Players receive immediate, non-intrusive feedback during a match regarding whether thrown darts are actively tracked or delayed by overmotion.
