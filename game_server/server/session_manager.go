package server

import (
	"sync"
	"time"

	"gorm.io/gorm"

	"treble-game-server/remotegame"
)

// SessionManager manages active live match sessions.
type SessionManager struct {
	mu            sync.RWMutex
	sessions      map[string]*MatchSession
	db            *gorm.DB
	graceDuration time.Duration
}

// NewSessionManager creates a SessionManager.
func NewSessionManager(db *gorm.DB, graceDuration time.Duration) *SessionManager {
	if graceDuration <= 0 {
		graceDuration = 60 * time.Second
	}
	return &SessionManager{
		sessions:      make(map[string]*MatchSession),
		db:            db,
		graceDuration: graceDuration,
	}
}

// GetOrCreateSession retrieves or starts a new active match session.
func (sm *SessionManager) GetOrCreateSession(
	matchID, matchCode string,
	config *remotegame.GameConfig,
	playerIDs []string,
) (*MatchSession, error) {
	sm.mu.Lock()
	defer sm.mu.Unlock()

	if sess, exists := sm.sessions[matchID]; exists {
		return sess, nil
	}

	sess, err := NewMatchSession(matchID, matchCode, config, playerIDs, sm.db, sm.graceDuration)
	if err != nil {
		return nil, err
	}

	sm.sessions[matchID] = sess
	return sess, nil
}

// GetSession retrieves an active session by match ID.
func (sm *SessionManager) GetSession(matchID string) (*MatchSession, error) {
	sm.mu.RLock()
	defer sm.mu.RUnlock()

	sess, exists := sm.sessions[matchID]
	if !exists {
		return nil, ErrSessionNotFound
	}
	return sess, nil
}

// SessionCount returns the number of active match sessions.
func (sm *SessionManager) SessionCount() int {
	sm.mu.RLock()
	defer sm.mu.RUnlock()
	return len(sm.sessions)
}
