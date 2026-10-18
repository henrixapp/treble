package server

import (
	"encoding/json"
	"errors"
	"fmt"
	"sync"
	"time"

	"gorm.io/gorm"

	"treble-game-server/database"
	"treble-game-server/engine"
	"treble-game-server/remotegame"
)

var (
	ErrSessionNotFound   = errors.New("match session not found")
	ErrNotActivePlayer   = errors.New("not the active player")
	ErrSlotIndexOutOfRange = errors.New("slot index must be between 0 and 2")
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

// MatchSession controls the live state machine, real-time sync, and WebRTC relay for a match.
type MatchSession struct {
	mu           sync.Mutex
	matchID      string
	matchCode    string
	config       *remotegame.GameConfig
	engine       engine.GameEngine
	participants map[string]*participantConn
	playerOrder  []string
	stagedThrows map[int32]*remotegame.DartThrow
	db           *gorm.DB
	graceDuration time.Duration

	isClosed bool
}

// NewMatchSession creates an active match session with an authoritative engine.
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

	var gameEng engine.GameEngine
	var err error

	if config.GetGameType() == remotegame.GameType_GAME_TYPE_CRICKET {
		gameEng, err = engine.NewCricketEngine(matchID, matchCode, config, playerIDs)
	} else {
		gameEng, err = engine.NewX01Engine(matchID, matchCode, config, playerIDs)
	}
	if err != nil {
		return nil, fmt.Errorf("failed to initialize game engine: %w", err)
	}

	session := &MatchSession{
		matchID:       matchID,
		matchCode:     matchCode,
		config:        config,
		engine:        gameEng,
		participants:  make(map[string]*participantConn),
		playerOrder:   playerIDs,
		stagedThrows:  make(map[int32]*remotegame.DartThrow),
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

// RegisterConnection attaches a player's stream to this session.
func (s *MatchSession) RegisterConnection(playerID, displayName string, sender StreamSender) error {
	s.mu.Lock()
	defer s.mu.Unlock()

	part, exists := s.participants[playerID]
	if !exists {
		// New participant joining match
		part = &participantConn{
			playerID:    playerID,
			displayName: displayName,
			sendCh:      make(chan *remotegame.ServerMatchEvent, 128),
			doneCh:      make(chan struct{}),
		}
		s.participants[playerID] = part
		s.playerOrder = append(s.playerOrder, playerID)
	} else {
		part.displayName = displayName
	}

	if displayName != "" {
		s.engine.SetPlayerDisplayName(playerID, displayName)
	}

	isReconnect := part.hasConnected && !part.isConnected
	if part.disconnectTimer != nil {
		part.disconnectTimer.Stop()
		part.disconnectTimer = nil
	}

	part.hasConnected = true
	part.isConnected = true
	// Start sender pump
	part.doneCh = make(chan struct{})
	go s.runSenderPump(part, sender)

	// Send initial MatchSnapshot
	snapshot := s.engine.GetSnapshot()
	s.sendDirect(part, &remotegame.ServerMatchEvent{
		Event: &remotegame.ServerMatchEvent_Snapshot{
			Snapshot: snapshot,
		},
	})

	if isReconnect {
		// Broadcast reconnect to opponents
		s.broadcastToOthersLocked(playerID, &remotegame.ServerMatchEvent{
			Event: &remotegame.ServerMatchEvent_PlayerReconnected{
				PlayerReconnected: playerID,
			},
		})
	}

	return nil
}

// OnDisconnect initiates the 60s Grace Window.
func (s *MatchSession) OnDisconnect(playerID string) {
	s.mu.Lock()
	defer s.mu.Unlock()

	part, exists := s.participants[playerID]
	if !exists || !part.isConnected {
		return
	}

	part.isConnected = false
	close(part.doneCh)

	if s.engine.IsFinished() {
		return
	}

	// Broadcast player disconnected event
	s.broadcastToOthersLocked(playerID, &remotegame.ServerMatchEvent{
		Event: &remotegame.ServerMatchEvent_PlayerDisconnected{
			PlayerDisconnected: playerID,
		},
	})

	// Start Grace Window timer
	part.disconnectTimer = time.AfterFunc(s.graceDuration, func() {
		s.handleGraceWindowExpired(playerID)
	})
}

func (s *MatchSession) handleGraceWindowExpired(playerID string) {
	s.mu.Lock()
	defer s.mu.Unlock()

	part, exists := s.participants[playerID]
	if !exists || part.isConnected || s.engine.IsFinished() {
		return
	}

	// Player forfeited
	res, err := s.engine.Forfeit(playerID)
	if err == nil && res != nil {
		s.broadcastAllLocked(&remotegame.ServerMatchEvent{
			Event: &remotegame.ServerMatchEvent_MatchWon{
				MatchWon: res.WinnerID,
			},
		})
		s.persistMatchRecordLocked(res.WinnerID)
	}
}

// StageThrow previews a throw before commit.
func (s *MatchSession) StageThrow(playerID string, throw *remotegame.DartThrow) error {
	s.mu.Lock()
	defer s.mu.Unlock()

	if s.engine.IsFinished() {
		return engine.ErrMatchFinished
	}
	if s.engine.GetActivePlayerID() != playerID {
		return ErrNotActivePlayer
	}
	if throw.SlotIndex < 0 || throw.SlotIndex > 2 {
		return ErrSlotIndexOutOfRange
	}

	s.stagedThrows[throw.SlotIndex] = throw

	// Broadcast staged throw preview to opponent immediately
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

	if s.engine.IsFinished() {
		return engine.ErrMatchFinished
	}
	if s.engine.GetActivePlayerID() != playerID {
		return ErrNotActivePlayer
	}
	if slotIndex < 0 || slotIndex > 2 {
		return ErrSlotIndexOutOfRange
	}

	delete(s.stagedThrows, slotIndex)

	// Broadcast slot cleared to opponent
	s.broadcastToOthersLocked(playerID, &remotegame.ServerMatchEvent{
		Event: &remotegame.ServerMatchEvent_SlotCleared{
			SlotCleared: slotIndex,
		},
	})

	return nil
}

// CommitTurn finalizes the active turn with the authoritative game engine.
func (s *MatchSession) CommitTurn(playerID string) (*remotegame.MatchSnapshot, error) {
	s.mu.Lock()
	defer s.mu.Unlock()

	if s.engine.IsFinished() {
		return nil, engine.ErrMatchFinished
	}
	if s.engine.GetActivePlayerID() != playerID {
		return nil, ErrNotActivePlayer
	}

	// Order throws by slot index (0, 1, 2)
	orderedThrows := make([]*remotegame.DartThrow, 0, len(s.stagedThrows))
	for i := int32(0); i < 3; i++ {
		if t, ok := s.stagedThrows[i]; ok {
			orderedThrows = append(orderedThrows, t)
		}
	}

	res, err := s.engine.ProcessTurn(playerID, orderedThrows)
	if err != nil {
		return nil, err
	}

	// Reset staged throws
	s.stagedThrows = make(map[int32]*remotegame.DartThrow)

	if res.IsBust {
		s.broadcastAllLocked(&remotegame.ServerMatchEvent{
			Event: &remotegame.ServerMatchEvent_BustOccurred{
				BustOccurred: playerID,
			},
		})
	}

	if res.IsLegWon {
		s.broadcastAllLocked(&remotegame.ServerMatchEvent{
			Event: &remotegame.ServerMatchEvent_LegWon{
				LegWon: playerID,
			},
		})
	}

	if res.IsMatchWon {
		s.broadcastAllLocked(&remotegame.ServerMatchEvent{
			Event: &remotegame.ServerMatchEvent_MatchWon{
				MatchWon: res.WinnerID,
			},
		})
		s.persistMatchRecordLocked(res.WinnerID)
	}

	// Broadcast updated turn committed snapshot to all players
	s.broadcastAllLocked(&remotegame.ServerMatchEvent{
		Event: &remotegame.ServerMatchEvent_TurnCommitted{
			TurnCommitted: res.Snapshot,
		},
	})

	return res.Snapshot, nil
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

	// Default: send to all other participants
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

func (s *MatchSession) persistMatchRecordLocked(winnerID string) {
	if s.db == nil {
		return
	}

	configBytes, _ := json.Marshal(s.config)
	gameType := int32(s.config.GetGameType())

	record := database.MatchRecord{
		ID:         s.matchID,
		MatchCode:  s.matchCode,
		GameType:   gameType,
		ConfigJSON: string(configBytes),
		WinnerID:   winnerID,
		IsFinished: true,
	}

	s.db.Save(&record)

	// Update stats for all participating players
	for _, pid := range s.playerOrder {
		var stats database.PlayerStats
		if err := s.db.Where("user_id = ?", pid).First(&stats).Error; err == nil {
			stats.MatchesPlayed++
			if pid == winnerID {
				stats.MatchesWon++
			}
			s.db.Save(&stats)
		}
	}
}
