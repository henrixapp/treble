package server

import (
	"context"
	"net"
	"testing"
	"time"

	"google.golang.org/grpc"
	"google.golang.org/grpc/credentials/insecure"
	"google.golang.org/grpc/metadata"

	"treble-game-server/auth"
	"treble-game-server/database"
	"treble-game-server/remotegame"
)

func setupTestServer(t *testing.T, graceDuration time.Duration) (*Server, remotegame.RemoteGameServiceClient, func()) {
	db, err := database.InitDB(":memory:")
	if err != nil {
		t.Fatalf("failed to init db: %v", err)
	}

	secret := "test-secret-key-12345"
	authService := auth.NewAuthService(db, secret, 24*time.Hour)
	srv := NewServer(db, authService, secret, graceDuration)

	lis, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatalf("failed to listen: %v", err)
	}

	grpcServer := grpc.NewServer(
		grpc.UnaryInterceptor(auth.UnaryAuthInterceptor(secret)),
		grpc.StreamInterceptor(auth.StreamAuthInterceptor(secret)),
	)
	remotegame.RegisterRemoteGameServiceServer(grpcServer, srv)

	go grpcServer.Serve(lis)

	conn, err := grpc.NewClient(
		lis.Addr().String(),
		grpc.WithTransportCredentials(insecure.NewCredentials()),
	)
	if err != nil {
		t.Fatalf("failed to dial: %v", err)
	}

	client := remotegame.NewRemoteGameServiceClient(conn)

	cleanup := func() {
		conn.Close()
		grpcServer.Stop()
		lis.Close()
	}

	return srv, client, cleanup
}

func authContext(ctx context.Context, token string) context.Context {
	return metadata.NewOutgoingContext(ctx, metadata.Pairs("authorization", "Bearer "+token))
}

func TestServer_AuthAndProfile(t *testing.T) {
	_, client, cleanup := setupTestServer(t, 60*time.Second)
	defer cleanup()

	ctx := context.Background()

	// 1. Register User 1
	regResp, err := client.Register(ctx, &remotegame.RegisterRequest{
		Username:    "darthero",
		Email:       "hero@treble.app",
		Password:    "secret123",
		DisplayName: "Dart Hero",
	})
	if err != nil {
		t.Fatalf("register failed: %v", err)
	}
	if regResp.Token == "" || regResp.Profile.Username != "darthero" {
		t.Errorf("unexpected register response: %+v", regResp)
	}

	// 2. Login User 1
	loginResp, err := client.Login(ctx, &remotegame.LoginRequest{
		UsernameOrEmail: "darthero",
		Password:        "secret123",
	})
	if err != nil {
		t.Fatalf("login failed: %v", err)
	}
	if loginResp.Token == "" {
		t.Errorf("expected non-empty token")
	}

	// 3. Login with wrong password
	_, err = client.Login(ctx, &remotegame.LoginRequest{
		UsernameOrEmail: "darthero",
		Password:        "wrongpass",
	})
	if err == nil {
		t.Errorf("expected error on invalid password")
	}

	// 4. Federated Login
	fedResp, err := client.FederatedLogin(ctx, &remotegame.FederatedLoginRequest{
		Provider:    remotegame.FederatedLoginRequest_GOOGLE,
		IdToken:     "google-sub-987654321",
		DisplayName: "Google Player",
	})
	if err != nil {
		t.Fatalf("federated login failed: %v", err)
	}
	if fedResp.Profile.DisplayName != "Google Player" {
		t.Errorf("unexpected federated display name: %s", fedResp.Profile.DisplayName)
	}

	// 5. Get Profile
	authedCtx := authContext(ctx, loginResp.Token)
	profile, err := client.GetProfile(authedCtx, &remotegame.GetProfileRequest{})
	if err != nil {
		t.Fatalf("get profile failed: %v", err)
	}
	if profile.Username != "darthero" {
		t.Errorf("expected profile username darthero, got %s", profile.Username)
	}
}

func TestServer_LobbyManagement(t *testing.T) {
	_, client, cleanup := setupTestServer(t, 60*time.Second)
	defer cleanup()

	ctx := context.Background()

	// Register 2 players
	u1, _ := client.Register(ctx, &remotegame.RegisterRequest{
		Username: "p1", Password: "pw1", DisplayName: "Player One",
	})
	u2, _ := client.Register(ctx, &remotegame.RegisterRequest{
		Username: "p2", Password: "pw2", DisplayName: "Player Two",
	})

	ctx1 := authContext(ctx, u1.Token)
	ctx2 := authContext(ctx, u2.Token)

	// Host creates lobby
	lobbyState, err := client.CreateLobby(ctx1, &remotegame.CreateLobbyRequest{})
	if err != nil {
		t.Fatalf("create lobby failed: %v", err)
	}

	// Match code should follow DRT-XXX pattern
	if len(lobbyState.MatchCode) != 7 || lobbyState.MatchCode[:4] != "DRT-" {
		t.Errorf("unexpected match code format: %s", lobbyState.MatchCode)
	}
	if len(lobbyState.Participants) != 1 || !lobbyState.Participants[0].IsHost {
		t.Errorf("expected host participant in lobby")
	}

	// Player 2 joins lobby
	joinState, err := client.JoinLobby(ctx2, &remotegame.JoinLobbyRequest{
		MatchCode: lobbyState.MatchCode,
	})
	if err != nil {
		t.Fatalf("join lobby failed: %v", err)
	}
	if len(joinState.Participants) != 2 {
		t.Errorf("expected 2 participants, got %d", len(joinState.Participants))
	}
	if joinState.GameStarted {
		t.Errorf("expected game NOT to be marked started before host starts it")
	}

	// Host starts the match
	startedState, err := client.StartLobbyMatch(ctx1, &remotegame.JoinLobbyRequest{
		MatchCode: lobbyState.MatchCode,
	})
	if err != nil {
		t.Fatalf("start match failed: %v", err)
	}
	if !startedState.GameStarted {
		t.Errorf("expected game to be marked started after host starts match")
	}

	// Host initiates rematch
	rematchState, err := client.RematchLobby(ctx1, &remotegame.JoinLobbyRequest{
		MatchCode: lobbyState.MatchCode,
	})
	if err != nil {
		t.Fatalf("rematch failed: %v", err)
	}
	if rematchState.GameStarted {
		t.Errorf("expected rematch game_started to be reset to false")
	}
	if rematchState.MatchCode != lobbyState.MatchCode {
		t.Errorf("expected rematch match_code to be preserved")
	}
}

func TestServer_StreamMatch_FullFlow(t *testing.T) {
	srv, client, cleanup := setupTestServer(t, 200*time.Millisecond)
	defer cleanup()

	ctx := context.Background()

	// Create 2 users
	u1, _ := client.Register(ctx, &remotegame.RegisterRequest{
		Username: "hero1", Password: "pw", DisplayName: "Hero 1",
	})
	u2, _ := client.Register(ctx, &remotegame.RegisterRequest{
		Username: "hero2", Password: "pw", DisplayName: "Hero 2",
	})

	ctx1 := authContext(ctx, u1.Token)
	ctx2 := authContext(ctx, u2.Token)

	// Create & join lobby
	lobby, _ := client.CreateLobby(ctx1, &remotegame.CreateLobbyRequest{
		Config: &remotegame.GameConfig{
			GameType: remotegame.GameType_GAME_TYPE_X01,
			Config: &remotegame.GameConfig_X01{
				X01: &remotegame.X01Config{
					StartingScore: 301,
					InRule:        remotegame.InOutRule_SINGLE,
					OutRule:       remotegame.InOutRule_SINGLE,
					LegsToWin:     1,
				},
			},
		},
	})
	client.JoinLobby(ctx2, &remotegame.JoinLobbyRequest{MatchCode: lobby.MatchCode})

	internalLobby, _ := srv.GetLobbyManager().GetLobbyByCode(lobby.MatchCode)
	matchID := internalLobby.MatchID

	// Connect both players to StreamMatch
	stream1, err := client.StreamMatch(ctx1)
	if err != nil {
		t.Fatalf("stream1 dial failed: %v", err)
	}
	stream2, err := client.StreamMatch(ctx2)
	if err != nil {
		t.Fatalf("stream2 dial failed: %v", err)
	}

	// Initial JoinToken event from both
	stream1.Send(&remotegame.ClientMatchEvent{
		MatchId: matchID,
		Event:   &remotegame.ClientMatchEvent_JoinToken{JoinToken: u1.Token},
	})
	stream2.Send(&remotegame.ClientMatchEvent{
		MatchId: matchID,
		Event:   &remotegame.ClientMatchEvent_JoinToken{JoinToken: u2.Token},
	})

	// Both should receive initial snapshot
	init1, err := stream1.Recv()
	if err != nil || init1.GetSnapshot() == nil {
		t.Fatalf("stream1 initial snapshot failed: %v", err)
	}
	init2, err := stream2.Recv()
	if err != nil || init2.GetSnapshot() == nil {
		t.Fatalf("stream2 initial snapshot failed: %v", err)
	}

	if init1.GetSnapshot().ActivePlayerId != u1.Profile.PlayerId {
		t.Errorf("expected player1 to be active player initially")
	}

	// 1. StageThrow: Player 1 stages throw 1 (T20)
	stream1.Send(&remotegame.ClientMatchEvent{
		MatchId: matchID,
		Event: &remotegame.ClientMatchEvent_StageThrow{
			StageThrow: &remotegame.DartThrow{
				SlotIndex:  0,
				Sector:     20,
				Multiplier: 3,
			},
		},
	})

	// Player 2 should immediately receive ThrowStaged event!
	stagedEvt, err := stream2.Recv()
	if err != nil {
		t.Fatalf("stream2 failed receiving staged throw: %v", err)
	}
	if stagedEvt.GetThrowStaged() == nil || stagedEvt.GetThrowStaged().Sector != 20 {
		t.Errorf("expected ThrowStaged sector 20, got %+v", stagedEvt)
	}

	// 2. ClearSlot: Player 1 clears slot 0
	stream1.Send(&remotegame.ClientMatchEvent{
		MatchId: matchID,
		Event: &remotegame.ClientMatchEvent_ClearSlot{
			ClearSlot: 0,
		},
	})

	// Player 2 receives SlotCleared event!
	clearedEvt, err := stream2.Recv()
	if err != nil {
		t.Fatalf("stream2 failed receiving cleared slot: %v", err)
	}
	if clearedEvt.GetSlotCleared() != 0 {
		t.Errorf("expected slot 0 cleared, got %d", clearedEvt.GetSlotCleared())
	}

	// 3. StageThrow again (Slot 0: T20, Slot 1: T20, Slot 2: T20 = 180)
	stream1.Send(&remotegame.ClientMatchEvent{
		MatchId: matchID,
		Event: &remotegame.ClientMatchEvent_StageThrow{
			StageThrow: &remotegame.DartThrow{SlotIndex: 0, Sector: 20, Multiplier: 3},
		},
	})
	stream2.Recv() // drain staged

	stream1.Send(&remotegame.ClientMatchEvent{
		MatchId: matchID,
		Event: &remotegame.ClientMatchEvent_StageThrow{
			StageThrow: &remotegame.DartThrow{SlotIndex: 1, Sector: 20, Multiplier: 3},
		},
	})
	stream2.Recv() // drain staged

	stream1.Send(&remotegame.ClientMatchEvent{
		MatchId: matchID,
		Event: &remotegame.ClientMatchEvent_StageThrow{
			StageThrow: &remotegame.DartThrow{SlotIndex: 2, Sector: 20, Multiplier: 3},
		},
	})
	stream2.Recv() // drain staged

	// 4. CommitTurn: Player 1 commits
	stream1.Send(&remotegame.ClientMatchEvent{
		MatchId: matchID,
		Event: &remotegame.ClientMatchEvent_CommitTurn{
			CommitTurn: true,
		},
	})

	// Both receive TurnCommitted
	tc1, _ := stream1.Recv()
	tc2, _ := stream2.Recv()

	if tc1.GetTurnCommitted() == nil || tc2.GetTurnCommitted() == nil {
		t.Fatalf("expected TurnCommitted event")
	}

	// Player 1 remaining score: 301 - 180 = 121
	snap := tc1.GetTurnCommitted()
	if snap.Players[0].CurrentScore != 121 {
		t.Errorf("expected player 1 score 121, got %d", snap.Players[0].CurrentScore)
	}
	// Active player is now player 2!
	if snap.ActivePlayerId != u2.Profile.PlayerId {
		t.Errorf("expected active player to advance to player 2, got %s", snap.ActivePlayerId)
	}

	// 5. WebRTC signal relay: Player 2 sends offer to Player 1
	stream2.Send(&remotegame.ClientMatchEvent{
		MatchId: matchID,
		Event: &remotegame.ClientMatchEvent_WebrtcSignal{
			WebrtcSignal: &remotegame.WebRtcSignal{
				ToPlayerId: u1.Profile.PlayerId,
				Signal: &remotegame.WebRtcSignal_SdpOffer{
					SdpOffer: "v=0\r\no=alice...",
				},
			},
		},
	})

	rtcEvt, err := stream1.Recv()
	if err != nil || rtcEvt.GetWebrtcSignal() == nil {
		t.Fatalf("expected webrtc signal relay to player 1: %v", err)
	}
	if rtcEvt.GetWebrtcSignal().GetSdpOffer() != "v=0\r\no=alice..." {
		t.Errorf("unexpected sdp offer content: %s", rtcEvt.GetWebrtcSignal().GetSdpOffer())
	}

	// 6. HitZoom relay: Player 2 sends HitZoom snapshot
	stream2.Send(&remotegame.ClientMatchEvent{
		MatchId: matchID,
		Event: &remotegame.ClientMatchEvent_HitZoom{
			HitZoom: &remotegame.HitZoomData{
				Sector:    20,
				SlotIndex: 0,
				ImageJpeg: []byte{0xFF, 0xD8, 0xFF, 0xE0},
			},
		},
	})

	zoomEvt, err := stream1.Recv()
	if err != nil || zoomEvt.GetHitZoom() == nil {
		t.Fatalf("expected hit zoom relay to player 1: %v", err)
	}
	if zoomEvt.GetHitZoom().Sector != 20 {
		t.Errorf("expected sector 20 in hit zoom")
	}

	// 7. Ping / Pong
	stream1.Send(&remotegame.ClientMatchEvent{
		MatchId: matchID,
		Event: &remotegame.ClientMatchEvent_PingTimestampMs{
			PingTimestampMs: 123456789,
		},
	})
	pongEvt, err := stream1.Recv()
	if err != nil || pongEvt.GetPongTimestampMs() != 123456789 {
		t.Errorf("expected pong timestamp 123456789, got %v", pongEvt)
	}
}

func TestServer_StreamMatch_GraceWindowAndForfeit(t *testing.T) {
	// Set grace window to 100ms for fast unit test
	_, client, cleanup := setupTestServer(t, 100*time.Millisecond)
	defer cleanup()

	ctx := context.Background()

	u1, _ := client.Register(ctx, &remotegame.RegisterRequest{
		Username: "g1", Password: "pw", DisplayName: "Grace 1",
	})
	u2, _ := client.Register(ctx, &remotegame.RegisterRequest{
		Username: "g2", Password: "pw", DisplayName: "Grace 2",
	})

	ctx1 := authContext(ctx, u1.Token)
	ctx2 := authContext(ctx, u2.Token)

	lobby, _ := client.CreateLobby(ctx1, &remotegame.CreateLobbyRequest{})
	client.JoinLobby(ctx2, &remotegame.JoinLobbyRequest{MatchCode: lobby.MatchCode})

	stream1, _ := client.StreamMatch(ctx1)
	stream2, _ := client.StreamMatch(ctx2)

	// Stream 1 joins
	stream1.Send(&remotegame.ClientMatchEvent{
		MatchId: "match_" + lobby.MatchCode,
		Event:   &remotegame.ClientMatchEvent_JoinToken{JoinToken: u1.Token},
	})
	stream1.Recv() // initial snapshot

	// Stream 2 joins
	stream2.Send(&remotegame.ClientMatchEvent{
		MatchId: "match_" + lobby.MatchCode,
		Event:   &remotegame.ClientMatchEvent_JoinToken{JoinToken: u2.Token},
	})
	stream2.Recv() // initial snapshot

	// Player 2 closes stream (disconnects)
	stream2.CloseSend()

	// Player 1 should receive PlayerDisconnected
	disconnEvt, err := stream1.Recv()
	if err != nil || disconnEvt.GetPlayerDisconnected() != u2.Profile.PlayerId {
		t.Fatalf("expected PlayerDisconnected for player 2: %v, evt: %v", err, disconnEvt)
	}

	// Wait for grace window (100ms) to expire
	time.Sleep(150 * time.Millisecond)

	// Player 1 should receive MatchWon because Player 2 forfeited
	wonEvt, err := stream1.Recv()
	if err != nil || wonEvt.GetMatchWon() != u1.Profile.PlayerId {
		t.Fatalf("expected MatchWon for player 1 after grace timeout: %v, evt: %v", err, wonEvt)
	}
}

func TestServer_StreamMatch_ReconnectWithinGraceWindow(t *testing.T) {
	// 500ms grace window
	_, client, cleanup := setupTestServer(t, 500*time.Millisecond)
	defer cleanup()

	ctx := context.Background()

	u1, _ := client.Register(ctx, &remotegame.RegisterRequest{
		Username: "rec1", Password: "pw", DisplayName: "Reconnect 1",
	})
	u2, _ := client.Register(ctx, &remotegame.RegisterRequest{
		Username: "rec2", Password: "pw", DisplayName: "Reconnect 2",
	})

	ctx1 := authContext(ctx, u1.Token)
	ctx2 := authContext(ctx, u2.Token)

	lobby, _ := client.CreateLobby(ctx1, &remotegame.CreateLobbyRequest{})
	client.JoinLobby(ctx2, &remotegame.JoinLobbyRequest{MatchCode: lobby.MatchCode})

	matchID := "match_" + lobby.MatchCode

	stream1, _ := client.StreamMatch(ctx1)
	stream2, _ := client.StreamMatch(ctx2)

	stream1.Send(&remotegame.ClientMatchEvent{
		MatchId: matchID,
		Event:   &remotegame.ClientMatchEvent_JoinToken{JoinToken: u1.Token},
	})
	stream1.Recv() // snapshot

	stream2.Send(&remotegame.ClientMatchEvent{
		MatchId: matchID,
		Event:   &remotegame.ClientMatchEvent_JoinToken{JoinToken: u2.Token},
	})
	stream2.Recv() // snapshot

	// Player 2 disconnects
	stream2.CloseSend()

	// Player 1 receives PlayerDisconnected
	disconnEvt, err := stream1.Recv()
	if err != nil || disconnEvt.GetPlayerDisconnected() != u2.Profile.PlayerId {
		t.Fatalf("expected PlayerDisconnected: %v, evt: %v", err, disconnEvt)
	}

	// Reconnect player 2 quickly (within 50ms < 500ms grace window)
	time.Sleep(30 * time.Millisecond)

	reconnectedStream2, err := client.StreamMatch(ctx2)
	if err != nil {
		t.Fatalf("failed to reconnect stream2: %v", err)
	}

	reconnectedStream2.Send(&remotegame.ClientMatchEvent{
		MatchId: matchID,
		Event:   &remotegame.ClientMatchEvent_JoinToken{JoinToken: u2.Token},
	})

	// Reconnected player 2 gets fresh snapshot
	snapEvt, err := reconnectedStream2.Recv()
	if err != nil || snapEvt.GetSnapshot() == nil {
		t.Fatalf("reconnected player 2 failed to receive snapshot: %v, evt: %v", err, snapEvt)
	}

	// Player 1 receives PlayerReconnected
	reconnEvt, err := stream1.Recv()
	if err != nil || reconnEvt.GetPlayerReconnected() != u2.Profile.PlayerId {
		t.Fatalf("expected PlayerReconnected on player 1: %v, evt: %v", err, reconnEvt)
	}

	// Sleep past the initial grace window duration to ensure no forfeit occurred
	time.Sleep(550 * time.Millisecond)

	// Verify that match is still ongoing (not forfeited)
	if snapEvt.GetSnapshot().IsFinished {
		t.Errorf("match should not be finished after timely reconnection")
	}
}

