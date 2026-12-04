# Contributing to Treble

Thank you for your interest in contributing to Treble! This guide covers the repository layout, local development setup without physical hardware, protobuf code generation, and testing.

## Repository Structure

| Directory | Component | Stack |
|---|---|---|
| `service/` | Computer Vision Dartboard Server | Python, OpenCV (V4L2), gRPC |
| `flutter/` | Companion App (iOS, Android, macOS) | Flutter, BLoC, Drift, gRPC, WebRTC |
| `web/` | Admin & Camera Calibration Dashboard | Vue 3, TypeScript, Tailwind CSS, gRPC-Web |
| `game_server/` | Remote Multiplayer & Signaling Server | Go, gRPC, GORM |
| `mock_board/` | Hardware-Free Board Simulator | Python, gRPC, HTTP/SSE |
| `proto/` | Remote Multiplayer Protobuf Schema | Protobuf (`remote_game.proto`) |
| `docs/` | Architecture Decision Records (`adr/`) & Plans | Markdown |

## Local Development Without Hardware

You do not need a Raspberry Pi or USB cameras to develop or test the Flutter app or gRPC integrations. Use the built-in `mock_board` simulator:

```bash
# Run the mock board (gRPC on :50051, interactive simulator UI on :8080)
python -m mock_board --instant-throw
```

You can then connect the Flutter companion app to `127.0.0.1:50051` (or discover it automatically via mDNS) and click anywhere on the mock dartboard web UI at `http://localhost:8080` to simulate dart throws and retrieval (`OVERMOTION_DETECTED`).

## Protobuf Single Source of Truth

`service/service.proto` is the single source of truth for the board vision & calibration gRPC API. **Never duplicate `service/service.proto` manually.**

- **Web (`web/`)**: Run `npm run proto` inside `web/` (or build via `default.nix`).
- **Flutter (`flutter/`)**: Run `./generate_proto_dart.sh` from the repository root.
- **Python (`service/`)**: Generated via `grpc_tools.protoc` / `default.nix`.

## Running Tests

### Python (CV Server & Mock Board)
```bash
pytest
```

### Flutter Companion App
```bash
cd flutter
flutter test
```

To run the multi-resolution layout audit (`MainPage`, `NewGameCreator`, `PlayerStatistics` across phone portrait/landscape, tablet, and Full HD tablet viewports) and optionally export PNG screenshots for visual inspection:
```bash
cd flutter
# Overflow check only (also runs as part of `flutter test`)
flutter test test/responsive_layout_audit_test.dart

# Overflow check + PNG screenshot export
AUDIT_SCREENSHOT_DIR=/tmp/treble-audit flutter test test/responsive_layout_audit_test.dart
```

### Go Remote Game Server
```bash
cd game_server
go test ./...
```

### Web Admin Dashboard
```bash
cd web
npm install
npm run build
```

## Regenerating README Screenshots

- **Flutter Companion App (`1920×1080`)**: Build and run [flutter/lib/demo_main.dart](flutter/lib/demo_main.dart) (`flutter build linux --debug -t lib/demo_main.dart` or `macos` and run the built binary). It discovers the board on the network via mDNS (or uses `TREBLE_BOARD_HOST` / `TREBLE_BOARD_PORT`) and writes `flutter-*.png` files to `TREBLE_SCREENSHOT_DIR` (or the system temp directory).
- **Web Admin Dashboard**: Point `WEB_URL` at a running board (e.g. `http://<board-ip>:8080`) or start the Vite dev server (`cd web && npm run dev -- --port 3000`), launch headless Chrome with `--remote-debugging-port=9222`, and run `node scripts/screenshots/capture_web.mjs`.

## Pull Request Guidelines

1. Keep changes focused and include tests for new behavior or bug fixes.
2. Do not commit generated build artifacts (`web/dist`, `web/node_modules`, `flutter/build`, `result`).
3. Do not include real personal names or sensitive host/network credentials in tests, fixtures, or screenshots.
4. Reference relevant ADRs in `docs/adr/` if your change affects cross-component architecture.
