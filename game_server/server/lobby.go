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
	ErrLobbyNotFound       = errors.New("lobby not found")
	ErrLobbyFull           = errors.New("lobby is full")
	ErrLobbyAlreadyStarted = errors.New("game already started")
	ErrNotLobbyHost        = errors.New("only room host can perform this action")
	ErrNotEnoughPlayers    = errors.New("at least 2 players required to start match")
)

// Lobby holds state for a game staging lobby before match starts.
type Lobby struct {
	mu           sync.Mutex
	MatchCode    string
	MatchID      string
	Config       *remotegame.GameConfig
	Participants []*remotegame.LobbyParticipant
	GameStarted  bool
	IsClosed     bool
	Watchers     map[string]chan *remotegame.LobbyState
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

// generateUniqueMatchCode produces a 6-character alphanumeric code in format "DRT-824" or "DRT-XYZ".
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
		IsClosed:    false,
		Watchers:    make(map[string]chan *remotegame.LobbyState),
	}

	m.lobbiesByCode[matchCode] = lobby
	m.lobbiesByID[matchID] = lobby

	return lobby.ToProto(), matchID, nil
}

// JoinLobby joins an existing lobby by match code.
func (m *LobbyManager) JoinLobby(matchCode, playerID, displayName string) (*remotegame.LobbyState, string, error) {
	m.mu.Lock()
	lobby, exists := m.lobbiesByCode[matchCode]
	m.mu.Unlock()

	if !exists {
		return nil, "", ErrLobbyNotFound
	}

	lobby.mu.Lock()
	defer lobby.mu.Unlock()

	if lobby.IsClosed {
		return nil, "", ErrLobbyNotFound
	}

	if lobby.GameStarted {
		return nil, "", ErrLobbyAlreadyStarted
	}

	// Check if already in lobby
	for _, p := range lobby.Participants {
		if p.PlayerId == playerID {
			p.DisplayName = displayName
			lobby.broadcastLocked()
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

	lobby.broadcastLocked()
	return lobby.ToProto(), lobby.MatchID, nil
}

// WatchLobby subscribes to real-time updates for a lobby.
func (m *LobbyManager) WatchLobby(matchCode, playerID string) (chan *remotegame.LobbyState, func(), *remotegame.LobbyState, error) {
	m.mu.RLock()
	lobby, exists := m.lobbiesByCode[matchCode]
	m.mu.RUnlock()

	if !exists {
		return nil, nil, nil, ErrLobbyNotFound
	}

	lobby.mu.Lock()
	defer lobby.mu.Unlock()

	if lobby.IsClosed {
		return nil, nil, nil, ErrLobbyNotFound
	}

	ch := make(chan *remotegame.LobbyState, 32)
	watcherID := playerID + "_" + uuid.New().String()
	lobby.Watchers[watcherID] = ch

	unsubscribe := func() {
		lobby.mu.Lock()
		defer lobby.mu.Unlock()
		delete(lobby.Watchers, watcherID)
		close(ch)
	}

	initialState := lobby.ToProto()
	return ch, unsubscribe, initialState, nil
}

// StartLobbyMatch transitions the lobby to GameStarted = true. Only host can invoke.
func (m *LobbyManager) StartLobbyMatch(matchCode, callerPlayerID string) (*remotegame.LobbyState, string, error) {
	m.mu.RLock()
	lobby, exists := m.lobbiesByCode[matchCode]
	m.mu.RUnlock()

	if !exists {
		return nil, "", ErrLobbyNotFound
	}

	lobby.mu.Lock()
	defer lobby.mu.Unlock()

	if lobby.IsClosed {
		return nil, "", ErrLobbyNotFound
	}

	if len(lobby.Participants) < 2 {
		return nil, "", ErrNotEnoughPlayers
	}

	if lobby.Participants[0].PlayerId != callerPlayerID {
		return nil, "", ErrNotLobbyHost
	}

	lobby.GameStarted = true
	lobby.broadcastLocked()

	return lobby.ToProto(), lobby.MatchID, nil
}

// LeaveLobby handles a player departing the lobby.
func (m *LobbyManager) LeaveLobby(matchCode, playerID string) (*remotegame.LobbyState, error) {
	m.mu.Lock()
	lobby, exists := m.lobbiesByCode[matchCode]
	if !exists {
		m.mu.Unlock()
		return nil, ErrLobbyNotFound
	}

	lobby.mu.Lock()
	defer lobby.mu.Unlock()

	if lobby.Participants[0].PlayerId == playerID {
		// Host is leaving -> close lobby and remove from manager
		lobby.IsClosed = true
		delete(m.lobbiesByCode, matchCode)
		delete(m.lobbiesByID, lobby.MatchID)
		m.mu.Unlock()

		lobby.broadcastLocked()
		return lobby.ToProto(), nil
	}
	m.mu.Unlock()

	// Challenger is leaving
	updated := make([]*remotegame.LobbyParticipant, 0, len(lobby.Participants))
	for _, p := range lobby.Participants {
		if p.PlayerId != playerID {
			updated = append(updated, p)
		}
	}
	lobby.Participants = updated
	lobby.broadcastLocked()

	return lobby.ToProto(), nil
}

// RematchLobby resets the lobby for a rematch while retaining the same matchCode.
func (m *LobbyManager) RematchLobby(matchCode, callerPlayerID string) (*remotegame.LobbyState, string, error) {
	m.mu.Lock()
	lobby, exists := m.lobbiesByCode[matchCode]
	if !exists {
		m.mu.Unlock()
		return nil, "", ErrLobbyNotFound
	}

	lobby.mu.Lock()
	defer lobby.mu.Unlock()

	if lobby.Participants[0].PlayerId != callerPlayerID {
		m.mu.Unlock()
		return nil, "", ErrNotLobbyHost
	}

	oldMatchID := lobby.MatchID
	newMatchID := "match_" + uuid.New().String()
	lobby.MatchID = newMatchID
	lobby.GameStarted = false
	lobby.IsClosed = false

	delete(m.lobbiesByID, oldMatchID)
	m.lobbiesByID[newMatchID] = lobby
	m.mu.Unlock()

	lobby.broadcastLocked()
	return lobby.ToProto(), newMatchID, nil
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

// broadcastLocked sends current lobby state to all registered watchers.
func (l *Lobby) broadcastLocked() {
	proto := l.ToProto()
	for _, ch := range l.Watchers {
		select {
		case ch <- proto:
		default:
		}
	}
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
		MatchId:      l.MatchID,
		IsClosed:     l.IsClosed,
	}
}

// LobbyCount returns the number of active staging lobbies.
func (m *LobbyManager) LobbyCount() int {
	m.mu.RLock()
	defer m.mu.RUnlock()
	return len(m.lobbiesByID)
}
