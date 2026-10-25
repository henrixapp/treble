package server

import (
	"context"
	"errors"
	"io"
	"time"

	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
	"gorm.io/gorm"

	"treble-game-server/auth"
	"treble-game-server/remotegame"
)

// Server implements RemoteGameServiceServer.
type Server struct {
	remotegame.UnimplementedRemoteGameServiceServer
	db             *gorm.DB
	authService    *auth.AuthService
	jwtSecret      string
	lobbyManager   *LobbyManager
	sessionManager *SessionManager
}

// NewServer creates a new RemoteGameService server instance.
func NewServer(
	db *gorm.DB,
	authService *auth.AuthService,
	jwtSecret string,
	graceDuration time.Duration,
) *Server {
	return &Server{
		db:             db,
		authService:    authService,
		jwtSecret:      jwtSecret,
		lobbyManager:   NewLobbyManager(),
		sessionManager: NewSessionManager(db, graceDuration),
	}
}

// GetLobbyManager returns the server's LobbyManager.
func (s *Server) GetLobbyManager() *LobbyManager {
	return s.lobbyManager
}

// GetSessionManager returns the server's SessionManager.
func (s *Server) GetSessionManager() *SessionManager {
	return s.sessionManager
}

// ActiveLobbyCount returns the number of active staging lobbies.
func (s *Server) ActiveLobbyCount() int {
	if s.lobbyManager == nil {
		return 0
	}
	return s.lobbyManager.LobbyCount()
}

// ActiveSessionCount returns the number of active match sessions.
func (s *Server) ActiveSessionCount() int {
	if s.sessionManager == nil {
		return 0
	}
	return s.sessionManager.SessionCount()
}

// CheckDatabase verifies that the SQLite database is responsive.
func (s *Server) CheckDatabase(ctx context.Context) error {
	if s.db == nil {
		return errors.New("database not initialized")
	}
	sqlDB, err := s.db.DB()
	if err != nil {
		return err
	}
	return sqlDB.PingContext(ctx)
}

// Register registers a new local player.
func (s *Server) Register(ctx context.Context, req *remotegame.RegisterRequest) (*remotegame.AuthResponse, error) {
	if req.Username == "" || req.Password == "" {
		return nil, status.Error(codes.InvalidArgument, "username and password are required")
	}

	res, err := s.authService.Register(req.Username, req.Email, req.Password, req.DisplayName)
	if err != nil {
		if errors.Is(err, auth.ErrUserAlreadyExists) {
			return nil, status.Error(codes.AlreadyExists, "username or email already registered")
		}
		return nil, status.Errorf(codes.Internal, "registration failed: %v", err)
	}

	return res, nil
}

// Login authenticates a player via username/email and password.
func (s *Server) Login(ctx context.Context, req *remotegame.LoginRequest) (*remotegame.AuthResponse, error) {
	if req.UsernameOrEmail == "" || req.Password == "" {
		return nil, status.Error(codes.InvalidArgument, "username/email and password are required")
	}

	res, err := s.authService.Login(req.UsernameOrEmail, req.Password)
	if err != nil {
		if errors.Is(err, auth.ErrInvalidCredentials) {
			return nil, status.Error(codes.Unauthenticated, "invalid credentials")
		}
		return nil, status.Errorf(codes.Internal, "login failed: %v", err)
	}

	return res, nil
}

// FederatedLogin authenticates or provisions a player using an external identity token.
func (s *Server) FederatedLogin(ctx context.Context, req *remotegame.FederatedLoginRequest) (*remotegame.AuthResponse, error) {
	if req.IdToken == "" {
		return nil, status.Error(codes.InvalidArgument, "id_token is required")
	}

	res, err := s.authService.FederatedLogin(req.Provider, req.IdToken, req.DisplayName)
	if err != nil {
		return nil, status.Errorf(codes.Unauthenticated, "federated authentication failed: %v", err)
	}

	return res, nil
}

// GetProfile retrieves player profile.
func (s *Server) GetProfile(ctx context.Context, req *remotegame.GetProfileRequest) (*remotegame.PlayerProfile, error) {
	targetPlayerID := req.PlayerId

	if targetPlayerID == "" {
		// Default to authenticated caller
		claims, ok := auth.PlayerFromContext(ctx)
		if !ok {
			return nil, status.Error(codes.Unauthenticated, "authentication required")
		}
		targetPlayerID = claims.UserID
	}

	profile, err := s.authService.GetProfile(targetPlayerID)
	if err != nil {
		if errors.Is(err, auth.ErrUserNotFound) {
			return nil, status.Error(codes.NotFound, "player profile not found")
		}
		return nil, status.Errorf(codes.Internal, "failed to get profile: %v", err)
	}

	return profile, nil
}

// CreateLobby generates a match lobby with a 6-character match code.
func (s *Server) CreateLobby(ctx context.Context, req *remotegame.CreateLobbyRequest) (*remotegame.LobbyState, error) {
	claims, ok := auth.PlayerFromContext(ctx)
	if !ok {
		return nil, status.Error(codes.Unauthenticated, "authentication required")
	}

	cfg := req.Config
	if cfg == nil {
		cfg = &remotegame.GameConfig{
			GameMode:       "x01",
			RulesetVersion: "1.0.0",
			SettingsJson:   `{"starting_score":501,"in_rule":"single","out_rule":"double","legs_to_win":1}`,
			DisplayName:    "501 Double Out",
		}
	}

	lobbyState, _, err := s.lobbyManager.CreateLobby(claims.UserID, claims.DisplayName, cfg)
	if err != nil {
		return nil, status.Errorf(codes.Internal, "failed to create lobby: %v", err)
	}

	return lobbyState, nil
}

// JoinLobby joins an existing lobby by match code.
func (s *Server) JoinLobby(ctx context.Context, req *remotegame.JoinLobbyRequest) (*remotegame.LobbyState, error) {
	claims, ok := auth.PlayerFromContext(ctx)
	if !ok {
		return nil, status.Error(codes.Unauthenticated, "authentication required")
	}

	if req.MatchCode == "" {
		return nil, status.Error(codes.InvalidArgument, "match_code is required")
	}

	lobbyState, _, err := s.lobbyManager.JoinLobby(req.MatchCode, claims.UserID, claims.DisplayName)
	if err != nil {
		if errors.Is(err, ErrLobbyNotFound) {
			return nil, status.Error(codes.NotFound, "lobby not found")
		}
		if errors.Is(err, ErrLobbyFull) {
			return nil, status.Error(codes.ResourceExhausted, "lobby is full")
		}
		return nil, status.Errorf(codes.Internal, "failed to join lobby: %v", err)
	}

	return lobbyState, nil
}

// WatchLobby streams real-time lobby state updates.
func (s *Server) WatchLobby(req *remotegame.JoinLobbyRequest, stream remotegame.RemoteGameService_WatchLobbyServer) error {
	claims, ok := auth.PlayerFromContext(stream.Context())
	if !ok {
		return status.Error(codes.Unauthenticated, "authentication required")
	}

	if req.MatchCode == "" {
		return status.Error(codes.InvalidArgument, "match_code is required")
	}

	ch, unsubscribe, initial, err := s.lobbyManager.WatchLobby(req.MatchCode, claims.UserID)
	if err != nil {
		return status.Error(codes.NotFound, "lobby not found")
	}
	defer unsubscribe()

	// Send initial state immediately
	if err := stream.Send(initial); err != nil {
		return err
	}

	ctx := stream.Context()
	for {
		select {
		case <-ctx.Done():
			return ctx.Err()
		case state, ok := <-ch:
			if !ok {
				return nil
			}
			if err := stream.Send(state); err != nil {
				return err
			}
			if state.IsClosed {
				return nil
			}
		}
	}
}

// StartLobbyMatch transitions the lobby to started. Only host can invoke.
func (s *Server) StartLobbyMatch(ctx context.Context, req *remotegame.JoinLobbyRequest) (*remotegame.LobbyState, error) {
	claims, ok := auth.PlayerFromContext(ctx)
	if !ok {
		return nil, status.Error(codes.Unauthenticated, "authentication required")
	}

	if req.MatchCode == "" {
		return nil, status.Error(codes.InvalidArgument, "match_code is required")
	}

	lobbyState, matchID, err := s.lobbyManager.StartLobbyMatch(req.MatchCode, claims.UserID)
	if err != nil {
		if errors.Is(err, ErrLobbyNotFound) {
			return nil, status.Error(codes.NotFound, "lobby not found")
		}
		if errors.Is(err, ErrNotLobbyHost) {
			return nil, status.Error(codes.PermissionDenied, "only the room host can start the match")
		}
		if errors.Is(err, ErrNotEnoughPlayers) {
			return nil, status.Error(codes.FailedPrecondition, "at least 2 players required to start match")
		}
		return nil, status.Errorf(codes.Internal, "failed to start match: %v", err)
	}

	// Pre-initialize MatchSession
	playerIDs := make([]string, len(lobbyState.Participants))
	for i, p := range lobbyState.Participants {
		playerIDs[i] = p.PlayerId
	}
	if sess, err := s.sessionManager.GetOrCreateSession(matchID, lobbyState.MatchCode, lobbyState.Config, playerIDs); err == nil {
		for _, p := range lobbyState.Participants {
			if p.DisplayName != "" {
				sess.SetPlayerDisplayName(p.PlayerId, p.DisplayName)
			}
		}
	}

	return lobbyState, nil
}

// LeaveLobby handles departing a lobby.
func (s *Server) LeaveLobby(ctx context.Context, req *remotegame.JoinLobbyRequest) (*remotegame.LobbyState, error) {
	claims, ok := auth.PlayerFromContext(ctx)
	if !ok {
		return nil, status.Error(codes.Unauthenticated, "authentication required")
	}

	if req.MatchCode == "" {
		return nil, status.Error(codes.InvalidArgument, "match_code is required")
	}

	lobbyState, err := s.lobbyManager.LeaveLobby(req.MatchCode, claims.UserID)
	if err != nil {
		if errors.Is(err, ErrLobbyNotFound) {
			return nil, status.Error(codes.NotFound, "lobby not found")
		}
		return nil, status.Errorf(codes.Internal, "failed to leave lobby: %v", err)
	}

	return lobbyState, nil
}

// RematchLobby prepares the lobby for a rematch with the same match code.
func (s *Server) RematchLobby(ctx context.Context, req *remotegame.JoinLobbyRequest) (*remotegame.LobbyState, error) {
	claims, ok := auth.PlayerFromContext(ctx)
	if !ok {
		return nil, status.Error(codes.Unauthenticated, "authentication required")
	}

	if req.MatchCode == "" {
		return nil, status.Error(codes.InvalidArgument, "match_code is required")
	}

	lobbyState, matchID, err := s.lobbyManager.RematchLobby(req.MatchCode, claims.UserID)
	if err != nil {
		if errors.Is(err, ErrLobbyNotFound) {
			return nil, status.Error(codes.NotFound, "lobby not found")
		}
		if errors.Is(err, ErrNotLobbyHost) {
			return nil, status.Error(codes.PermissionDenied, "only the room host can initiate a rematch")
		}
		return nil, status.Errorf(codes.Internal, "failed to initiate rematch: %v", err)
	}

	// Pre-initialize new MatchSession
	playerIDs := make([]string, len(lobbyState.Participants))
	for i, p := range lobbyState.Participants {
		playerIDs[i] = p.PlayerId
	}
	if sess, err := s.sessionManager.GetOrCreateSession(matchID, lobbyState.MatchCode, lobbyState.Config, playerIDs); err == nil {
		for _, p := range lobbyState.Participants {
			if p.DisplayName != "" {
				sess.SetPlayerDisplayName(p.PlayerId, p.DisplayName)
			}
		}
	}

	return lobbyState, nil
}

// StreamMatch handles real-time bidirectional match communication.
func (s *Server) StreamMatch(stream remotegame.RemoteGameService_StreamMatchServer) error {
	ctx := stream.Context()

	var playerID string
	var displayName string

	// Extract claims from context if present (via StreamAuthInterceptor)
	if claims, ok := auth.PlayerFromContext(ctx); ok {
		playerID = claims.UserID
		displayName = claims.DisplayName
	}

	var activeSession *MatchSession

	for {
		clientEvent, err := stream.Recv()
		if err != nil {
			if errors.Is(err, io.EOF) {
				break
			}
			if activeSession != nil && playerID != "" {
				activeSession.OnDisconnect(playerID)
			}
			return err
		}

		// Handle JoinToken event for initial authentication
		if joinToken := clientEvent.GetJoinToken(); joinToken != "" {
			claims, err := auth.ValidateToken(joinToken, s.jwtSecret)
			if err != nil {
				return status.Errorf(codes.Unauthenticated, "invalid join token: %v", err)
			}
			playerID = claims.UserID
			displayName = claims.DisplayName
		}

		if playerID == "" {
			return status.Error(codes.Unauthenticated, "client must provide join_token or auth metadata")
		}

		matchID := clientEvent.MatchId
		if matchID == "" && activeSession == nil {
			return status.Error(codes.InvalidArgument, "match_id required")
		}

		if activeSession == nil {
			sess, err := s.resolveSession(matchID, playerID, displayName)
			if err != nil {
				return status.Errorf(codes.NotFound, "unable to resolve match session: %v", err)
			}
			activeSession = sess
			if err := activeSession.RegisterConnection(playerID, displayName, stream); err != nil {
				return status.Errorf(codes.Internal, "failed to register connection: %v", err)
			}
		}

		// Handle in-match events
		switch evt := clientEvent.Event.(type) {
		case *remotegame.ClientMatchEvent_StageThrow:
			if err := activeSession.StageThrow(playerID, evt.StageThrow); err != nil {
				stream.Send(&remotegame.ServerMatchEvent{
					Event: &remotegame.ServerMatchEvent_ErrorMessage{
						ErrorMessage: err.Error(),
					},
				})
			}

		case *remotegame.ClientMatchEvent_ClearSlot:
			if err := activeSession.ClearSlot(playerID, evt.ClearSlot); err != nil {
				stream.Send(&remotegame.ServerMatchEvent{
					Event: &remotegame.ServerMatchEvent_ErrorMessage{
						ErrorMessage: err.Error(),
					},
				})
			}

		case *remotegame.ClientMatchEvent_CommitTurn:
			if _, err := activeSession.CommitTurn(playerID, evt.CommitTurn); err != nil {
				stream.Send(&remotegame.ServerMatchEvent{
					Event: &remotegame.ServerMatchEvent_ErrorMessage{
						ErrorMessage: err.Error(),
					},
				})
			}

		case *remotegame.ClientMatchEvent_RecoverySnapshot:
			activeSession.HandleRecoverySnapshot(playerID, evt.RecoverySnapshot)

		case *remotegame.ClientMatchEvent_FinishMatch:
			if err := activeSession.FinishMatch(playerID, evt.FinishMatch); err != nil {
				stream.Send(&remotegame.ServerMatchEvent{
					Event: &remotegame.ServerMatchEvent_ErrorMessage{
						ErrorMessage: err.Error(),
					},
				})
			}

		case *remotegame.ClientMatchEvent_WebrtcSignal:
			activeSession.RelayWebRtcSignal(playerID, evt.WebrtcSignal)

		case *remotegame.ClientMatchEvent_HitZoom:
			activeSession.RelayHitZoom(playerID, evt.HitZoom)

		case *remotegame.ClientMatchEvent_PingTimestampMs:
			activeSession.RespondPing(playerID, evt.PingTimestampMs)
		}
	}

	if activeSession != nil && playerID != "" {
		activeSession.OnDisconnect(playerID)
	}

	return nil
}

func (s *Server) resolveSession(matchID, playerID, displayName string) (*MatchSession, error) {
	// Try existing session first
	if sess, err := s.sessionManager.GetSession(matchID); err == nil {
		return sess, nil
	}

	// Try from lobby by ID or MatchCode
	lobby, err := s.lobbyManager.GetLobbyByID(matchID)
	if err != nil {
		lobby, err = s.lobbyManager.GetLobbyByCode(matchID)
	}

	if err != nil {
		// Fallback: create ad-hoc 501 session with this player
		cfg := &remotegame.GameConfig{
			GameMode:       "x01",
			RulesetVersion: "1.0.0",
			SettingsJson:   `{"starting_score":501,"in_rule":"single","out_rule":"double","legs_to_win":1}`,
			DisplayName:    "501 Double Out",
		}
		return s.sessionManager.GetOrCreateSession(matchID, "DRT-100", cfg, []string{playerID})
	}

	// Check if session exists under lobby's actual MatchID
	if sess, err := s.sessionManager.GetSession(lobby.MatchID); err == nil {
		return sess, nil
	}

	playerIDs := make([]string, len(lobby.Participants))
	for i, p := range lobby.Participants {
		playerIDs[i] = p.PlayerId
	}

	sess, err := s.sessionManager.GetOrCreateSession(lobby.MatchID, lobby.MatchCode, lobby.Config, playerIDs)
	if err == nil {
		for _, p := range lobby.Participants {
			sess.SetPlayerDisplayName(p.PlayerId, p.DisplayName)
		}
	}
	return sess, err
}
