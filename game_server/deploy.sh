#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Treble Game Server Remote Deployment Script
# Deploys Go Game Server and Caddy TLS Proxy via Docker Compose over SSH
# ==============================================================================

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Configuration
TARGET_HOST="${1:-}"
REMOTE_DIR="${2:-treble_game_server}"

# Color formatting
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

if [ -z "${TARGET_HOST}" ]; then
  echo -e "${RED}Error: Target host is required.${NC}"
  echo "Usage: $0 <user@host> [remote_directory]"
  echo "Example: $0 root@game.mydomain.com treble_game_server"
  exit 1
fi

echo -e "${BLUE}==> Deploying Treble Game Server to ${TARGET_HOST}:${REMOTE_DIR}${NC}"

# 1. Pre-flight checks on remote host
echo -e "\n${YELLOW}[1/4] Checking remote host dependencies (SSH, Docker, Compose)...${NC}"
ssh "${TARGET_HOST}" bash -s <<EOF
set -euo pipefail

if ! command -v docker &>/dev/null; then
  echo "Error: 'docker' is not installed on remote host." >&2
  exit 1
fi

if ! docker compose version &>/dev/null && ! command -v docker-compose &>/dev/null; then
  echo "Error: 'docker compose' plugin or 'docker-compose' binary is not installed on remote host." >&2
  exit 1
fi

mkdir -p "${REMOTE_DIR}"
echo "Remote host dependencies verified."
EOF

# 2. Sync game server files
echo -e "\n${YELLOW}[2/4] Synchronizing files to ${TARGET_HOST}:${REMOTE_DIR}...${NC}"
rsync -avz --progress \
  --exclude 'data' \
  --exclude '*.db' \
  --exclude '*.sqlite' \
  --exclude '.git' \
  --exclude '.env' \
  --exclude 'bin' \
  "${SCRIPT_DIR}/" "${TARGET_HOST}:${REMOTE_DIR}/"

# 3. Setup remote .env file if missing
echo -e "\n${YELLOW}[3/4] Checking remote environment configuration...${NC}"
ssh "${TARGET_HOST}" bash -s <<EOF
set -euo pipefail
cd "${REMOTE_DIR}"

if [ ! -f .env ]; then
  echo "No .env found on remote host. Initializing from .env.example..."
  cp .env.example .env
  
  # Auto-generate a secure random 32-character JWT secret
  RANDOM_SECRET=\$(head -c 32 /dev/urandom | base64 | tr -dc 'a-zA-Z0-9' | head -c 32)
  sed -i "s/JWT_SECRET=.*/JWT_SECRET=\${RANDOM_SECRET}/" .env
  
  echo -e "\033[1;33m[!] Created initial .env with generated JWT secret.\033[0m"
  echo -e "\033[1;33m[!] Please verify GAME_SERVER_DOMAIN and ACME_EMAIL in \${REMOTE_DIR}/.env on the remote server!\033[0m"
else
  echo "Found existing remote .env configuration."
fi
EOF

# 4. Build and start containers
echo -e "\n${YELLOW}[4/4] Building and starting containers via Docker Compose...${NC}"
ssh "${TARGET_HOST}" bash -s <<EOF
set -euo pipefail
cd "${REMOTE_DIR}"

# Determine docker compose invocation
COMPOSE_CMD="docker compose"
if ! docker compose version &>/dev/null; then
  COMPOSE_CMD="docker-compose"
fi

echo "Pulling base images and rebuilding stack..."
\${COMPOSE_CMD} pull --ignore-pull-failures || true
\${COMPOSE_CMD} up -d --build

echo "Waiting for services to report healthy..."
for i in {1..20}; do
  STATUS=$(${COMPOSE_CMD} ps --format '{{.Service}}: {{.Health}}' 2>/dev/null || true)
  if echo "${STATUS}" | grep -q "game-server: healthy"; then
    echo "Treble Game Server gRPC service is healthy!"
    break
  fi
  sleep 1
done

# Verify HTTP status & health endpoint inside container
if ${COMPOSE_CMD} exec -T game-server wget -qO- http://127.0.0.1:8080/health &>/dev/null; then
  echo "Treble Game Server HTTP status page and /health endpoint verified operational!"
fi

echo -e "\n--- Container Status ---"
${COMPOSE_CMD} ps

echo -e "\n--- Recent Service Logs ---"
${COMPOSE_CMD} logs --tail=20
EOF

echo -e "\n${GREEN}==> Deployment completed successfully!${NC}"
echo -e "Web Status Dashboard: ${BLUE}https://\$(ssh ${TARGET_HOST} \"grep '^GAME_SERVER_DOMAIN=' ${REMOTE_DIR}/.env 2>/dev/null | cut -d= -f2 || echo '<your-domain>'\")${NC}"
echo -e "Follow live logs with: ${BLUE}ssh ${TARGET_HOST} 'cd ${REMOTE_DIR} && docker compose logs -f'${NC}"
