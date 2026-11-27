#!/usr/bin/env bash
set -euo pipefail

# Configuration with defaults
TARGET_HOST="${1:-henrik@raspberrypi}"
CAMERAS="${2:-0 2 4 6}"
REMOTE_DIR="${REMOTE_DIR:-treble}"
PACKAGE="${PACKAGE:-treble-full}" # 'treble-full' (UI + Proxy + CV) or 'treble' (CV only)

# Color helpers
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}==> Deploying Treble to ${TARGET_HOST}:${REMOTE_DIR}${NC}"
echo -e "${BLUE}==> Target cameras: ${CAMERAS}${NC}"

# 1. Halt running services and clean up lingering processes on remote host
echo -e "\n${YELLOW}[1/5] Halting running services on remote host...${NC}"
ssh "${TARGET_HOST}" bash -s <<EOF
set -euo pipefail

echo "Stopping systemd service treble (if active)..."
sudo systemctl stop treble 2>/dev/null || true
sudo systemctl stop treble-grpc-web-proxy 2>/dev/null || true
sudo systemctl stop nginx 2>/dev/null || true

echo "Terminating any lingering Treble and Nginx processes..."
sudo pkill -TERM -f treble-full 2>/dev/null || true
sudo pkill -TERM -f treble 2>/dev/null || true
sudo pkill -TERM -f treble-grpc-web-proxy 2>/dev/null || true
sudo pkill -TERM -f "nginx.*nginx_treble" 2>/dev/null || true

sleep 1

# Force kill if any are still alive
sudo pkill -KILL -f treble-full 2>/dev/null || true
sudo pkill -KILL -f treble 2>/dev/null || true
sudo pkill -KILL -f treble-grpc-web-proxy 2>/dev/null || true
sudo pkill -KILL -f "nginx.*nginx_treble" 2>/dev/null || true

# Force free ports 8080, 8081, 50051 if fuser is present
if command -v fuser &>/dev/null; then
  sudo fuser -k -9 8080/tcp 8081/tcp 50051/tcp 2>/dev/null || true
fi

# Clean up stale Nginx PID file
rm -f /tmp/nginx_treble.pid

# Wait until ports 8080, 8081, 50051 are completely freed
for port in 8080 8081 50051; do
  for i in {1..10}; do
    if command -v ss &>/dev/null; then
      if ! ss -tlpn | grep -qE "(:\${port}\\b)"; then
        break
      fi
    else
      break
    fi
    echo "Waiting for port \${port} to be released..."
    sleep 0.5
  done
done

echo "All services halted and ports freed."
EOF

# 2. Sync code to Raspberry Pi
echo -e "\n${YELLOW}[2/5] Syncing source code via rsync...${NC}"
rsync -avz --progress --delete \
  --exclude 'rasp' \
  --exclude 'flutter' \
  --exclude '.git' \
  --exclude 'node_modules' \
  --exclude 'web/dist' \
  --exclude 'web/node_modules' \
  --exclude 'result' \
  --exclude '.scratch' \
  --exclude 'debug' \
  ./ "${TARGET_HOST}:${REMOTE_DIR}/"

# 3. Build on the Pi using Nix & install systemd service
echo -e "\n${YELLOW}[3/5] Building ${PACKAGE} with Nix on remote host...${NC}"
ssh "${TARGET_HOST}" bash -s <<EOF
set -euo pipefail

# Ensure nix is in PATH
if [ -f "\$HOME/.nix-profile/etc/profile.d/nix.sh" ]; then
  source "\$HOME/.nix-profile/etc/profile.d/nix.sh"
elif [ -f "/nix/var/nix/profiles/default/etc/profile.d/nix.sh" ]; then
  source "/nix/var/nix/profiles/default/etc/profile.d/nix.sh"
fi

export PATH="\$HOME/.nix-profile/bin:/nix/var/nix/profiles/default/bin:\$PATH"

if ! command -v nix &>/dev/null; then
  echo -e "${RED}Error: Nix is not installed or not in PATH on \$(hostname)${NC}" >&2
  exit 1
fi

cd "${REMOTE_DIR}"
echo "Building .#${PACKAGE} via Nix flakes..."
# Remove any existing result link or directory to avoid symlink collisions
rm -rf result
nix --extra-experimental-features 'nix-command flakes' build ".#${PACKAGE}" -o result
EOF

echo -e "\n${YELLOW}[4/5] Configuring systemd service on remote host...${NC}"
ssh "${TARGET_HOST}" bash -s <<EOF
set -euo pipefail

REMOTE_USER="\$(whoami)"
REMOTE_HOME="\$HOME"
FULL_PATH="\$REMOTE_HOME/${REMOTE_DIR}"

# Ensure required directories exist
mkdir -p "\$REMOTE_HOME/.treble"
mkdir -p "\$REMOTE_HOME/treble/debug"

# Ensure stale PID file is absent before start
rm -f /tmp/nginx_treble.pid

# Generate systemd unit file
echo "Writing /etc/systemd/system/treble.service..."
sudo tee /etc/systemd/system/treble.service > /dev/null <<UNIT
[Unit]
Description=Treble CV Dartboard Scoring Server
After=network.target

[Service]
Type=simple
User=\$REMOTE_USER
Group=video
SupplementaryGroups=video
WorkingDirectory=\$FULL_PATH
Environment=TREBLE_CONFIG_DIR=\$REMOTE_HOME/.treble
Environment=TREBLE_DEBUG_DIR=\$REMOTE_HOME/treble/debug

# Execute the Nix build binary
ExecStart=\$FULL_PATH/result/bin/${PACKAGE} ${CAMERAS}

# Auto-restart on failure and crash
Restart=always
RestartSec=5s

# Avoid crash looping if camera hardware is completely unavailable
StartLimitIntervalSec=60s
StartLimitBurst=5

[Install]
WantedBy=multi-user.target
UNIT

# Reload systemd, enable service on boot, and restart it
echo "Reloading systemd and restarting treble..."
sudo systemctl daemon-reload
sudo systemctl enable treble
sudo systemctl restart treble
EOF

# 5. Verify service status
echo -e "\n${YELLOW}[5/5] Verifying service status...${NC}"
ssh "${TARGET_HOST}" bash -s <<EOF
set -euo pipefail
for i in {1..10}; do
  if systemctl is-active treble &>/dev/null; then
    break
  fi
  sleep 1
done
systemctl is-active treble
sudo systemctl status treble --no-pager
EOF

echo -e "\n${GREEN}==> Deployment completed successfully!${NC}"
echo -e "Follow live logs with: ${BLUE}ssh ${TARGET_HOST} 'journalctl -u treble -f'${NC}"
