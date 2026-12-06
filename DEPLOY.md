# Deploying Treble

This guide details deployment of Treble services:
- **Raspberry Pi Vision Server**: CV camera capture and local board scoring (detailed below).
- **Online Game Server**: For remote multiplayer, matchmaking, and WebRTC streaming, see the **[Treble Game Server Deployment Guide](game_server/DEPLOY.md)**.

---

## Raspberry Pi Vision Server Deployment

This section details how to deploy the Treble CV Server to a Raspberry Pi with **automatic start on boot** and **automatic restart on failure** using systemd.

It covers:
1. **[Raspberry Pi OS (Debian) & Ubuntu](#part-1-raspberry-pi-os-debian--ubuntu-deployment)** (Standard setup with native systemd and Nix builds)
2. **[NixOS Deployment](#part-2-nixos-on-raspberry-pi)** (Full declarative NixOS system)
3. **[Operations, Logs & Remote Inspection](#part-3-operations--service-management)**
4. **[Verifying Auto-Start & Fault Tolerance](#part-4-verifying-auto-start--crash-recovery)**

---

## Part 1: Raspberry Pi OS (Debian) & Ubuntu Deployment

If your Raspberry Pi runs standard **Raspberry Pi OS (Bookworm/Debian)** or **Ubuntu**, the server is managed via a native systemd unit file while application dependencies and binaries are built cleanly through Nix.

### 1. One-Command Automated Deployment (`deploy_rpi.sh`)

A deployment script is provided at [`deploy_rpi.sh`](deploy_rpi.sh) that synchronizes code, compiles dependencies via Nix, configures the systemd service, and enables auto-start:

```bash
# Basic deployment (defaults to henrik@raspberrypi and cameras 0 2 4 6):
./deploy_rpi.sh

# Or specify custom host and camera IDs:
./deploy_rpi.sh user@raspberrypi "0 2 4 6"
```

#### What `deploy_rpi.sh` does automatically:
1. **Halts running services and frees ports** (`systemctl stop treble`, terminates lingering processes, and releases ports 8080/8081/50051).
2. **Syncs the application** to `~/treble/` on the Pi via `rsync`, excluding unnecessary build folders and artifacts (`rasp`, `flutter`, `web/dist`, etc.).
3. **Builds the application with Nix** directly on the Pi architecture:
   ```bash
   nix --extra-experimental-features 'nix-command flakes' build .#treble-full -o result
   ```
4. **Generates `/etc/systemd/system/treble.service`** with auto-restart resilience (`Restart=always`, `RestartSec=5s`) and video hardware permissions.
5. **Reloads systemd, enables service on boot, and verifies service status**.

---

### 2. Manual Step-by-Step Setup (Raspberry Pi OS / Ubuntu)

If you prefer to perform or inspect the steps manually:

#### Step 1: Sync source code to the Pi
```bash
rsync -avz --progress --delete \
  --exclude 'rasp' \
  --exclude 'flutter' \
  --exclude '.git' \
  --exclude 'node_modules' \
  --exclude 'web/dist' \
  --exclude 'web/node_modules' \
  --exclude 'result' \
  ./ henrik@raspberrypi:treble/
```

#### Step 2: Build dependencies with Nix on the Pi
Connect to the Pi and build the full stack (Nginx, gRPC-Web proxy, and CV server):
```bash
ssh henrik@raspberrypi
cd ~/treble
rm -rf result
nix --extra-experimental-features 'nix-command flakes' build .#treble-full -o result
```

#### Step 3: Create the systemd service
Create `/etc/systemd/system/treble.service`:
```bash
sudo tee /etc/systemd/system/treble.service <<UNIT
[Unit]
Description=Treble CV Dartboard Scoring Server
After=network.target

[Service]
Type=simple
User=henrik
Group=video
SupplementaryGroups=video
WorkingDirectory=/home/henrik/treble
Environment=TREBLE_CONFIG_DIR=/home/henrik/.treble
Environment=TREBLE_DEBUG_DIR=/home/henrik/treble/debug

# Run the Nix-built binary with camera device IDs
ExecStart=/home/henrik/treble/result/bin/treble-full 0 2 4 6

# Auto-restart on failure and crash
Restart=always
RestartSec=5s

# Avoid crash looping if camera hardware is completely unavailable
StartLimitIntervalSec=60s
StartLimitBurst=5

[Install]
WantedBy=multi-user.target
UNIT
```

#### Step 4: Enable and start the service
```bash
sudo systemctl daemon-reload
sudo systemctl enable treble
sudo systemctl restart treble
sudo systemctl status treble
```

---

## Part 2: NixOS on Raspberry Pi

If your Raspberry Pi runs **NixOS**, you can build ready-to-flash SD card images for **Raspberry Pi 4** (`rpi4`) and **Raspberry Pi 5** (`rpi5`) directly from [`flake.nix`](flake.nix), or update an already-booted Board Server declaratively via `nixos-rebuild`.

### 1. Prerequisites on an `x86_64` Workstation

The SD images target `aarch64-linux` so Python computer vision packages (`opencv4`, `scipy`, `scikit-learn`, `grpcio`) use binary caches instead of cross-compiling. If you build on an `x86_64` Linux machine, ensure QEMU `aarch64` `binfmt` emulation and Nix `extra-platforms` are enabled:

```bash
# Example on Ubuntu/Debian:
sudo apt-get install -y qemu-user-static binfmt-support

# Add to /etc/nix/nix.custom.conf (then restart nix-daemon):
# extra-platforms = aarch64-linux
# trusted-users = root <your-username>   # needed so --accept-flake-config uses nixos-raspberrypi.cachix.org
```

### 2. Build the Flashable SD Card Image

Build the compressed `.img.zst` image for your Raspberry Pi model (pass `--accept-flake-config` to use the `nixos-raspberrypi` Cachix binary cache for prebuilt Pi 4/5 kernels):

```bash
# Raspberry Pi 4:
nix --accept-flake-config build .#packages.aarch64-linux.rpi4-image

# Raspberry Pi 5:
nix --accept-flake-config build .#packages.aarch64-linux.rpi5-image
```

The built image is located at `result/sd-image/*.img.zst`.

### 3. Flash to an SD Card

You can flash the `.img.zst` directly with **Raspberry Pi Imager**, **caligula**, or `zstdcat` + `dd` (replace `/dev/sdX` with your SD card device — **double-check the device path**):

```bash
zstdcat result/sd-image/*.img.zst | sudo dd of=/dev/sdX bs=4M status=progress conv=fsync
```

### 4. First Boot & SSH Key Provisioning

Plug the Raspberry Pi into Ethernet and power it on. On first boot:
- **Hostname / mDNS**: `treble.local` (via `services.avahi`)
- **SSH user**: `pi`
- **Default password**: `treble`
- **Web Admin UI**: `http://treble.local:8080`

Install your SSH public key from your workstation and lock the default password once key login is verified:

```bash
# Zero-prompt via Nix (bundles openssh + sshpass):
nix run .#install-ssh-key

# Or run the standalone script directly:
./scripts/install-ssh-key.sh
```

Useful options:
- `--reset-host-key`: clears an existing `~/.ssh/known_hosts` entry for `treble.local` (helpful after re-flashing an SD card).
- `--host pi@<ip>` / `--key ~/.ssh/id_ed25519.pub`: specify a custom host or public key.
- `--keep-password`: keep password login active instead of locking `pi`'s password (`sudo passwd -l pi`).

If you want to switch to Wi-Fi after SSH provisioning, configure it with `NetworkManager`:

```bash
ssh pi@treble.local "sudo nmcli device wifi connect '<SSID>' password '<PASSWORD>'"
```

### 5. Updating a Running NixOS Board Server

After bootstrapping SSH, you can deploy configuration updates with `nixos-rebuild` (using `rpi4` or `rpi5`):

```bash
# On the Pi (from a checkout of this repo):
sudo nixos-rebuild switch --accept-flake-config --flake .#rpi4   # or .#rpi5

# Or from your workstation via SSH (building on the Pi):
nix run nixpkgs#nixos-rebuild -- switch \
  --accept-flake-config \
  --flake .#rpi4 \
  --target-host pi@treble.local \
  --sudo \
  --build-host pi@treble.local
```

---

## Part 3: Operations & Service Management

### Check Service Status
```bash
systemctl status treble
```

### Follow Logs in Real Time
```bash
# Follow application & proxy logs via systemd journal
journalctl -u treble -f

# Follow Nginx HTTP access logs
tail -f /tmp/nginx_treble_access.log
```

### Remote Inspection via SSH (From your Host Machine)
You can inspect the Raspberry Pi without launching an interactive session:

```bash
# Stream live logs
ssh henrik@raspberrypi "journalctl -u treble -f"

# Check service status
ssh henrik@raspberrypi "systemctl status treble"

# Inspect camera devices
ssh henrik@raspberrypi "v4l2-ctl --list-devices"
```

### Restart or Stop Service
```bash
sudo systemctl restart treble
sudo systemctl stop treble
```

---

## Part 4: Verifying Auto-Start & Crash Recovery

### 1. Auto-Start on Boot
Reboot the Raspberry Pi:
```bash
sudo reboot
```
After the Pi powers back up, verify that systemd started the service automatically:
```bash
systemctl is-active treble
# Output: active
```

### 2. Auto-Restart on Crash (Fault Tolerance)
Simulate an unexpected crash by killing the process with `SIGKILL`:
```bash
sudo kill -9 $(pgrep -f treble-full || pgrep -f treble)
```
Wait 5 seconds and inspect the service status:
```bash
systemctl status treble
```
You will see that systemd detected the non-zero/killed status and restarted the process:
```
Active: active (running) ...
treble.service: Scheduled restart job, restart counter is at 1.
treble.service: Started Treble CV Dartboard Scoring Server.
```

---

## Part 5: Troubleshooting

* **Camera Device Permissions**:
  OpenCV requires access to `/dev/video*`. Ensure the running user belongs to the `video` group:
  ```bash
  groups henrik
  # Must contain 'video'
  ```
* **Camera IDs Shifted**:
  USB cameras can re-order upon reboot. Verify camera indices with:
  ```bash
  v4l2-ctl --list-devices
  ```
* **Open Firewall Ports**:
  Ensure ports are accessible across the local network:
  - `50051`: gRPC Service
  - `8080`: Web Admin Dashboard & gRPC-Web Proxy
  - `5353/udp`: mDNS / Zeroconf broadcast
