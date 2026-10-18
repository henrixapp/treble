package server

import (
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"treble-game-server/auth"
	"treble-game-server/database"
)

func TestHealthEndpoint_OK(t *testing.T) {
	db, err := database.InitDB(":memory:")
	if err != nil {
		t.Fatalf("failed to init db: %v", err)
	}

	authService := auth.NewAuthService(db, "secret", 24*time.Hour)
	gameServer := NewServer(db, authService, "secret", 60*time.Second)
	startTime := time.Now().Add(-10 * time.Minute)
	handler := NewHTTPHandler(gameServer, "v1.2.3-test", startTime)

	for _, path := range []string{"/health", "/healthz"} {
		req := httptest.NewRequest(http.MethodGet, path, nil)
		rec := httptest.NewRecorder()

		handler.ServeHTTP(rec, req)

		if rec.Code != http.StatusOK {
			t.Errorf("expected 200 OK for %s, got %d", path, rec.Code)
		}

		var resp HealthResponse
		if err := json.Unmarshal(rec.Body.Bytes(), &resp); err != nil {
			t.Fatalf("failed to unmarshal JSON response: %v", err)
		}

		if resp.Status != "operational" {
			t.Errorf("expected status 'operational', got %q", resp.Status)
		}
		if resp.Database != "connected" {
			t.Errorf("expected database 'connected', got %q", resp.Database)
		}
		if resp.Version != "v1.2.3-test" {
			t.Errorf("expected version 'v1.2.3-test', got %q", resp.Version)
		}
		if resp.UptimeSeconds < 600 {
			t.Errorf("expected uptime >= 600s, got %d", resp.UptimeSeconds)
		}
	}
}

func TestHealthEndpoint_DBDegraded(t *testing.T) {
	db, err := database.InitDB(":memory:")
	if err != nil {
		t.Fatalf("failed to init db: %v", err)
	}

	authService := auth.NewAuthService(db, "secret", 24*time.Hour)
	gameServer := NewServer(db, authService, "secret", 60*time.Second)
	handler := NewHTTPHandler(gameServer, "v1.0.0", time.Now())

	// Close database connection to simulate DB failure
	sqlDB, err := db.DB()
	if err != nil {
		t.Fatalf("failed to get sql.DB: %v", err)
	}
	sqlDB.Close()

	req := httptest.NewRequest(http.MethodGet, "/health", nil)
	rec := httptest.NewRecorder()

	handler.ServeHTTP(rec, req)

	if rec.Code != http.StatusServiceUnavailable {
		t.Errorf("expected 503 Service Unavailable, got %d", rec.Code)
	}

	var resp HealthResponse
	if err := json.Unmarshal(rec.Body.Bytes(), &resp); err != nil {
		t.Fatalf("failed to decode JSON: %v", err)
	}

	if resp.Status != "degraded" {
		t.Errorf("expected status 'degraded', got %q", resp.Status)
	}
	if !strings.Contains(resp.Database, "closed") && !strings.Contains(resp.Database, "error") {
		t.Errorf("expected database error message, got %q", resp.Database)
	}
}

func TestRootEndpoint_HTML(t *testing.T) {
	db, err := database.InitDB(":memory:")
	if err != nil {
		t.Fatalf("failed to init db: %v", err)
	}

	authService := auth.NewAuthService(db, "secret", 24*time.Hour)
	gameServer := NewServer(db, authService, "secret", 60*time.Second)
	startTime := time.Now().Add(-5 * time.Minute)
	handler := NewHTTPHandler(gameServer, "v0.9.0-rc1", startTime)

	req := httptest.NewRequest(http.MethodGet, "/", nil)
	rec := httptest.NewRecorder()

	handler.ServeHTTP(rec, req)

	if rec.Code != http.StatusOK {
		t.Errorf("expected 200 OK, got %d", rec.Code)
	}

	contentType := rec.Header().Get("Content-Type")
	if !strings.Contains(contentType, "text/html") {
		t.Errorf("expected text/html, got %q", contentType)
	}

	body := rec.Body.String()
	requiredSnippets := []string{
		"Treble Game Server",
		"Systems Operational",
		"Server Uptime",
		"SQLite Database",
		"Connecting Flutter Companion",
		"v0.9.0-rc1",
		"/health",
	}

	for _, snippet := range requiredSnippets {
		if !strings.Contains(body, snippet) {
			t.Errorf("HTML response missing expected snippet: %q", snippet)
		}
	}
}

func TestRootEndpoint_AcceptJSON(t *testing.T) {
	db, err := database.InitDB(":memory:")
	if err != nil {
		t.Fatalf("failed to init db: %v", err)
	}

	authService := auth.NewAuthService(db, "secret", 24*time.Hour)
	gameServer := NewServer(db, authService, "secret", 60*time.Second)
	handler := NewHTTPHandler(gameServer, "v1.0.0", time.Now())

	req := httptest.NewRequest(http.MethodGet, "/", nil)
	req.Header.Set("Accept", "application/json")
	rec := httptest.NewRecorder()

	handler.ServeHTTP(rec, req)

	if rec.Code != http.StatusOK {
		t.Errorf("expected 200 OK, got %d", rec.Code)
	}

	if !strings.Contains(rec.Header().Get("Content-Type"), "application/json") {
		t.Errorf("expected application/json, got %s", rec.Header().Get("Content-Type"))
	}
}

func TestNotFound(t *testing.T) {
	db, err := database.InitDB(":memory:")
	if err != nil {
		t.Fatalf("failed to init db: %v", err)
	}

	authService := auth.NewAuthService(db, "secret", 24*time.Hour)
	gameServer := NewServer(db, authService, "secret", 60*time.Second)
	handler := NewHTTPHandler(gameServer, "v1.0.0", time.Now())

	req := httptest.NewRequest(http.MethodGet, "/unknown/path", nil)
	rec := httptest.NewRecorder()

	handler.ServeHTTP(rec, req)

	if rec.Code != http.StatusNotFound {
		t.Errorf("expected 404 Not Found, got %d", rec.Code)
	}
}

func TestFormatDuration(t *testing.T) {
	tests := []struct {
		d        time.Duration
		expected string
	}{
		{5 * time.Second, "5s"},
		{65 * time.Second, "1m 5s"},
		{3665 * time.Second, "1h 1m 5s"},
		{90065 * time.Second, "1d 1h 1m 5s"},
	}

	for _, tt := range tests {
		got := formatDuration(tt.d)
		if got != tt.expected {
			t.Errorf("formatDuration(%v) = %q, expected %q", tt.d, got, tt.expected)
		}
	}
}
