package server

import (
	"context"
	"encoding/json"
	"fmt"
	"html/template"
	"net/http"
	"strings"
	"time"
)

// HealthResponse represents the JSON payload returned by /health.
type HealthResponse struct {
	Status         string    `json:"status"`
	Database       string    `json:"database"`
	Uptime         string    `json:"uptime"`
	UptimeSeconds  int64     `json:"uptime_seconds"`
	ActiveLobbies  int       `json:"active_lobbies"`
	ActiveSessions int       `json:"active_sessions"`
	Version        string    `json:"version"`
	ServerTime     time.Time `json:"server_time"`
}

// StatusPageData holds the variables passed to the HTML template.
type StatusPageData struct {
	Status              string
	IsHealthy           bool
	DatabaseStatus      string
	DatabaseOK          bool
	Uptime              string
	StartTimeFormatted  string
	ActiveLobbies       int
	ActiveSessions      int
	Version             string
	ServerTimeFormatted string
}

const statusHTMLTemplate = `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <meta http-equiv="refresh" content="30">
  <title>Treble Game Server — Status</title>
  <style>
    :root {
      --bg: #0b0f19;
      --card-bg: #111827;
      --card-border: #1f2937;
      --card-hover: #1e293b;
      --text: #f9fafb;
      --text-muted: #9ca3af;
      --green: #10b981;
      --green-glow: rgba(16, 185, 129, 0.2);
      --red: #ef4444;
      --red-glow: rgba(239, 68, 68, 0.2);
      --accent: #6366f1;
      --accent-light: #818cf8;
      --font-mono: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, "Liberation Mono", "Courier New", monospace;
    }
    * {
      box-sizing: border-box;
      margin: 0;
      padding: 0;
    }
    body {
      background-color: var(--bg);
      color: var(--text);
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
      min-height: 100vh;
      display: flex;
      flex-direction: column;
      align-items: center;
      padding: 2.5rem 1rem;
      line-height: 1.5;
    }
    .container {
      width: 100%;
      max-width: 860px;
    }
    header {
      display: flex;
      align-items: center;
      justify-content: space-between;
      margin-bottom: 2rem;
      flex-wrap: wrap;
      gap: 1rem;
    }
    .brand {
      display: flex;
      align-items: center;
      gap: 1rem;
    }
    .logo {
      width: 48px;
      height: 48px;
    }
    h1 {
      font-size: 1.6rem;
      font-weight: 700;
      letter-spacing: -0.02em;
    }
    .subtitle {
      color: var(--text-muted);
      font-size: 0.9rem;
    }
    .badge {
      display: inline-flex;
      align-items: center;
      gap: 0.5rem;
      padding: 0.4rem 0.9rem;
      border-radius: 9999px;
      font-size: 0.85rem;
      font-weight: 600;
      letter-spacing: 0.02em;
      border: 1px solid transparent;
    }
    .badge.healthy {
      background: var(--green-glow);
      color: #34d399;
      border-color: rgba(16, 185, 129, 0.3);
    }
    .badge.degraded {
      background: var(--red-glow);
      color: #f87171;
      border-color: rgba(239, 68, 68, 0.3);
    }
    .dot {
      width: 8px;
      height: 8px;
      border-radius: 50%;
      display: inline-block;
    }
    .healthy .dot {
      background: var(--green);
      box-shadow: 0 0 8px var(--green);
      animation: pulse-green 2s infinite;
    }
    .degraded .dot {
      background: var(--red);
      box-shadow: 0 0 8px var(--red);
      animation: pulse-red 2s infinite;
    }
    @keyframes pulse-green {
      0%, 100% { opacity: 1; transform: scale(1); }
      50% { opacity: 0.5; transform: scale(0.9); }
    }
    @keyframes pulse-red {
      0%, 100% { opacity: 1; transform: scale(1); }
      50% { opacity: 0.5; transform: scale(0.9); }
    }
    .grid {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
      gap: 1.25rem;
      margin-bottom: 2rem;
    }
    .card {
      background: var(--card-bg);
      border: 1px solid var(--card-border);
      border-radius: 12px;
      padding: 1.25rem;
      transition: border-color 0.15s ease, background-color 0.15s ease;
    }
    .card:hover {
      border-color: #374151;
      background: var(--card-hover);
    }
    .card-label {
      font-size: 0.8rem;
      text-transform: uppercase;
      letter-spacing: 0.05em;
      color: var(--text-muted);
      margin-bottom: 0.5rem;
      display: flex;
      align-items: center;
      gap: 0.4rem;
    }
    .card-value {
      font-size: 1.4rem;
      font-weight: 700;
      color: var(--text);
    }
    .card-detail {
      font-size: 0.85rem;
      color: var(--text-muted);
      margin-top: 0.35rem;
    }
    .val-ok {
      color: #34d399;
    }
    .val-err {
      color: #f87171;
    }
    .panel {
      background: var(--card-bg);
      border: 1px solid var(--card-border);
      border-radius: 12px;
      padding: 1.5rem;
      margin-bottom: 2rem;
    }
    .panel-title {
      font-size: 1.1rem;
      font-weight: 600;
      margin-bottom: 0.75rem;
      display: flex;
      align-items: center;
      gap: 0.5rem;
    }
    .panel p {
      color: var(--text-muted);
      font-size: 0.95rem;
      margin-bottom: 0.75rem;
    }
    .info-list {
      list-style: none;
      display: flex;
      flex-direction: column;
      gap: 0.5rem;
      font-size: 0.9rem;
    }
    .info-list li {
      display: flex;
      align-items: center;
      gap: 0.5rem;
    }
    .code-badge {
      background: #030712;
      border: 1px solid #1f2937;
      padding: 0.2rem 0.5rem;
      border-radius: 6px;
      font-family: var(--font-mono);
      font-size: 0.85rem;
      color: var(--accent-light);
    }
    .actions {
      display: flex;
      gap: 0.75rem;
      align-items: center;
      margin-top: 1rem;
    }
    .btn {
      display: inline-flex;
      align-items: center;
      gap: 0.5rem;
      padding: 0.5rem 1rem;
      border-radius: 8px;
      font-size: 0.85rem;
      font-weight: 600;
      text-decoration: none;
      cursor: pointer;
      border: none;
      transition: all 0.15s ease;
    }
    .btn-primary {
      background: var(--accent);
      color: white;
    }
    .btn-primary:hover {
      background: #4f46e5;
    }
    .btn-secondary {
      background: #1f2937;
      color: var(--text);
      border: 1px solid #374151;
    }
    .btn-secondary:hover {
      background: #374151;
    }
    footer {
      text-align: center;
      font-size: 0.8rem;
      color: var(--text-muted);
      margin-top: auto;
      padding-top: 1.5rem;
    }
    footer a {
      color: var(--accent-light);
      text-decoration: none;
    }
    footer a:hover {
      text-decoration: underline;
    }
  </style>
</head>
<body>
  <div class="container">
    <header>
      <div class="brand">
        <svg class="logo" viewBox="0 0 100 100" fill="none" xmlns="http://www.w3.org/2000/svg">
          <circle cx="50" cy="50" r="46" stroke="#374151" stroke-width="4" fill="#111827"/>
          <circle cx="50" cy="50" r="34" stroke="#ef4444" stroke-width="3" fill="#1f2937"/>
          <circle cx="50" cy="50" r="22" stroke="#10b981" stroke-width="3" fill="#111827"/>
          <circle cx="50" cy="50" r="10" stroke="#f59e0b" stroke-width="3" fill="#ef4444"/>
          <circle cx="50" cy="50" r="3" fill="#fbbf24"/>
        </svg>
        <div>
          <h1>Treble Game Server</h1>
          <div class="subtitle">Authoritative Remote Multiplayer & Match Engine</div>
        </div>
      </div>
      <div>
        {{if .IsHealthy}}
        <div class="badge healthy">
          <span class="dot"></span>
          <span>Systems Operational</span>
        </div>
        {{else}}
        <div class="badge degraded">
          <span class="dot"></span>
          <span>Degraded Performance</span>
        </div>
        {{end}}
      </div>
    </header>

    <div class="grid">
      <div class="card">
        <div class="card-label">Server Uptime</div>
        <div class="card-value">{{.Uptime}}</div>
        <div class="card-detail">Online since {{.StartTimeFormatted}}</div>
      </div>

      <div class="card">
        <div class="card-label">SQLite Database</div>
        <div class="card-value {{if .DatabaseOK}}val-ok{{else}}val-err{{end}}">
          {{if .DatabaseOK}}Connected{{else}}Error{{end}}
        </div>
        <div class="card-detail">{{.DatabaseStatus}}</div>
      </div>

      <div class="card">
        <div class="card-label">Live Traffic</div>
        <div class="card-value">{{.ActiveSessions}} Matches</div>
        <div class="card-detail">{{.ActiveLobbies}} active staging lobbies</div>
      </div>

      <div class="card">
        <div class="card-label">gRPC Services</div>
        <div class="card-value val-ok">Port 50052</div>
        <div class="card-detail">TLS encrypted HTTP/2 via Caddy</div>
      </div>
    </div>

    <div class="panel">
      <div class="panel-title">
        <span>Connecting Flutter Companion</span>
      </div>
      <p>
        To join remote matches from the Treble Companion application:
      </p>
      <ul class="info-list">
        <li>1. Open the companion app on iOS, Android, Linux, or Web.</li>
        <li>2. Tap <span class="code-badge">Remote Match</span> and open the <span class="code-badge">Settings (gear)</span> dialog.</li>
        <li>3. Enter your server domain or IP, set Port to <span class="code-badge">443</span> (or <span class="code-badge">50052</span>), and enable <span class="code-badge">TLS (Secure)</span>.</li>
      </ul>
      <div class="actions">
        <button class="btn btn-primary" onclick="window.location.reload()">Refresh Status</button>
        <a class="btn btn-secondary" href="/health" target="_blank">JSON Health Endpoint</a>
      </div>
    </div>

    <footer>
      Treble Game Server {{.Version}} &bull; Server Time (UTC): {{.ServerTimeFormatted}} &bull; Page auto-refreshes every 30s
    </footer>
  </div>
</body>
</html>
`

var statusTemplate = template.Must(template.New("status").Parse(statusHTMLTemplate))

// HTTPHandler handles HTTP status and health check requests.
type HTTPHandler struct {
	gameServer *Server
	startTime  time.Time
	version    string
}

// NewHTTPHandler creates an http.Handler with status and health check endpoints.
func NewHTTPHandler(gameServer *Server, version string, startTime time.Time) http.Handler {
	if version == "" {
		version = "v0.1.0-dev"
	}
	if startTime.IsZero() {
		startTime = time.Now()
	}

	h := &HTTPHandler{
		gameServer: gameServer,
		startTime:  startTime,
		version:    version,
	}

	mux := http.NewServeMux()
	mux.HandleFunc("/health", h.handleHealth)
	mux.HandleFunc("/healthz", h.handleHealth)
	mux.HandleFunc("/", h.handleRoot)

	return mux
}

// NewHTTPServer creates an *http.Server instance listening on the given address.
func NewHTTPServer(addr string, gameServer *Server, version string, startTime time.Time) *http.Server {
	return &http.Server{
		Addr:         addr,
		Handler:      NewHTTPHandler(gameServer, version, startTime),
		ReadTimeout:  10 * time.Second,
		WriteTimeout: 10 * time.Second,
	}
}

func (h *HTTPHandler) handleHealth(w http.ResponseWriter, r *http.Request) {
	ctx, cancel := context.WithTimeout(r.Context(), 2*time.Second)
	defer cancel()

	dbStatus := "connected"
	isHealthy := true
	statusCode := http.StatusOK

	if err := h.gameServer.CheckDatabase(ctx); err != nil {
		dbStatus = fmt.Sprintf("error: %v", err)
		isHealthy = false
		statusCode = http.StatusServiceUnavailable
	}

	status := "operational"
	if !isHealthy {
		status = "degraded"
	}

	uptimeDuration := time.Since(h.startTime)
	resp := HealthResponse{
		Status:         status,
		Database:       dbStatus,
		Uptime:         formatDuration(uptimeDuration),
		UptimeSeconds:  int64(uptimeDuration.Seconds()),
		ActiveLobbies:  h.gameServer.ActiveLobbyCount(),
		ActiveSessions: h.gameServer.ActiveSessionCount(),
		Version:        h.version,
		ServerTime:     time.Now().UTC(),
	}

	w.Header().Set("Content-Type", "application/json; charset=utf-8")
	w.WriteHeader(statusCode)
	_ = json.NewEncoder(w).Encode(resp)
}

func (h *HTTPHandler) handleRoot(w http.ResponseWriter, r *http.Request) {
	if r.URL.Path != "/" {
		http.NotFound(w, r)
		return
	}

	// If request explicitly asks for JSON, delegate to handleHealth
	if strings.Contains(r.Header.Get("Accept"), "application/json") {
		h.handleHealth(w, r)
		return
	}

	ctx, cancel := context.WithTimeout(r.Context(), 2*time.Second)
	defer cancel()

	dbStatus := "Pure Go SQLite"
	dbOK := true
	if err := h.gameServer.CheckDatabase(ctx); err != nil {
		dbStatus = fmt.Sprintf("Unavailable (%v)", err)
		dbOK = false
	}

	status := "Operational"
	if !dbOK {
		status = "Degraded"
	}

	uptimeDuration := time.Since(h.startTime)
	data := StatusPageData{
		Status:              status,
		IsHealthy:           dbOK,
		DatabaseStatus:      dbStatus,
		DatabaseOK:          dbOK,
		Uptime:              formatDuration(uptimeDuration),
		StartTimeFormatted:  h.startTime.UTC().Format("2006-01-02 15:04:05 UTC"),
		ActiveLobbies:       h.gameServer.ActiveLobbyCount(),
		ActiveSessions:      h.gameServer.ActiveSessionCount(),
		Version:             h.version,
		ServerTimeFormatted: time.Now().UTC().Format("2006-01-02 15:04:05 UTC"),
	}

	w.Header().Set("Content-Type", "text/html; charset=utf-8")
	if !dbOK {
		w.WriteHeader(http.StatusServiceUnavailable)
	} else {
		w.WriteHeader(http.StatusOK)
	}

	_ = statusTemplate.Execute(w, data)
}

func formatDuration(d time.Duration) string {
	d = d.Round(time.Second)
	days := d / (24 * time.Hour)
	d -= days * 24 * time.Hour
	hours := d / time.Hour
	d -= hours * time.Hour
	minutes := d / time.Minute
	d -= minutes * time.Minute
	seconds := d / time.Second

	if days > 0 {
		return fmt.Sprintf("%dd %dh %dm %ds", days, hours, minutes, seconds)
	}
	if hours > 0 {
		return fmt.Sprintf("%dh %dm %ds", hours, minutes, seconds)
	}
	if minutes > 0 {
		return fmt.Sprintf("%dm %ds", minutes, seconds)
	}
	return fmt.Sprintf("%ds", seconds)
}
