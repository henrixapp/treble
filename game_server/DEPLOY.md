# Deploying Treble Game Server

This guide details how to deploy the authoritative Go Game Server (`treble-game-server`) with **automated TLS encryption (Let's Encrypt)**, **health monitoring**, and **persistent storage** using Docker Compose and Caddy.

---

## Architecture Overview

```
                      Internet / Cellular Networks
                                  │
                                  ▼
                     ┌─────────────────────────┐
                     │   Caddy Reverse Proxy   │ (Ports 80, 443, 50052)
                     │    Automatic Let's      │
                     │  Encrypt TLS & HTTP/2   │
                     └────────────┬────────────┘
                        │                   │
      gRPC / HTTP/2     │                   │  Web Browser / Monitoring
      (port 50052)      ▼                   ▼  (port 8080)
                     ┌─────────────────────────┐
                     │ Treble Go Game Server   │
                     │  • gRPC Engine & Auth   │ (Port 50052)
                     │  • WebRTC Signaling     │
                     │  • Web Status Dashboard │ (Port 8080)
                     │  • /health JSON API     │
                     │  • grpc.health.v1 API   │
                     └────────────┬────────────┘
                                  │
                                  ▼
                     ┌─────────────────────────┐
                     │ Persistent Docker Vol   │
                     │  /data/treble_game.db   │ (Pure Go SQLite)
                     └─────────────────────────┘
```

The game server is fully containerized and uses:
- **Go 1.26+ statically compiled binary** (CGO-free pure Go SQLite via `glebarez/sqlite`).
- **Caddy 2** for automated HTTPS/TLS certificate provisioning, gRPC HTTP/2 proxying over ports 443 and 50052, and HTTP routing to the web status page.
- **Embedded Web Status Page & Health Check** at `/` and `/health` to verify server uptime, database connectivity, and active games directly from any web browser or uptime monitor.
- **gRPC Health Checking Protocol** (`grpc.health.v1`) integrated with Docker container health checks.
- **Docker Compose** for single-command start, automatic restart (`restart: always`), and persistent data volumes.

---

## Prerequisites

1. **A Cloud VPS or Dedicated Server** (e.g. Hetzner, DigitalOcean, AWS EC2, Fly.io) with:
   - Linux (Debian, Ubuntu, AlmaLinux, Arch, NixOS, etc.)
   - Docker Engine & Docker Compose (`docker compose` plugin or `docker-compose` v2)
   - SSH access with public key authentication
2. **A Domain or Subdomain** (e.g. `game.yourdomain.com`):
   - Add an **A** (and/or **AAAA**) DNS record pointing to your server's public IP address.
3. **Open Inbound Firewall Ports**:
   - `80/tcp` (Required by Caddy for ACME HTTP-01 challenge)
   - `443/tcp` (Standard gRPC over HTTPS)
   - `50052/tcp` (Dedicated gRPC port with TLS)

---

## Option 1: Automated One-Command SSH Deployment (`deploy.sh`)

A remote deployment script is provided at [`game_server/deploy.sh`](deploy.sh) that synchronizes code, provisions `.env` with a secure random JWT secret, builds containers, and verifies service health:

```bash
# From your development workstation:
./game_server/deploy.sh user@game.yourdomain.com treble_game_server
```

### What `deploy.sh` does automatically:
1. **Pre-flight Checks**: Verifies SSH connectivity, Docker, and Docker Compose on the remote host.
2. **File Synchronization**: Transfers the game server configuration and source files via `rsync`.
3. **Environment Initialization**: Generates a production `.env` with a cryptographically secure 32-character `JWT_SECRET` if one does not already exist remotely.
4. **Build & Launch**: Runs `docker compose up -d --build` on the target machine.
5. **Health Verification**: Polls the container until the gRPC health probe reports `healthy` and displays active container status and logs.

> [!IMPORTANT]
> If deploying for the first time, SSH into your server after `deploy.sh` finishes to set your public domain name in `treble_game_server/.env`:
> ```bash
> ssh user@game.yourdomain.com
> nano treble_game_server/.env
> # Update GAME_SERVER_DOMAIN=game.yourdomain.com and ACME_EMAIL=admin@yourdomain.com
> docker compose up -d
> ```

---

## Option 2: Manual Step-by-Step Deployment

If you prefer to configure the server manually:

### Step 1: Copy game server files to your server
```bash
rsync -avz --progress \
  --exclude 'data' \
  --exclude '*.db' \
  --exclude '.git' \
  --exclude '.env' \
  ./game_server/ user@game.yourdomain.com:~/treble_game_server/
```

### Step 2: Configure Environment Variables
SSH into the server and create your `.env` configuration:
```bash
ssh user@game.yourdomain.com
cd ~/treble_game_server
cp .env.example .env
nano .env
```

Set the following variables:
```dotenv
# Your public DNS domain
GAME_SERVER_DOMAIN=game.yourdomain.com

# Your email for Let's Encrypt renewal notices
ACME_EMAIL=admin@yourdomain.com

# A secure 32+ character random secret for JWT signing
JWT_SECRET=generate-a-strong-secret-key-here-12345678

# External gRPC TLS port (default: 50052)
PUBLIC_GRPC_PORT=50052

# Disconnect grace period (seconds)
GRACE_WINDOW_SEC=60
```

### Step 3: Launch with Docker Compose
```bash
docker compose up -d --build
```

### Step 4: Verify Service Health
```bash
docker compose ps
```
Both `treble-game-server` and `treble-caddy` should display status `Up` and `(healthy)`.

---

## Web Status Page & Health Monitoring

Once deployed, you can verify your game server operation using any web browser or HTTP monitoring tool:

### 1. Web Status Dashboard (`/`)
Open `https://game.yourdomain.com/` (or `http://localhost/` for local testing) in your web browser.

You will see the Treble Game Server Status Page displaying:
- **System Health Badge**: `Systems Operational` (green) or `Degraded Performance` (red)
- **Server Uptime**: Live elapsed uptime and UTC boot time
- **SQLite Database Health**: Real-time `PingContext` status check
- **Active Traffic**: Live count of active match sessions and staging lobbies
- **gRPC Service Port**: Active port configuration and connection tips for the Flutter companion app

### 2. JSON Health Endpoint (`/health` & `/healthz`)
For automated uptime monitors (e.g., Uptime Kuma, Pingdom, AWS Route 53):

```bash
curl -i https://game.yourdomain.com/health
```

**Healthy Response (HTTP 200 OK):**
```json
{
  "status": "operational",
  "database": "connected",
  "uptime": "1d 4h 12m 30s",
  "uptime_seconds": 101550,
  "active_lobbies": 0,
  "active_sessions": 0,
  "version": "v0.1.0-dev",
  "server_time": "2026-10-18T10:14:22Z"
}
```

**Degraded Response (HTTP 503 Service Unavailable):**
If the SQLite database becomes unresponsive or locked:
```json
{
  "status": "degraded",
  "database": "error: database is locked",
  "uptime": "1d 4h 12m 30s",
  "uptime_seconds": 101550,
  "active_lobbies": 0,
  "active_sessions": 0,
  "version": "v0.1.0-dev",
  "server_time": "2026-10-18T10:14:22Z"
}
```

---

## Connecting Flutter Companion Apps

Players running the Flutter companion app can connect to the deployed game server using either of the following methods:

### Method A: In-App Settings Dialog (Recommended)
1. Open the Flutter companion app.
2. Navigate to **Remote Match** or **Login**.
3. Tap the **Settings (gear)** icon in the top AppBar.
4. Enter your server domain:
   - **Server Domain or IP**: `game.yourdomain.com`
   - **Port**: `443` (or `50052`)
   - **Use TLS (Secure gRPC)**: **ON** (Enabled)
5. Tap **Save**. Settings are persisted across app launches via local device storage.

### Method B: Build-Time Environment Flags
You can also compile Flutter with pre-configured server defaults:
```bash
flutter run \
  --dart-define=GAME_SERVER_HOST=game.yourdomain.com \
  --dart-define=GAME_SERVER_PORT=443 \
  --dart-define=GAME_SERVER_SECURE=true
```

---

## Operations & Maintenance

### Stream Live Logs
```bash
# Follow both Caddy and Game Server logs
docker compose logs -f

# Follow Game Server application logs only
docker compose logs -f game-server
```

### Restart or Update Services
```bash
# Restart the stack
docker compose restart

# Rebuild and apply changes
docker compose up -d --build
```

### Database Backups
The database is stored in the Docker volume `treble_game_data` at `/data/treble_game.db`.

To create an online SQLite backup safely without stopping the server:
```bash
# Create a timestamped backup inside the running container
docker compose exec game-server sh -c \
  "cp /data/treble_game.db /data/backup_\$(date +%Y%m%d_%H%M%S).db"

# Or copy it to your host machine:
docker compose cp game-server:/data/treble_game.db ./treble_game_backup.db
```

To restore from a backup:
```bash
docker compose stop game-server
docker compose cp ./treble_game_backup.db game-server:/data/treble_game.db
docker compose start game-server
```

---

## Troubleshooting

- **TLS / Let's Encrypt Certificate Errors**:
  - Verify that DNS A record for `GAME_SERVER_DOMAIN` resolves to your server's public IP:
    ```bash
    dig +short game.yourdomain.com
    ```
  - Ensure port 80 is not blocked by a firewall (UFW, iptables, cloud security groups). Caddy requires port 80 to solve ACME challenges.
- **gRPC Connection Refused or SSL Handshake Failure**:
  - Ensure `Use TLS` is enabled in the Flutter app when connecting to port 443.
  - Test health check remotely using `grpc-health-probe`:
    ```bash
    grpc-health-probe -addr=game.yourdomain.com:443 -tls
    ```
