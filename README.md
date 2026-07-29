# Treble

Computer Vision Dartboard Scoring gRPC server designed for Raspberry Pi.

## Features
- **Computer Vision**: Tracks dartboard hits using camera capture (OpenCV V4L2) and PCA line detection.
- **gRPC API**: Stream live scores and configure camera positions remotely.
- **mDNS / Zeroconf**: Auto-broadcasts `_grpc._tcp.local.` service on port 50051 for easy discoverability.
- **Nix & NixOS**: Package, devShell, and NixOS systemd module provided for effortless deployment on Raspberry Pi.

## Quick Start (Nix)

### Building with Nix
```bash
nix-build default.nix
./result/bin/treble 0 2
```

### Running with Nix Flakes
```bash
nix run . -- 0 2
```

### Development Shell
```bash
nix-shell
```

## Running as a NixOS Service on Raspberry Pi

Add the flake input or import `nixos-module.nix` in your NixOS configuration:

```nix
{
  imports = [
    ./nixos-module.nix
  ];

  services.treble = {
    enable = true;
    cameras = [ 0 2 ]; # /dev/video0 and /dev/video2
    openFirewall = true;
  };
}
```

## Environment Variables

| Variable | Description | Default |
|---|---|---|
| `TREBLE_CONFIG_DIR` | Path to store camera matrices and calibration JSON | `~/.treble` |
| `TREBLE_DEBUG_DIR` | Path to store debug frames | `~/treble` |
| `TREBLE_CAMERA_WIDTH` | Frame width | `1280` |
| `TREBLE_CAMERA_HEIGHT` | Frame height | `720` |
