package auth

import (
	"context"
	"testing"
	"time"

	"google.golang.org/grpc"

	"treble-game-server/database"
	"treble-game-server/remotegame"
)

func TestAuthService_PasswordHashing(t *testing.T) {
	pw := "MySuperSecurePassword123!"
	hash, err := HashPassword(pw)
	if err != nil {
		t.Fatalf("failed to hash password: %v", err)
	}

	if !CheckPassword(pw, hash) {
		t.Errorf("expected password to match hash")
	}

	if CheckPassword("wrong-password", hash) {
		t.Errorf("expected incorrect password to not match hash")
	}
}

func TestAuthService_JWTValidation(t *testing.T) {
	secret := "jwt-test-secret"
	token, err := GenerateToken("user-1", "dartking", "Dart King", secret, 2*time.Hour)
	if err != nil {
		t.Fatalf("failed to generate token: %v", err)
	}

	claims, err := ValidateToken(token, secret)
	if err != nil {
		t.Fatalf("failed to validate token: %v", err)
	}
	if claims.UserID != "user-1" || claims.Username != "dartking" {
		t.Errorf("unexpected claims: %+v", claims)
	}

	// Validate with wrong secret
	_, err = ValidateToken(token, "wrong-secret")
	if err == nil {
		t.Errorf("expected error when validating with wrong secret")
	}

	// Expired token
	expiredToken, err := GenerateToken("user-1", "dartking", "Dart King", secret, -1*time.Minute)
	if err != nil {
		t.Fatalf("failed to generate expired token: %v", err)
	}
	_, err = ValidateToken(expiredToken, secret)
	if err == nil {
		t.Errorf("expected error when validating expired token")
	}
}

func TestAuthService_RegisterAndLogin(t *testing.T) {
	db, err := database.InitDB(":memory:")
	if err != nil {
		t.Fatalf("failed to init db: %v", err)
	}

	svc := NewAuthService(db, "secret-key", 24*time.Hour)

	// Register
	resp, err := svc.Register("player1", "p1@treble.app", "pass123", "Player One")
	if err != nil {
		t.Fatalf("register failed: %v", err)
	}
	if resp.Token == "" || resp.Profile.PlayerId == "" {
		t.Errorf("unexpected register response: %+v", resp)
	}

	// Duplicate register
	_, err = svc.Register("player1", "p1@treble.app", "pass123", "Player One")
	if err != ErrUserAlreadyExists {
		t.Errorf("expected ErrUserAlreadyExists, got %v", err)
	}

	// Login with username
	loginUser, err := svc.Login("player1", "pass123")
	if err != nil {
		t.Fatalf("login by username failed: %v", err)
	}
	if loginUser.Profile.PlayerId != resp.Profile.PlayerId {
		t.Errorf("login player ID mismatch")
	}

	// Login with email
	loginEmail, err := svc.Login("p1@treble.app", "pass123")
	if err != nil {
		t.Fatalf("login by email failed: %v", err)
	}
	if loginEmail.Profile.PlayerId != resp.Profile.PlayerId {
		t.Errorf("login email player ID mismatch")
	}

	// Login with wrong password
	_, err = svc.Login("player1", "wrongpassword")
	if err != ErrInvalidCredentials {
		t.Errorf("expected ErrInvalidCredentials, got %v", err)
	}
}

func TestAuthService_FederatedLogin(t *testing.T) {
	db, err := database.InitDB(":memory:")
	if err != nil {
		t.Fatalf("failed to init db: %v", err)
	}

	svc := NewAuthService(db, "secret-key", 24*time.Hour)

	// Google login
	gResp, err := svc.FederatedLogin(remotegame.FederatedLoginRequest_GOOGLE, "google-id-token-12345", "Google User")
	if err != nil {
		t.Fatalf("google login failed: %v", err)
	}
	if gResp.Profile.DisplayName != "Google User" {
		t.Errorf("unexpected display name: %s", gResp.Profile.DisplayName)
	}

	// Second login with same provider token should return same user
	gResp2, err := svc.FederatedLogin(remotegame.FederatedLoginRequest_GOOGLE, "google-id-token-12345", "Google User")
	if err != nil {
		t.Fatalf("second google login failed: %v", err)
	}
	if gResp2.Profile.PlayerId != gResp.Profile.PlayerId {
		t.Errorf("expected same player ID for returning federated user")
	}
}

func TestUnaryAuthInterceptor_PublicBypass(t *testing.T) {
	interceptor := UnaryAuthInterceptor("test-secret")
	handler := func(ctx context.Context, req interface{}) (interface{}, error) {
		return "ok", nil
	}

	// Health check should bypass auth
	res, err := interceptor(context.Background(), nil, &grpc.UnaryServerInfo{
		FullMethod: "/grpc.health.v1.Health/Check",
	}, handler)
	if err != nil || res != "ok" {
		t.Errorf("expected health check to bypass auth without error, got res=%v, err=%v", res, err)
	}

	// Reflection should bypass auth
	res, err = interceptor(context.Background(), nil, &grpc.UnaryServerInfo{
		FullMethod: "/grpc.reflection.v1alpha.ServerReflection/ServerReflectionInfo",
	}, handler)
	if err != nil || res != "ok" {
		t.Errorf("expected reflection to bypass auth without error, got res=%v, err=%v", res, err)
	}

	// Protected method without token should fail
	_, err = interceptor(context.Background(), nil, &grpc.UnaryServerInfo{
		FullMethod: "/app.henrix.treble.remote.RemoteGameService/CreateLobby",
	}, handler)
	if err == nil {
		t.Errorf("expected protected method to fail without token")
	}
}
