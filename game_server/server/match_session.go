package server

import (
	"encoding/json"
	"errors"
	"sync"
	"time"

	"gorm.io/gorm"

	"treble-game-server/database"
	"treble-game-server/remotegame"
)

var (
	ErrSessionNotFound     = errors.New("match session not found")
	ErrNotActivePlayer     = errors.New("not the active player")
	ErrSlotIndexOutOfRange = errors.New("slot index must be between 0 and 2")
	ErrMatchFinished       = errors.New("match has finished")
)

// StreamSender abstracts gRPC stream sending.
type StreamSender interface {
	Send(*remotegame.ServerMatchEvent) error
}

type participantConn struct {
	playerID        string
	displayName     string
	sendCh          chan *remotegame.ServerMatchEvent
	hasConnected    bool
	isConnected     bool
	disconnectTimer *time.Timer
	doneCh          chan struct{}
}

// MatchSession controls the live replicated turn relay and real-time sync for a match.
type MatchSession struct {
	mu            sync.Mutex
	matchID       string
	matchCode     string
	config        *remotegame.GameConfig
	participants  map[string]*participantConn
	playerOrder   []string
	stagedThrows  map[int32]*remotegame.DartThrow
	turns         []*remotegame.TurnBroadcast
	db            *gorm.DB
	graceDuration time.Duration

	isClosed bool
}

// NewMatchSession creates an active match session.
func NewMatchSession(
	matchID, matchCode string,
	config *remotegame.GameConfig,
	playerIDs []string,
	db *gorm.DB,
	graceDuration time.Duration,
) (*MatchSession, error) {
	if graceDuration <= 0 {
		graceDuration = 60 * time.Second
	}

	session := &MatchSession{
		matchID:       matchID,
		matchCode:     matchCode,
		config:        config,
		participants:  make(map[string]*participantConn),
		playerOrder:   playerIDs,
		stagedThrows:  make(map[int32]*remotegame.DartThrow),
		turns:         make([]*remotegame.TurnBroadcast, 0),
		db:            db,
		graceDuration: graceDuration,
	}

	for _, pid := range playerIDs {
		session.participants[pid] = &participantConn{
			playerID:    pid,
			isConnected: false,
			sendCh:      make(chan *remotegame.ServerMatchEvent, 128),
			doneCh:      make(chan struct{}),
		}
	}

	return session, nil
}

// SetPlayerDisplayName updates the cached display name for a participant.
func (s *MatchSession) SetPlayerDisplayName(playerID, displayName string) {
	s.mu.Lock()
	defer s.mu.Unlock()

	if part, ok := s.participants[playerID]; ok {
		part.displayName = displayName
	}
}

// RegisterConnection attaches a player's stream to this session.
func (s *MatchSession) RegisterConnection(playerID, displayName string, sender StreamSender) error {
	s.mu.Lock()
	defer s.mu.Unlock()

	part, exists := s.participants[playerID]
	if !exists {
		part = &participantConn{
			playerID:    playerID,
			displayName: displayName,
			sendCh:      make(chan *remotegame.ServerMatchEvent, 128),
			doneCh:      make(chan struct{}),
		}
		s.participants[playerID] = part
		s.playerOrder = append(s.playerOrder, playerID)
	} else if displayName != "" {
		part.displayName = displayName
	}

	isReconnect := part.hasConnected && !part.isConnected
	if part.disconnectTimer != nil {
		part.disconnectTimer.Stop()
		part.disconnectTimer = nil
	}

	part.hasConnected = true
	part.isConnected = true
	part.doneCh = make(chan struct{})
	go s.runSenderPump(part, sender)

	// Send turn replay history and game configuration on join/reconnect
	s.sendDirect(part, &remotegame.ServerMatchEvent{
		Event: &remotegame.ServerMatchEvent_ReplayTurns{
			ReplayTurns: &remotegame.ReplayTurnsResponse{
				Config:    s.config,
				Turns:     s.turns,
				PlayerIds: s.playerOrder,
			},
		},
	})

	if isReconnect {
		s.broadcastToOthersLocked(playerID, &remotegame.ServerMatchEvent{
			Event: &remotegame.ServerMatchEvent_PlayerReconnected{
				PlayerReconnected: playerID,
			},
		})
	}

	return nil
}

// OnDisconnect initiates the Grace Window for disconnected player.
func (s *MatchSession) OnDisconnect(playerID string) {
	s.mu.Lock()
	defer s.mu.Unlock()

	part, exists := s.participants[playerID]
	if !exists || !part.isConnected {
		return
	}

	part.isConnected = false
	close(part.doneCh)

	if s.isClosed {
		return
	}

	s.broadcastToOthersLocked(playerID, &remotegame.ServerMatchEvent{
		Event: &remotegame.ServerMatchEvent_PlayerDisconnected{
			PlayerDisconnected: playerID,
		},
	})

	part.disconnectTimer = time.AfterFunc(s.graceDuration, func() {
		s.handleGraceWindowExpired(playerID)
	})
}

func (s *MatchSession) handleGraceWindowExpired(playerID string) {
	s.mu.Lock()
	defer s.mu.Unlock()

	part, exists := s.participants[playerID]
	if !exists || part.isConnected || s.isClosed {
		return
	}

	// Forfeit to the first connected opponent
	var winnerID string
	for _, pid := range s.playerOrder {
		if pid != playerID {
			winnerID = pid
			break
		}
	}

	s.finishMatchInternalLocked(winnerID, nil, "{\"forfeit\":true}")
}

// StageThrow previews a throw before commit.
func (s *MatchSession) StageThrow(playerID string, throw *remotegame.DartThrow) error {
	s.mu.Lock()
	defer s.mu.Unlock()

	if s.isClosed {
		return ErrMatchFinished
	}
	if throw == nil || throw.SlotIndex < 0 || throw.SlotIndex > 2 {
		return ErrSlotIndexOutOfRange
	}

	s.stagedThrows[throw.SlotIndex] = throw

	s.broadcastToOthersLocked(playerID, &remotegame.ServerMatchEvent{
		Event: &remotegame.ServerMatchEvent_ThrowStaged{
			ThrowStaged: throw,
		},
	})

	return nil
}

// ClearSlot removes an uncommitted staged throw.
func (s *MatchSession) ClearSlot(playerID string, slotIndex int32) error {
	s.mu.Lock()
	defer s.mu.Unlock()

	if s.isClosed {
		return ErrMatchFinished
	}
	if slotIndex < 0 || slotIndex > 2 {
		return ErrSlotIndexOutOfRange
	}

	delete(s.stagedThrows, slotIndex)

	s.broadcastToOthersLocked(playerID, &remotegame.ServerMatchEvent{
		Event: &remotegame.ServerMatchEvent_SlotCleared{
			SlotCleared: slotIndex,
		},
	})

	return nil
}

// CommitTurn commits a completed turn and broadcasts it to all participants.
func (s *MatchSession) CommitTurn(playerID string, commit *remotegame.TurnCommit) (*remotegame.TurnBroadcast, error) {
	s.mu.Lock()
	defer s.mu.Unlock()

	if s.isClosed {
		return nil, ErrMatchFinished
	}

	if commit == nil {
		return nil, errors.New("empty turn commit")
	}

	if commit.PlayerId == "" {
		commit.PlayerId = playerID
	}

	// Reset staged throws
	s.stagedThrows = make(map[int32]*remotegame.DartThrow)

	now := time.Now().UnixMilli()
	throwsBytes, _ := json.Marshal(commit.Throws)

	if s.db != nil {
		turnRec := database.TurnRecord{
			MatchID:     s.matchID,
			PlayerID:    commit.PlayerId,
			TurnIndex:   commit.TurnIndex,
			LegIndex:    commit.LegIndex,
			ThrowsJSON:  string(throwsBytes),
			StateHash:   commit.StateHash,
			TimestampMS: now,
			CreatedAt:   time.Now(),
		}
		s.db.Create(&turnRec)
	}

	broadcast := &remotegame.TurnBroadcast{
		TurnIndex:   commit.TurnIndex,
		PlayerId:    commit.PlayerId,
		Throws:      commit.Throws,
		StateHash:   commit.StateHash,
		LegIndex:    commit.LegIndex,
		TimestampMs: now,
	}

	s.turns = append(s.turns, broadcast)

	s.broadcastAllLocked(&remotegame.ServerMatchEvent{
		Event: &remotegame.ServerMatchEvent_TurnCommitted{
			TurnCommitted: broadcast,
		},
	})

	return broadcast, nil
}

// HandleRecoverySnapshot relays a host state recovery snapshot to all other participants.
func (s *MatchSession) HandleRecoverySnapshot(fromPlayerID string, snapshot *remotegame.HostRecoverySnapshot) {
	s.mu.Lock()
	defer s.mu.Unlock()

	s.broadcastToOthersLocked(fromPlayerID, &remotegame.ServerMatchEvent{
		Event: &remotegame.ServerMatchEvent_RecoverySnapshot{
			RecoverySnapshot: snapshot,
		},
	})
}

// FinishMatch concludes a match session, records stats, and broadcasts the finished event.
func (s *MatchSession) FinishMatch(playerID string, req *remotegame.FinishMatchRequest) error {
	s.mu.Lock()
	defer s.mu.Unlock()

	if s.isClosed {
		return nil
	}

	if req == nil {
		return errors.New("empty finish match request")
	}

	s.finishMatchInternalLocked(req.WinnerPlayerId, req.PlayerStats, req.MatchSummaryJson)
	return nil
}

func (s *MatchSession) finishMatchInternalLocked(winnerID string, playerStats []*remotegame.PlayerMatchStats, summaryJSON string) {
	if s.isClosed {
		return
	}
	s.isClosed = true

	for _, part := range s.participants {
		if part.disconnectTimer != nil {
			part.disconnectTimer.Stop()
			part.disconnectTimer = nil
		}
	}

	if s.db != nil {
		configBytes, _ := json.Marshal(s.config)
		gameMode := ""
		rulesetVer := ""
		if s.config != nil {
			gameMode = s.config.GameMode
			rulesetVer = s.config.RulesetVersion
		}

		record := database.MatchRecord{
			ID:               s.matchID,
			MatchCode:        s.matchCode,
			GameMode:         gameMode,
			RulesetVersion:   rulesetVer,
			ConfigJSON:       string(configBytes),
			WinnerID:         winnerID,
			IsFinished:       true,
			StatsSummaryJSON: summaryJSON,
		}
		s.db.Save(&record)

		statsToRecord := playerStats
		if len(statsToRecord) == 0 {
			for _, pid := range s.playerOrder {
				statsToRecord = append(statsToRecord, &remotegame.PlayerMatchStats{PlayerId: pid})
			}
		}

		_ = database.UpdatePlayerStats(s.db, winnerID, statsToRecord)
	}

	s.broadcastAllLocked(&remotegame.ServerMatchEvent{
		Event: &remotegame.ServerMatchEvent_MatchFinished{
			MatchFinished: &remotegame.MatchFinishedEvent{
				WinnerPlayerId: winnerID,
				PlayerStats:    playerStats,
			},
		},
	})
}

// RelayWebRtcSignal forwards WebRTC signaling data between opponents.
func (s *MatchSession) RelayWebRtcSignal(fromPlayerID string, signal *remotegame.WebRtcSignal) {
	s.mu.Lock()
	defer s.mu.Unlock()

	signal.FromPlayerId = fromPlayerID

	event := &remotegame.ServerMatchEvent{
		Event: &remotegame.ServerMatchEvent_WebrtcSignal{
			WebrtcSignal: signal,
		},
	}

	if signal.ToPlayerId != "" {
		if part, ok := s.participants[signal.ToPlayerId]; ok && part.isConnected {
			s.sendDirect(part, event)
			return
		}
	}

	s.broadcastToOthersLocked(fromPlayerID, event)
}

// RelayHitZoom sends cropped dart hit image to opponent(s).
func (s *MatchSession) RelayHitZoom(fromPlayerID string, hitZoom *remotegame.HitZoomData) {
	s.mu.Lock()
	defer s.mu.Unlock()

	s.broadcastToOthersLocked(fromPlayerID, &remotegame.ServerMatchEvent{
		Event: &remotegame.ServerMatchEvent_HitZoom{
			HitZoom: hitZoom,
		},
	})
}

// RespondPing sends pong with ping timestamp.
func (s *MatchSession) RespondPing(playerID string, pingMs int64) {
	s.mu.Lock()
	defer s.mu.Unlock()

	if part, ok := s.participants[playerID]; ok && part.isConnected {
		s.sendDirect(part, &remotegame.ServerMatchEvent{
			Event: &remotegame.ServerMatchEvent_PongTimestampMs{
				PongTimestampMs: pingMs,
			},
		})
	}
}

// IsFinished returns whether the match session has concluded.
func (s *MatchSession) IsFinished() bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.isClosed
}

func (s *MatchSession) runSenderPump(part *participantConn, sender StreamSender) {
	for {
		select {
		case <-part.doneCh:
			return
		case msg, ok := <-part.sendCh:
			if !ok {
				return
			}
			if err := sender.Send(msg); err != nil {
				return
			}
		}
	}
}

func (s *MatchSession) sendDirect(part *participantConn, event *remotegame.ServerMatchEvent) {
	select {
	case part.sendCh <- event:
	default:
		// Drop message if channel is full to prevent deadlock
	}
}

func (s *MatchSession) broadcastToOthersLocked(senderID string, event *remotegame.ServerMatchEvent) {
	for pid, part := range s.participants {
		if pid != senderID && part.isConnected {
			s.sendDirect(part, event)
		}
	}
}

func (s *MatchSession) broadcastAllLocked(event *remotegame.ServerMatchEvent) {
	for _, part := range s.participants {
		if part.isConnected {
			s.sendDirect(part, event)
		}
	}
}
