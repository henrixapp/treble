<p align="left">
  <img src="assets/treble-icon.svg" alt="Treble Logo" width="64" height="64" />
</p>

# Treble

Computer Vision Dartboard Scoring gRPC server designed for Raspberry Pi, with a React + TypeScript Admin Web Dashboard.

## Features
- **Computer Vision**: Tracks dartboard hits using camera capture (OpenCV V4L2) and PCA line detection.
- **gRPC API**: Stream live scores and configure camera positions remotely over gRPC.
- **Admin Web Dashboard**:
  - **Live Scoreboard & 2D Board Visualizer**: Real-time dart hit coordinates plotted on an interactive dartboard canvas.
  - **Camera Corner Calibrator**: Click & drag 20 reference points on live camera snapshots to calibrate camera PnP matrices.
  - **Multi-Camera Feeds**: Live diagnostic status and snapshot view for connected cameras.
- **mDNS / Zeroconf**: Auto-broadcasts `_grpc._tcp.local.` service on port 50051 for easy discoverability.
- **Nix & NixOS**: Native flake packages for backend (`treble`), web client (`treble-web`), and a NixOS module with automated Nginx gRPC-Web proxying.

---

## Quick Start (Nix & Development)

### 1. Build Server Backend
```bash
nix-build default.nix
./result/bin/treble 0 2
```
or with Flakes:
```bash
nix run .#treble -- 0 2
```

### 2. Build Web Client (React + TypeScript)
```bash
# Build static web production assets via Nix
nix build .#treble-web

# Or run local development server
cd web
npm install
npm run dev
```

### 3. Development Shell
```bash
nix-shell
```

---

## Deploying on Raspberry Pi (NixOS)

See [DEPLOY.md](DEPLOY.md) for full deployment instructions, configuration options, auto-start, and failure recovery.

Import `nixos-module.nix` or use the flake output `nixosModules.default` in your NixOS configuration:

```nix
{ pkgs, ... }: {
  imports = [
    ./nixos-module.nix
  ];

  services.treble = {
    enable = true;
    cameras = [ 0 2 ]; # Reads /dev/video0 and /dev/video2
    openFirewall = true;

    # Serve React Admin UI via Nginx & proxy gRPC-Web
    webClient = {
      enable = true;
      port = 8080; # Accessible at http://<pi-ip>:8080
    };
  };
}
```

---

## Architecture & Web Proxying

```
+--------------------------------------------------------------------+
|                         Browser (Client)                           |
|  React + TypeScript + Canvas + @connectrpc/connect-web             |
+--------------------------------------------------------------------+
                                 | gRPC-Web (HTTP/1.1 or HTTP/2)
                                 v
+--------------------------------------------------------------------+
|                       Nginx Proxy (Port 8080)                      |
|  - Serves static React web assets                                  |
|  - Proxies /app.henrix.treble.server.TrebleService/ to 127.0.0.1:50051
+--------------------------------------------------------------------+
                                 | gRPC (HTTP/2 binary protobuf)
                                 v
+--------------------------------------------------------------------+
|                   Treble Python Backend                     |
|  - gRPC TrebleService listening on port 50051                      |
+--------------------------------------------------------------------+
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
