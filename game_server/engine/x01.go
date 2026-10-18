package engine

import (
	"fmt"
	"sync"

	"treble-game-server/remotegame"
)

// X01Engine implements authoritative rules for X01 games (301, 501, 701).
type X01Engine struct {
	mu            sync.Mutex
	matchID       string
	matchCode     string
	config        *remotegame.GameConfig
	x01Config     *remotegame.X01Config
	playerIDs     []string
	activeIdx     int
	currentLeg    int32
	currentSet    int32
	isFinished    bool
	winnerID      string

	// Per-player state
	scores        map[string]int32
	legsWon       map[string]int32
	setsWon       map[string]int32
	isStarted     map[string]bool // in-rule satisfied for current leg
	lastTurnThrows map[string][]*remotegame.DartThrow
	legStarterIdx int
}

// NewX01Engine creates a new X01 game engine instance.
func NewX01Engine(matchID, matchCode string, config *remotegame.GameConfig, playerIDs []string) (*X01Engine, error) {
	if len(playerIDs) == 0 {
		return nil, fmt.Errorf("at least one player required")
	}

	x01Cfg := config.GetX01()
	if x01Cfg == nil {
		x01Cfg = &remotegame.X01Config{
			StartingScore: 501,
			InRule:        remotegame.InOutRule_SINGLE,
			OutRule:       remotegame.InOutRule_DOUBLE,
			LegsToWin:     1,
		}
	}

	startingScore := x01Cfg.StartingScore
	if startingScore <= 0 {
		startingScore = 501
	}
	legsToWin := x01Cfg.LegsToWin
	if legsToWin <= 0 {
		legsToWin = 1
	}

	e := &X01Engine{
		matchID:        matchID,
		matchCode:      matchCode,
		config:         config,
		x01Config:      x01Cfg,
		playerIDs:      playerIDs,
		activeIdx:      0,
		currentLeg:     1,
		currentSet:     1,
		legStarterIdx:  0,
		scores:         make(map[string]int32),
		legsWon:        make(map[string]int32),
		setsWon:        make(map[string]int32),
		isStarted:      make(map[string]bool),
		lastTurnThrows: make(map[string][]*remotegame.DartThrow),
	}

	for _, pid := range playerIDs {
		e.scores[pid] = startingScore
		e.legsWon[pid] = 0
		e.setsWon[pid] = 0
		e.isStarted[pid] = (x01Cfg.InRule == remotegame.InOutRule_SINGLE)
		e.lastTurnThrows[pid] = []*remotegame.DartThrow{}
	}

	return e, nil
}

func (e *X01Engine) GetGameType() remotegame.GameType {
	return remotegame.GameType_GAME_TYPE_X01
}

func (e *X01Engine) GetActivePlayerID() string {
	e.mu.Lock()
	defer e.mu.Unlock()
	if e.isFinished || len(e.playerIDs) == 0 {
		return ""
	}
	return e.playerIDs[e.activeIdx]
}

func (e *X01Engine) IsFinished() bool {
	e.mu.Lock()
	defer e.mu.Unlock()
	return e.isFinished
}

func (e *X01Engine) GetWinnerID() string {
	e.mu.Lock()
	defer e.mu.Unlock()
	return e.winnerID
}

// ProcessTurn executes an active player's turn with up to 3 throws.
func (e *X01Engine) ProcessTurn(playerID string, throws []*remotegame.DartThrow) (*TurnResult, error) {
	e.mu.Lock()
	defer e.mu.Unlock()

	if e.isFinished {
		return nil, ErrMatchFinished
	}
	if e.playerIDs[e.activeIdx] != playerID {
		return nil, ErrNotPlayerTurn
	}

	currentRemaining := e.scores[playerID]
	started := e.isStarted[playerID]
	turnScore := int32(0)
	isBust := false
	isCheckout := false
	tempRemaining := currentRemaining

	for _, t := range throws {
		points := calculateThrowPoints(t)

		if !started {
			if e.x01Config.InRule == remotegame.InOutRule_DOUBLE && t.Multiplier == 2 {
				started = true
			} else if e.x01Config.InRule == remotegame.InOutRule_MASTER && (t.Multiplier == 2 || t.Multiplier == 3) {
				started = true
			} else {
				// Has not satisfied in-rule yet; throw points don't deduct
				continue
			}
		}

		tempRemaining -= points

		if tempRemaining < 0 {
			isBust = true
			break
		} else if tempRemaining == 1 && e.x01Config.OutRule != remotegame.InOutRule_SINGLE {
			isBust = true
			break
		} else if tempRemaining == 0 {
			if e.x01Config.OutRule == remotegame.InOutRule_DOUBLE && t.Multiplier != 2 {
				isBust = true
				break
			}
			if e.x01Config.OutRule == remotegame.InOutRule_MASTER && (t.Multiplier != 2 && t.Multiplier != 3) {
				isBust = true
				break
			}
			isCheckout = true
			break
		}
	}

	res := &TurnResult{
		PlayerID:   playerID,
		Throws:     throws,
		CurrentLeg: e.currentLeg,
		CurrentSet: e.currentSet,
	}

	e.lastTurnThrows[playerID] = throws

	if isBust {
		res.IsBust = true
		res.TurnScore = 0
		// Score remains unchanged; started state preserved
	} else if isCheckout {
		res.IsCheckoutValid(playerID)
		res.IsLegWon = true
		res.TurnScore = currentRemaining // all remaining points scored
		e.scores[playerID] = 0
		e.legsWon[playerID]++

		// Check if match won
		legsToWin := e.x01Config.LegsToWin
		if legsToWin <= 0 {
			legsToWin = 1
		}
		setsToWin := e.x01Config.SetsToWin

		if setsToWin > 0 {
			if e.legsWon[playerID] >= legsToWin {
				e.setsWon[playerID]++
				if e.setsWon[playerID] >= setsToWin {
					e.isFinished = true
					e.winnerID = playerID
					res.IsMatchWon = true
					res.WinnerID = playerID
				} else {
					e.currentSet++
					e.currentLeg = 1
					e.resetLegScores()
					e.advanceLegStarter()
				}
			} else {
				e.currentLeg++
				e.resetLegScores()
				e.advanceLegStarter()
			}
		} else {
			if e.legsWon[playerID] >= legsToWin {
				e.isFinished = true
				e.winnerID = playerID
				res.IsMatchWon = true
				res.WinnerID = playerID
			} else {
				e.currentLeg++
				e.resetLegScores()
				e.advanceLegStarter()
			}
		}
	} else {
		// Normal turn
		turnScore = currentRemaining - tempRemaining
		e.scores[playerID] = tempRemaining
		e.isStarted[playerID] = started
		res.TurnScore = turnScore
	}

	// Advance turn if game not finished and not won
	if !e.isFinished && !res.IsLegWon {
		e.activeIdx = (e.activeIdx + 1) % len(e.playerIDs)
	}

	res.Snapshot = e.buildSnapshotLocked()
	return res, nil
}

// Forfeit forfeits the match for the specified player, awarding win to opponent.
func (e *X01Engine) Forfeit(forfeitingPlayerID string) (*TurnResult, error) {
	e.mu.Lock()
	defer e.mu.Unlock()

	if e.isFinished {
		return nil, ErrMatchFinished
	}

	e.isFinished = true
	var winnerID string
	for _, pid := range e.playerIDs {
		if pid != forfeitingPlayerID {
			winnerID = pid
			break
		}
	}
	if winnerID == "" && len(e.playerIDs) > 0 {
		winnerID = e.playerIDs[0]
	}
	e.winnerID = winnerID

	res := &TurnResult{
		PlayerID:   forfeitingPlayerID,
		IsMatchWon: true,
		WinnerID:   winnerID,
		CurrentLeg: e.currentLeg,
		CurrentSet: e.currentSet,
		Snapshot:   e.buildSnapshotLocked(),
	}
	return res, nil
}

func (e *X01Engine) GetSnapshot() *remotegame.MatchSnapshot {
	e.mu.Lock()
	defer e.mu.Unlock()
	return e.buildSnapshotLocked()
}

func (e *X01Engine) resetLegScores() {
	startingScore := e.x01Config.StartingScore
	if startingScore <= 0 {
		startingScore = 501
	}
	for _, pid := range e.playerIDs {
		e.scores[pid] = startingScore
		e.isStarted[pid] = (e.x01Config.InRule == remotegame.InOutRule_SINGLE)
		e.lastTurnThrows[pid] = []*remotegame.DartThrow{}
	}
}

func (e *X01Engine) advanceLegStarter() {
	e.legStarterIdx = (e.legStarterIdx + 1) % len(e.playerIDs)
	e.activeIdx = e.legStarterIdx
}

func (e *X01Engine) buildSnapshotLocked() *remotegame.MatchSnapshot {
	players := make([]*remotegame.PlayerScoreState, len(e.playerIDs))
	for i, pid := range e.playerIDs {
		players[i] = &remotegame.PlayerScoreState{
			PlayerId:          pid,
			CurrentScore:      e.scores[pid],
			LegsWon:           e.legsWon[pid],
			SetsWon:           e.setsWon[pid],
			CurrentTurnThrows: e.lastTurnThrows[pid],
			IsTurn:            (!e.isFinished && i == e.activeIdx),
		}
	}

	activePlayerID := ""
	if !e.isFinished && len(e.playerIDs) > 0 {
		activePlayerID = e.playerIDs[e.activeIdx]
	}

	return &remotegame.MatchSnapshot{
		MatchId:        e.matchID,
		MatchCode:      e.matchCode,
		Config:         e.config,
		ActivePlayerId: activePlayerID,
		Players:        players,
		CurrentLeg:     e.currentLeg,
		CurrentSet:     e.currentSet,
		IsFinished:     e.isFinished,
		WinnerPlayerId: e.winnerID,
	}
}

func calculateThrowPoints(t *remotegame.DartThrow) int32 {
	if t == nil || t.Sector <= 0 || t.Multiplier <= 0 {
		return 0
	}
	if t.Sector == 25 {
		if t.Multiplier == 1 {
			return 25 // Single Bull
		}
		return 50 // Double Bull
	}
	return t.Sector * t.Multiplier
}

// IsCheckoutValid marks turn result as checkout.
func (r *TurnResult) IsCheckoutValid(playerID string) {
	r.WinnerID = playerID
}
