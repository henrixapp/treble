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
	lobbyState, err := client.CreateLobby(ctx1, &remotegame.CreateLobbyRequest{
		Config: &remotegame.GameConfig{
			GameMode:       "x01",
			RulesetVersion: "1.0.0",
			SettingsJson:   `{"starting_score":501}`,
			DisplayName:    "501 Double Out",
		},
	})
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
	lobby, err := client.CreateLobby(ctx1, &remotegame.CreateLobbyRequest{
		Config: &remotegame.GameConfig{
			GameMode:       "x01",
			RulesetVersion: "1.0.0",
			SettingsJson:   `{"starting_score":301,"in_rule":"single","out_rule":"single","legs_to_win":1}`,
			DisplayName:    "301 Open Out",
		},
	})
	if err != nil {
		t.Fatalf("failed to create lobby: %v", err)
	}

	_, err = client.JoinLobby(ctx2, &remotegame.JoinLobbyRequest{MatchCode: lobby.MatchCode})
	if err != nil {
		t.Fatalf("failed to join lobby: %v", err)
	}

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

	// Both should receive initial replay turns
	init1, err := stream1.Recv()
	if err != nil || init1.GetReplayTurns() == nil {
		t.Fatalf("stream1 initial replay_turns failed: %v", err)
	}
	init2, err := stream2.Recv()
	if err != nil || init2.GetReplayTurns() == nil {
		t.Fatalf("stream2 initial replay_turns failed: %v", err)
	}

	if init1.GetReplayTurns().Config.GameMode != "x01" {
		t.Errorf("expected game_mode x01, got %s", init1.GetReplayTurns().Config.GameMode)
	}
	if len(init1.GetReplayTurns().Turns) != 0 {
		t.Errorf("expected 0 turns initially, got %d", len(init1.GetReplayTurns().Turns))
	}

	// 1. StageThrow: Player 1 stages throw 0 (T20)
	stream1.Send(&remotegame.ClientMatchEvent{
		MatchId: matchID,
		Event: &remotegame.ClientMatchEvent_StageThrow{
			StageThrow: &remotegame.DartThrow{
				SlotIndex:  0,
				Sector:     20,
				Multiplier: 3,
				ScoreValue: 60,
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
			StageThrow: &remotegame.DartThrow{SlotIndex: 0, Sector: 20, Multiplier: 3, ScoreValue: 60},
		},
	})
	stream2.Recv() // drain staged

	stream1.Send(&remotegame.ClientMatchEvent{
		MatchId: matchID,
		Event: &remotegame.ClientMatchEvent_StageThrow{
			StageThrow: &remotegame.DartThrow{SlotIndex: 1, Sector: 20, Multiplier: 3, ScoreValue: 60},
		},
	})
	stream2.Recv() // drain staged

	stream1.Send(&remotegame.ClientMatchEvent{
		MatchId: matchID,
		Event: &remotegame.ClientMatchEvent_StageThrow{
			StageThrow: &remotegame.DartThrow{SlotIndex: 2, Sector: 20, Multiplier: 3, ScoreValue: 60},
		},
	})
	stream2.Recv() // drain staged

	// 4. CommitTurn: Player 1 commits turn with state hash
	stream1.Send(&remotegame.ClientMatchEvent{
		MatchId: matchID,
		Event: &remotegame.ClientMatchEvent_CommitTurn{
			CommitTurn: &remotegame.TurnCommit{
				TurnIndex: 0,
				PlayerId:  u1.Profile.PlayerId,
				Throws: []*remotegame.DartThrow{
					{SlotIndex: 0, Sector: 20, Multiplier: 3, ScoreValue: 60},
					{SlotIndex: 1, Sector: 20, Multiplier: 3, ScoreValue: 60},
					{SlotIndex: 2, Sector: 20, Multiplier: 3, ScoreValue: 60},
				},
				StateHash: "hash_turn_0",
				LegIndex:  0,
			},
		},
	})

	// Both receive TurnCommitted
	tc1, err := stream1.Recv()
	if err != nil || tc1.GetTurnCommitted() == nil {
		t.Fatalf("stream1 failed receiving TurnCommitted: %v", err)
	}
	tc2, err := stream2.Recv()
	if err != nil || tc2.GetTurnCommitted() == nil {
		t.Fatalf("stream2 failed receiving TurnCommitted: %v", err)
	}

	bcast := tc1.GetTurnCommitted()
	if bcast.TurnIndex != 0 || bcast.PlayerId != u1.Profile.PlayerId || bcast.StateHash != "hash_turn_0" {
		t.Errorf("unexpected turn broadcast: %+v", bcast)
	}
	if len(bcast.Throws) != 3 {
		t.Errorf("expected 3 throws in broadcast, got %d", len(bcast.Throws))
	}

	// 5. RecoverySnapshot relay: Player 1 (Host) broadcasts state recovery snapshot
	stream1.Send(&remotegame.ClientMatchEvent{
		MatchId: matchID,
		Event: &remotegame.ClientMatchEvent_RecoverySnapshot{
			RecoverySnapshot: &remotegame.HostRecoverySnapshot{
				TurnIndex: 0,
				StateJson: `{"p1_remaining":121,"p2_remaining":301}`,
				StateHash: "hash_turn_0",
			},
		},
	})

	recEvt, err := stream2.Recv()
	if err != nil || recEvt.GetRecoverySnapshot() == nil {
		t.Fatalf("stream2 failed receiving RecoverySnapshot: %v", err)
	}
	if recEvt.GetRecoverySnapshot().StateHash != "hash_turn_0" {
		t.Errorf("unexpected recovery state hash: %s", recEvt.GetRecoverySnapshot().StateHash)
	}

	// 6. WebRTC signal relay: Player 2 sends offer to Player 1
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

	// 7. HitZoom relay: Player 2 sends HitZoom snapshot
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

	// 8. Ping / Pong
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

	// 9. FinishMatch: Host signals match completion with final stats
	stream1.Send(&remotegame.ClientMatchEvent{
		MatchId: matchID,
		Event: &remotegame.ClientMatchEvent_FinishMatch{
			FinishMatch: &remotegame.FinishMatchRequest{
				WinnerPlayerId: u1.Profile.PlayerId,
				PlayerStats: []*remotegame.PlayerMatchStats{
					{
						PlayerId:           u1.Profile.PlayerId,
						Average:            100.2,
						CheckoutPercentage: 50.0,
						TotalPoints:        301,
						TotalThrows:        9,
					},
					{
						PlayerId:           u2.Profile.PlayerId,
						Average:            60.0,
						CheckoutPercentage: 0.0,
						TotalPoints:        180,
						TotalThrows:        9,
					},
				},
				MatchSummaryJson: `{"mode":"x01","legs_played":1}`,
			},
		},
	})

	fin1, err := stream1.Recv()
	if err != nil || fin1.GetMatchFinished() == nil {
		t.Fatalf("stream1 expected match finished event: %v", err)
	}
	fin2, err := stream2.Recv()
	if err != nil || fin2.GetMatchFinished() == nil {
		t.Fatalf("stream2 expected match finished event: %v", err)
	}

	if fin1.GetMatchFinished().WinnerPlayerId != u1.Profile.PlayerId {
		t.Errorf("expected winner %s, got %s", u1.Profile.PlayerId, fin1.GetMatchFinished().WinnerPlayerId)
	}
	if len(fin1.GetMatchFinished().PlayerStats) != 2 {
		t.Errorf("expected 2 player stats in finished event")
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
	stream1.Recv() // initial replay turns

	// Stream 2 joins
	stream2.Send(&remotegame.ClientMatchEvent{
		MatchId: "match_" + lobby.MatchCode,
		Event:   &remotegame.ClientMatchEvent_JoinToken{JoinToken: u2.Token},
	})
	stream2.Recv() // initial replay turns

	// Player 2 closes stream (disconnects)
	stream2.CloseSend()

	// Player 1 should receive PlayerDisconnected
	disconnEvt, err := stream1.Recv()
	if err != nil || disconnEvt.GetPlayerDisconnected() != u2.Profile.PlayerId {
		t.Fatalf("expected PlayerDisconnected for player 2: %v, evt: %v", err, disconnEvt)
	}

	// Wait for grace window (100ms) to expire
	time.Sleep(150 * time.Millisecond)

	// Player 1 should receive MatchFinished because Player 2 forfeited
	wonEvt, err := stream1.Recv()
	if err != nil || wonEvt.GetMatchFinished() == nil {
		t.Fatalf("expected MatchFinished for player 1 after grace timeout: %v, evt: %v", err, wonEvt)
	}
	if wonEvt.GetMatchFinished().WinnerPlayerId != u1.Profile.PlayerId {
		t.Errorf("expected winner %s, got %s", u1.Profile.PlayerId, wonEvt.GetMatchFinished().WinnerPlayerId)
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
	stream1.Recv() // replay turns

	stream2.Send(&remotegame.ClientMatchEvent{
		MatchId: matchID,
		Event:   &remotegame.ClientMatchEvent_JoinToken{JoinToken: u2.Token},
	})
	stream2.Recv() // replay turns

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

	// Reconnected player 2 gets fresh replay turns
	replayEvt, err := reconnectedStream2.Recv()
	if err != nil || replayEvt.GetReplayTurns() == nil {
		t.Fatalf("reconnected player 2 failed to receive replay turns: %v, evt: %v", err, replayEvt)
	}

	// Player 1 receives PlayerReconnected
	reconnEvt, err := stream1.Recv()
	if err != nil || reconnEvt.GetPlayerReconnected() != u2.Profile.PlayerId {
		t.Fatalf("expected PlayerReconnected on player 1: %v, evt: %v", err, reconnEvt)
	}

	// Sleep past the initial grace window duration to ensure no forfeit occurred
	time.Sleep(550 * time.Millisecond)
}
