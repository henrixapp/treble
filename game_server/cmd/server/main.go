package main

import (
	"context"
	"errors"
	"flag"
	"fmt"
	"log"
	"net"
	"net/http"
	"os"
	"os/signal"
	"strconv"
	"syscall"
	"time"

	"google.golang.org/grpc"
	"google.golang.org/grpc/health"
	"google.golang.org/grpc/health/grpc_health_v1"
	"google.golang.org/grpc/reflection"

	"treble-game-server/auth"
	"treble-game-server/database"
	"treble-game-server/remotegame"
	"treble-game-server/server"
)

// Version can be populated at build time using -ldflags="-X main.Version=...".
var Version = "v0.1.0-dev"

func main() {
	defaultPort := os.Getenv("PORT")
	if defaultPort == "" {
		defaultPort = "50052"
	}
	defaultHTTPPort := os.Getenv("HTTP_PORT")
	if defaultHTTPPort == "" {
		defaultHTTPPort = "8080"
	}
	defaultDB := os.Getenv("DB_PATH")
	if defaultDB == "" {
		defaultDB = "treble_game.db"
	}
	defaultSecret := os.Getenv("JWT_SECRET")
	if defaultSecret == "" {
		defaultSecret = "treble-game-server-secret-key-change-in-prod"
	}
	defaultGrace := 60
	if envGrace := os.Getenv("GRACE_WINDOW_SEC"); envGrace != "" {
		if parsed, err := strconv.Atoi(envGrace); err == nil && parsed > 0 {
			defaultGrace = parsed
		}
	}

	port := flag.String("port", defaultPort, "gRPC server listening port")
	httpPort := flag.String("http-port", defaultHTTPPort, "HTTP status server listening port")
	dbPath := flag.String("db", defaultDB, "SQLite database file path")
	secret := flag.String("secret", defaultSecret, "JWT signing secret")
	graceSec := flag.Int("grace", defaultGrace, "Grace window duration in seconds for disconnects")
	flag.Parse()

	log.Printf("[Treble Game Server] Initializing SQLite database at %s...", *dbPath)
	db, err := database.InitDB(*dbPath)
	if err != nil {
		log.Fatalf("Failed to initialize database: %v", err)
	}

	authService := auth.NewAuthService(db, *secret, 72*time.Hour)
	gameServer := server.NewServer(db, authService, *secret, time.Duration(*graceSec)*time.Second)

	addr := fmt.Sprintf(":%s", *port)
	lis, err := net.Listen("tcp", addr)
	if err != nil {
		log.Fatalf("Failed to listen on %s: %v", addr, err)
	}

	grpcServer := grpc.NewServer(
		grpc.UnaryInterceptor(auth.UnaryAuthInterceptor(*secret)),
		grpc.StreamInterceptor(auth.StreamAuthInterceptor(*secret)),
	)

	remotegame.RegisterRemoteGameServiceServer(grpcServer, gameServer)
	reflection.Register(grpcServer)

	// Standard gRPC Health Server
	healthServer := health.NewServer()
	healthServer.SetServingStatus("", grpc_health_v1.HealthCheckResponse_SERVING)
	healthServer.SetServingStatus("app.henrix.treble.remote.RemoteGameService", grpc_health_v1.HealthCheckResponse_SERVING)
	grpc_health_v1.RegisterHealthServer(grpcServer, healthServer)

	startTime := time.Now()
	httpAddr := fmt.Sprintf(":%s", *httpPort)
	httpServer := server.NewHTTPServer(httpAddr, gameServer, Version, startTime)

	// Graceful shutdown handling
	sigChan := make(chan os.Signal, 1)
	signal.Notify(sigChan, os.Interrupt, syscall.SIGTERM)

	go func() {
		sig := <-sigChan
		log.Printf("[Treble Game Server] Received shutdown signal: %v. Gracefully stopping...", sig)
		healthServer.SetServingStatus("", grpc_health_v1.HealthCheckResponse_NOT_SERVING)
		healthServer.SetServingStatus("app.henrix.treble.remote.RemoteGameService", grpc_health_v1.HealthCheckResponse_NOT_SERVING)

		shutdownCtx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
		defer cancel()
		if err := httpServer.Shutdown(shutdownCtx); err != nil {
			log.Printf("[Treble Game Server] HTTP server shutdown error: %v", err)
		}

		grpcServer.GracefulStop()
		log.Printf("[Treble Game Server] Stopped.")
	}()

	go func() {
		log.Printf("[Treble Game Server] Listening for HTTP requests on %s", httpAddr)
		if err := httpServer.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			log.Fatalf("HTTP server error: %v", err)
		}
	}()

	log.Printf("[Treble Game Server] Listening for gRPC connections on %s", addr)
	if err := grpcServer.Serve(lis); err != nil {
		log.Fatalf("gRPC server error: %v", err)
	}
}
