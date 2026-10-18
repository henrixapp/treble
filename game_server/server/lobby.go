package server

import (
	"crypto/rand"
	"errors"
	"fmt"
	"math/big"
	"sync"

	"github.com/google/uuid"

	"treble-game-server/remotegame"
)

var (
	ErrLobbyNotFound     = errors.New("lobby not found")
	ErrLobbyFull         = errors.New("lobby is full")
	ErrLobbyAlreadyStarted = errors.New("game already started")
)

// Lobby holds state for a game staging lobby before match starts.
type Lobby struct {
	mu           sync.Mutex
	MatchCode    string
	MatchID      string
	Config       *remotegame.GameConfig
	Participants []*remotegame.LobbyParticipant
	GameStarted  bool
}

// LobbyManager manages all active lobbies.
type LobbyManager struct {
	mu            sync.RWMutex
	lobbiesByCode map[string]*Lobby
	lobbiesByID   map[string]*Lobby
}

// NewLobbyManager creates a new LobbyManager.
func NewLobbyManager() *LobbyManager {
	return &LobbyManager{
		lobbiesByCode: make(map[string]*Lobby),
		lobbiesByID:   make(map[string]*Lobby),
	}
}

// GenerateMatchCode produces a 6-character alphanumeric code in format "DRT-824" or "DRT-XYZ".
func (m *LobbyManager) generateUniqueMatchCode() string {
	const chars = "23456789ABCDEFGHJKLMNPQRSTUVWXYZ"
	for {
		b := make([]byte, 3)
		for i := 0; i < 3; i++ {
			num, _ := rand.Int(rand.Reader, big.NewInt(int64(len(chars))))
			b[i] = chars[num.Int64()]
		}
		code := fmt.Sprintf("DRT-%s", string(b))
		if _, exists := m.lobbiesByCode[code]; !exists {
			return code
		}
	}
}

// CreateLobby creates a new lobby with the requesting player as host.
func (m *LobbyManager) CreateLobby(hostPlayerID, displayName string, config *remotegame.GameConfig) (*remotegame.LobbyState, string, error) {
	m.mu.Lock()
	defer m.mu.Unlock()

	matchCode := m.generateUniqueMatchCode()
	matchID := "match_" + uuid.New().String()

	lobby := &Lobby{
		MatchCode: matchCode,
		MatchID:   matchID,
		Config:    config,
		Participants: []*remotegame.LobbyParticipant{
			{
				PlayerId:    hostPlayerID,
				DisplayName: displayName,
				IsReady:     true,
				IsHost:      true,
			},
		},
		GameStarted: false,
	}

	m.lobbiesByCode[matchCode] = lobby
	m.lobbiesByID[matchID] = lobby

	return lobby.ToProto(), matchID, nil
}

// JoinLobby joins an existing lobby by match code.
func (m *LobbyManager) JoinLobby(matchCode, playerID, displayName string) (*remotegame.LobbyState, string, error) {
	m.mu.Lock()
	defer m.mu.Unlock()

	lobby, exists := m.lobbiesByCode[matchCode]
	if !exists {
		return nil, "", ErrLobbyNotFound
	}

	lobby.mu.Lock()
	defer lobby.mu.Unlock()

	if lobby.GameStarted {
		return nil, "", ErrLobbyAlreadyStarted
	}

	// Check if already in lobby
	for _, p := range lobby.Participants {
		if p.PlayerId == playerID {
			p.DisplayName = displayName
			return lobby.ToProto(), lobby.MatchID, nil
		}
	}

	if len(lobby.Participants) >= 8 {
		return nil, "", ErrLobbyFull
	}

	lobby.Participants = append(lobby.Participants, &remotegame.LobbyParticipant{
		PlayerId:    playerID,
		DisplayName: displayName,
		IsReady:     true,
		IsHost:      false,
	})

	// When 2 or more players join and are ready, game can start
	if len(lobby.Participants) >= 2 {
		lobby.GameStarted = true
	}

	return lobby.ToProto(), lobby.MatchID, nil
}

// GetLobbyByCode retrieves a lobby by its match code.
func (m *LobbyManager) GetLobbyByCode(matchCode string) (*Lobby, error) {
	m.mu.RLock()
	defer m.mu.RUnlock()

	lobby, exists := m.lobbiesByCode[matchCode]
	if !exists {
		return nil, ErrLobbyNotFound
	}
	return lobby, nil
}

// GetLobbyByID retrieves a lobby by match ID.
func (m *LobbyManager) GetLobbyByID(matchID string) (*Lobby, error) {
	m.mu.RLock()
	defer m.mu.RUnlock()

	lobby, exists := m.lobbiesByID[matchID]
	if !exists {
		return nil, ErrLobbyNotFound
	}
	return lobby, nil
}

// ToProto converts internal lobby state to protobuf message.
func (l *Lobby) ToProto() *remotegame.LobbyState {
	participantsCopy := make([]*remotegame.LobbyParticipant, len(l.Participants))
	for i, p := range l.Participants {
		participantsCopy[i] = &remotegame.LobbyParticipant{
			PlayerId:    p.PlayerId,
			DisplayName: p.DisplayName,
			IsReady:     p.IsReady,
			IsHost:      p.IsHost,
		}
	}

	return &remotegame.LobbyState{
		MatchCode:    l.MatchCode,
		Config:       l.Config,
		Participants: participantsCopy,
		GameStarted:  l.GameStarted,
	}
}

// LobbyCount returns the number of active staging lobbies.
func (m *LobbyManager) LobbyCount() int {
	m.mu.RLock()
	defer m.mu.RUnlock()
	return len(m.lobbiesByID)
}
