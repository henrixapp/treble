# Treble Flutter Companion App

Cross-platform companion client for **Treble** — an open-source, zero-touch steel-tip dart scoring system powered by multi-camera computer vision.

For the full project overview, screenshots, hardware setup, and Raspberry Pi deployment, see the root [README.md](../README.md) and [CONTRIBUTING.md](../CONTRIBUTING.md).

---

## Features

- **Game Modes (`lib/engines/`)**:
  - **X01** (`301` / `501` / `701` / `1001` with Single/Double/Master In & Out, bust handling, and checkout path hints)
  - **Cricket** (`lib/engines/cricket.dart`)
  - **Half-It** (`lib/engines/half_it.dart`)
  - **Checkout Practice** (`lib/engines/checkout_practice.dart`)
  - **Aim Assessment** (`lib/engines/aim_assessment.dart`)
- **Zero-Touch Scoring & Manual Fallback**: Streams live `SingleDartScore` and `SystemStatus` updates from the CV board server over gRPC (`:50051`), auto-commits turns on dart retrieval (`OVERMOTION_DETECTED`), and provides a single-dart slot correction keypad (`lib/components/turn_select_dialog.dart`).
- **Board Discovery & In-App Camera Calibration**: Automatic mDNS discovery (`_grpc._tcp`) or manual host/port configuration (`lib/pages/board_managment.dart`), plus interactive camera calibration with auto-detection, CW/CCW label rotation, outer/treble ring filtering, and live projected wireframe verification (`lib/components/image_labeler.dart`). For full CV pipeline diagnostics and dataset review, use the Vue 3 Web Admin Dashboard in [`web/`](../web/).
- **Local Telemetry & Persistence**: Local SQLite persistence via Drift (`lib/model/db.dart`) for players, matches, legs, turns, throws, match statistics, and throw dispersion heatmaps (`lib/components/heatmap.dart`).
- **Remote Multiplayer & P2P Video**: Connects to the Go remote game server (`../game_server/`) over gRPC (`:50052`) for lobbies, match codes, and turn relay, with dual-track WebRTC peer video (`lib/services/webrtc_session_manager.dart`) for player and board streams.

---

## Supported Platforms & Platform Notes

- **Mobile (Primary)**: **iOS** and **Android**
- **Desktop (Supported)**: **macOS**, **Linux**, and **Windows**
- **Web (`flutter/web/`)**: Unused / unsupported. Several modules depend on `dart:io`, native SQLite (`sqlite3_flutter_libs`), HTTP/2 `grpc`, and native `mdns_dart` / `flutter_webrtc`. The browser interface is implemented separately in [`web/`](../web/).

### Platform Notes

- **Android** (`android/app/src/main/AndroidManifest.xml`): Declares `INTERNET`, `CAMERA`, `RECORD_AUDIO`, `MODIFY_AUDIO_SETTINGS`, `CHANGE_WIFI_MULTICAST_STATE` (required for mDNS board discovery), network state permissions, and Bluetooth permissions (`BLUETOOTH`, `BLUETOOTH_ADMIN`, `BLUETOOTH_CONNECT`).
- **iOS** (`ios/Runner/Info.plist`): Declares `NSCameraUsageDescription`, `NSMicrophoneUsageDescription`, and `NSPhotoLibraryUsageDescription` for WebRTC video/audio and player profile avatars. Standard Xcode signing and CocoaPods setup apply when running on physical devices.
- **macOS** (`macos/Runner/DebugProfile.entitlements`, `macos/Runner/Release.entitlements`): App Sandbox is enabled with `com.apple.security.network.client` (and `com.apple.security.network.server` + `allow-jit` in debug/profile builds).
- **Linux / Windows Desktop**: Requires standard Flutter desktop build toolchains (for Linux: CMake, Ninja, Clang, GTK 3 dev headers, `pkg-config`) and SQLite/WebRTC native plugin prerequisites for your distribution.

---

## Prerequisites

- **Flutter SDK** compatible with Dart **`^3.10.7`** (see `environment.sdk` in [pubspec.yaml](pubspec.yaml))
- **Optional (for regenerating Protobuf/gRPC bindings)**: `protoc` and `protoc-gen-dart` (`dart pub global activate protoc_plugin`, with `$HOME/.pub-cache/bin` on your `PATH`)
- **Optional (for hardware-free local board simulation)**: Python environment to run [`mock_board`](../mock_board)

---

## Quick Start

Install Dart/Flutter dependencies:

```bash
cd flutter
flutter pub get
```

Run the app on a connected device or desktop target:

```bash
flutter run
```

### 1. Hardware-Free Development with `mock_board`

You do not need a Raspberry Pi or cameras to test board discovery, scoring streams, or calibration UI flows. From the repository root, start the mock board simulator:

```bash
python -m mock_board --instant-throw
```

- Exposes the gRPC board server at `127.0.0.1:50051` and advertises `_grpc._tcp` via mDNS (`TrebleMockBoard`).
- Serves an interactive simulator web UI at `http://localhost:8080` to click board coordinates and trigger dart retrieval (`OVERMOTION_DETECTED`).
- In the Flutter app, connect automatically via mDNS or enter `127.0.0.1:50051` (or your host LAN IP when testing from a physical mobile device) in Board Management.

### 2. Connecting to a Physical CV Board Server

Ensure the Raspberry Pi running `treble` (`../service/`) is on the same LAN. The Flutter client discovers `_grpc._tcp` services via mDNS (`DartboardRepository`) or connects directly to the host/port saved in `SettingsRepository`.

### 3. Connecting to the Remote Game Server

By default, `RemoteGameRepository` (`lib/data/repositories/remote_game_repository.dart`) points to `127.0.0.1:50052` (insecure gRPC). You can change the server host, port, and TLS toggle either:

- **At runtime in-app** via the server settings dialog (`lib/components/remote_server_settings_dialog.dart`), which persists values in `SharedPreferences`, or
- **At compile time** using `--dart-define` flags (see below).

---

## Build Configuration (`--dart-define` & Env Vars)

### Remote Server & Build Metadata (`lib/main.dart`)

| Flag (`--dart-define=`) | Default | Description | Where Used |
|---|---|---|---|
| `GAME_SERVER_HOST` | `127.0.0.1` | Default remote Go game server host | `lib/data/repositories/remote_game_repository.dart` |
| `GAME_SERVER_PORT` | `50052` | Default remote Go game server port | `lib/data/repositories/remote_game_repository.dart` |
| `GAME_SERVER_SECURE` | `false` | Use TLS (`ChannelCredentials.secure()`) for remote gRPC | `lib/data/repositories/remote_game_repository.dart` |
| `APP_VERSION` | `1.0.0+1` | Version string shown in app metadata | `lib/config/build_info.dart` |
| `GIT_COMMIT` | `""` | Commit hash displayed in `BuildInfo.summary` | `lib/config/build_info.dart` |
| `BUILD_TIME` | `""` | Build timestamp displayed in `BuildInfo.summary` | `lib/config/build_info.dart` |

Example release build pointing at a hosted remote server:

```bash
flutter build apk \
  --dart-define=GAME_SERVER_HOST=play.example.com \
  --dart-define=GAME_SERVER_PORT=443 \
  --dart-define=GAME_SERVER_SECURE=true \
  --dart-define=APP_VERSION=1.0.0 \
  --dart-define=GIT_COMMIT=$(git rev-parse --short HEAD)
```

### Demo & Screenshot Entrypoint (`lib/demo_main.dart`)

`lib/demo_main.dart` renders curated demo states and captures `1920×1080` PNGs (`flutter-live-match.png`, `flutter-new-game.png`, `flutter-player-stats.png`, `flutter-calibration.png`).

| Name | Kind | Default | Description |
|---|---|---|---|
| `TREBLE_BOARD_HOST` | `--dart-define` or env var | mDNS discovery | Override board host instead of mDNS discovery |
| `TREBLE_BOARD_PORT` | `--dart-define` or env var | `50051` | Override board gRPC port |
| `TREBLE_SCREENSHOT_DIR` | env var | System temp dir | Output directory for generated `flutter-*.png` files |

Example on Linux:

```bash
flutter build linux --debug -t lib/demo_main.dart
TREBLE_SCREENSHOT_DIR=../assets/screenshots ./build/linux/x64/debug/bundle/treble
```

---

## Code Generation

### 1. Protobuf / gRPC (`lib/generated/`)

[`service/service.proto`](../service/service.proto) and [`proto/remote_game.proto`](../proto/remote_game.proto) are the single sources of truth for the CV board and remote multiplayer APIs. **Never copy or edit `.proto` files inside `flutter/`.**

Regenerate all Dart protobuf and gRPC files from the repository root:

```bash
./generate_proto_dart.sh
```

This compiles both schemas into `flutter/lib/generated/`.

### 2. Drift Database (`lib/model/db.g.dart`)

If you modify any Drift table definitions or `MyDatabase` queries in `lib/model/`, regenerate `lib/model/db.g.dart`:

```bash
cd flutter
dart run build_runner build --delete-conflicting-outputs
```

### 3. Checkout Table Helper (`dart_checkout_gen.py`)

[dart_checkout_gen.py](dart_checkout_gen.py) generates the static Dart `checkouts` lookup map (`2`–`170`) used in `lib/engines/checkouts.dart`:

```bash
python dart_checkout_gen.py
```

---

## Project Architecture (`lib/`)

```text
lib/
├── main.dart                  # App entrypoint, SharedPreferences, repositories & BLoC wiring
├── demo_main.dart             # Automated demo & screenshot capture entrypoint
├── repository.dart            # Local Drift query wrapper for player/match summaries
├── bloc/                      # BLoC state management
│   ├── classical_bloc.dart    # Local match orchestration & auto-ingestion loop
│   ├── dartboard/             # Board connection, status, scores & calibration state
│   ├── players_bloc.dart      # Player CRUD & selection
│   ├── players_stat_bloc.dart # Player statistics aggregation
│   └── remote/                # RemoteAuthBloc, RemoteLobbyBloc, RemoteMatchBloc
├── engines/                   # Pure Dart scoring rules & statistics
│   ├── game_logic_engine.dart # Base engine & X01 scoring/rules
│   ├── cricket.dart           # Cricket engine
│   ├── half_it.dart           # Half-It engine
│   ├── checkout_practice.dart # Checkout Practice ladder engine
│   ├── aim_assessment.dart    # Aim Assessment engine
│   ├── checkouts.dart         # Checkout path lookup table
│   └── game_statistics.dart   # Per-match / leg statistics calculations
├── data/
│   ├── repositories/          # DartboardRepository, RemoteGameRepository, SettingsRepository
│   └── turn_feedback_tracker.dart
├── model/                     # Drift schema (db.dart, db.g.dart) & entity models
├── pages/                     # Screens (new_game_creator, board_managment, player_statistics, remote/*, etc.)
├── components/                # Reusable widgets (dartboard, heatmap, image_labeler, mjpeg_stream_view, etc.)
├── services/                  # webrtc_session_manager.dart (dual-track P2P WebRTC)
├── generated/                 # Generated protobuf & gRPC stubs (do not edit by hand)
├── config/                    # build_info.dart (--dart-define metadata)
└── theme/                     # app_theme.dart
```

---

## Testing & Verification

### Static Analysis

```bash
cd flutter
flutter analyze
```

### Unit & Widget Tests

```bash
cd flutter
flutter test
```

### Responsive Layout Audit

`test/responsive_layout_audit_test.dart` verifies `MainPage`, `NewGameCreator`, and `PlayerStatistics` across phone portrait/landscape, tablet, and Full HD tablet viewports:

```bash
cd flutter
# Overflow assertions only (also included in `flutter test`)
flutter test test/responsive_layout_audit_test.dart

# Overflow assertions + PNG screenshot export for visual inspection
AUDIT_SCREENSHOT_DIR=/tmp/treble-audit flutter test test/responsive_layout_audit_test.dart
```
