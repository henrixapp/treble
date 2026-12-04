<p align="left">
  <img src="assets/treble-icon.svg" alt="Treble Logo" width="64" height="64" />
</p>

# Treble

**Open-source, zero-touch steel-tip dart scoring powered by multi-camera edge computer vision.**

[![License: MIT](https://img.shields.io/badge/License-MIT-cyan.svg)](LICENSE)

Treble turns a standard steel-tip dartboard, a Raspberry Pi, and USB cameras into an automated scoring system. It combines a Python computer vision gRPC server, a cross-platform Flutter companion app, a Vue 3 web admin & calibration dashboard, a Go remote multiplayer server, and a hardware-free mock board simulator.

This repository was mostly written with LLMs, feel free to adapt it to your needs and contribute back changes.

---

## Screenshots

### Flutter Companion App

| Live X01 Match & Checkout Hints | New Match Setup |
| :---: | :---: |
| ![Live X01 Match](assets/screenshots/flutter-live-match.png) | ![New Match Setup](assets/screenshots/flutter-new-game.png) |

| Player Telemetry & Dispersion Heatmap | In-App Camera Calibration & Wireframe |
| :---: | :---: |
| ![Player Statistics](assets/screenshots/flutter-player-stats.png) | ![In-App Camera Calibration](assets/screenshots/flutter-calibration.png) |

### Web Admin & Calibration Dashboard

| Live 2D Scoreboard | 40-Point Camera Calibration | Multi-Camera Diagnostic Grid |
| :---: | :---: | :---: |
| ![Web Admin Scoreboard](assets/screenshots/web-scoreboard.png) | ![Web Admin Calibration](assets/screenshots/web-calibration.png) | ![Web Admin Cameras](assets/screenshots/web-cameras.png) |

---

## Ecosystem & Features

- **Computer Vision Board Server (`service/`)**:
  - Multi-camera V4L2 capture on Raspberry Pi with PCA line detection and 3D triangulation.
  - Streams live `SingleDartScore` events and `SystemStatus` updates over gRPC (`:50051`) with mDNS/Zeroconf (`_grpc._tcp.local.`) discovery.
  - Detects dart retrieval (`OVERMOTION_DETECTED`) so turns auto-commit hands-free.
- **Flutter Companion App (`flutter/`)**:
  - Cross-platform client (iOS, Android, macOS, Linux, Windows) built with BLoC and Drift.
  - Supports **X01** (301/501/701/1001 with Single/Double/Master In & Out), **Cricket**, **Half-It**, **Checkout Practice**, and **Aim Assessment**.
  - Automatic throw ingestion, single-dart slot correction keypad, checkout path hints, and player telemetry with throw dispersion heatmaps.
  - In-app camera calibration with auto-detection, CW/CCW label rotation, outer/treble ring filtering, and live projected wireframe verification.
  - Remote multiplayer with P2P WebRTC dual-track video streaming (player + board feeds).
- **Web Admin Dashboard (`web/`)**:
  - Vue 3 + TypeScript + Tailwind CSS interface communicating over gRPC-Web.
  - **Camera Corner Calibrator**: 40-point (outer double & treble ring) `solvePnP` alignment with auto-detection, live wireframe projection, and zoom/loupe controls.
  - **Live Scoreboard, Camera Feeds, CV Debug Pipeline, and Dataset Review** views.
- **Remote Multiplayer Server [Beta] (`game_server/`)**:
  - Go backend with 6-character Match Codes, replicated turn relay, GORM persistence, and WebRTC signaling (`proto/remote_game.proto`).
- **Mock Board Simulator (`mock_board/`)**:
  - Hardware-free Python gRPC + HTTP/SSE simulator for developing and testing without a Raspberry Pi or cameras.
- **Nix & NixOS (`flake.nix`, `nixos-module.nix`)**:
  - Reproducible Nix packages (`treble`, `treble-web`, `treble-mock-board`, `treble-full`) and a NixOS module with automated Nginx + gRPC-Web proxying.

---

## Architecture

```text
+----------------------------------+         +----------------------------------+
|     Remote Game Server (Go)      |         |     Remote Flutter Peer(s)       |
| game_server/ (:50052 / :443 TLS) |         |   Companion App + Local Board    |
| Lobbies, Turn Relay, GORM, Caddy |         |                                  |
+----------------+-----------------+         +----------------+-----------------+
                 ^                                            ^
                 | gRPC (:50052 / TLS)                        | WebRTC P2P
                 | Auth, Turn Relay & Signaling               | Player & Board Video
                 v                                            v
+----------------+--------------------------------------------+-----------------+
|                            Flutter Companion App                              |
|        iOS / Android / Desktop (BLoC, Drift, Local Game Engines)              |
+----------------+--------------------------------------------------------------+
                 |                           +----------------------------------+
        gRPC (HTTP/2 :50051, mDNS)           |     Browser (Vue 3 Admin UI)     |
        + MJPEG Stream (:8082)               |  TypeScript + Tailwind + gRPC-Web|
                 |                           +----------------+-----------------+
                 |                                            |
                 |                                 HTTP / gRPC-Web (:8080)
                 |                                            v
                 |                           +----------------------------------+
                 |                           |   Nginx + treble-grpc-web-proxy  |
                 |                           |  Serves static UI & proxies RPCs |
                 |                           +----------------+-----------------+
                 |                                            |
                 v                                            v
+-------------------------------------------------------------------------------+
|                     Treble Python CV Server (Port 50051)                      |
|     Multi-camera V4L2 capture, line detection, triangulation, MJPEG, mDNS     |
+-------------------------------------------------------------------------------+
```

---

## Quick Start

### 1. Hardware-Free Development (`mock_board`)

Test the Flutter app and gRPC streams without physical cameras or a Raspberry Pi:

```bash
python -m mock_board --instant-throw
```

- **gRPC Server**: `127.0.0.1:50051` (auto-advertised via mDNS as `TrebleMockBoard`)
- **Interactive Simulator Web UI**: `http://localhost:8080` (click on the board to simulate throws and dart retrieval)

### 2. CV Server Backend (Nix)

```bash
# Build and run with nix-build
nix-build default.nix
./result/bin/treble 0 2 4 6

# Or with Nix Flakes (CV server only, or full stack with Nginx + Web UI)
nix run .#treble -- 0 2 4 6
nix run .#treble-full -- 0 2 4 6
```

Enter the development shell with:

```bash
nix-shell
```

### 3. Web Admin Dashboard (`web/`)

```bash
# Build static production assets via Nix
nix build .#treble-web

# Or run the local Vite dev server
cd web
npm install
npm run dev
```

### 4. Flutter Companion App (`flutter/`)

```bash
cd flutter
flutter pub get
flutter run
```

### 5. Remote Game Server (`game_server/`)

See [game_server/DEPLOY.md](game_server/DEPLOY.md) for full server configuration, TLS/Caddy setup, and Docker Compose deployment:

```bash
cd game_server
cp .env.example .env
docker compose up -d
```

---

## Deploying on Raspberry Pi (NixOS)

See [DEPLOY.md](DEPLOY.md) for full Raspberry Pi deployment instructions, auto-start, and failure recovery.

Import `nixos-module.nix` or use the flake output `nixosModules.default` in your NixOS configuration:

```nix
{ pkgs, ... }: {
  imports = [
    ./nixos-module.nix
  ];

  services.treble = {
    enable = true;
    cameras = [ 0 2 4 6 ]; # Reads /dev/video0, /dev/video2, /dev/video4, /dev/video6
    openFirewall = true;

    # Serve Vue Admin UI via Nginx & proxy gRPC-Web
    webClient = {
      enable = true;
      port = 8080; # Accessible at http://<pi-ip>:8080
    };
  };
}
```

---

## Environment Variables

| Variable | Description | Default |
|---|---|---|
| `TREBLE_CONFIG_DIR` | Directory for camera calibration matrices & JSON | `~/.treble` |
| `TREBLE_DEBUG_DIR` | Directory for debug frame images | `~/treble` |
| `TREBLE_CAMERA_WIDTH` | Frame capture width | `1280` |
| `TREBLE_CAMERA_HEIGHT` | Frame capture height | `720` |
| `TREBLE_OVERMOTION_TIME` | Overmotion pause duration (seconds) | `4.0` |
| `TREBLE_BOARD_NAME` | Human-friendly Board Server name advertised via mDNS | `TrebleServer (<hostname>)` |

---
## Recommended Hardware

Should work with any fixed-camera setup, I printed this version: https://makerworld.com/de/models/1978406-new-autodarts-metal-version

## Contributing & License

- See [CONTRIBUTING.md](CONTRIBUTING.md) for repository layout, protobuf code generation (`service/service.proto` is the single source of truth), and test commands.
- Licensed under the [MIT License](LICENSE).
