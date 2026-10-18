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
	scores         map[string]int32
	legsWon        map[string]int32
	setsWon        map[string]int32
	isStarted      map[string]bool // in-rule satisfied for current leg
	lastTurnThrows map[string][]*remotegame.DartThrow
	legStarterIdx  int

	// Statistics
	displayNames   map[string]string
	totalPoints    map[string]int32
	totalDarts     map[string]int32
	firstNinePts   map[string]int32
	firstNineDarts map[string]int32
	legDartCount   map[string]int32
	checkoutAtts   map[string]int32
	plus60         map[string]int32
	plus80         map[string]int32
	plus100        map[string]int32
	plus140        map[string]int32
	plus180        map[string]int32
	allThrows      map[string][]*remotegame.DartThrow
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
		displayNames:   make(map[string]string),
		totalPoints:    make(map[string]int32),
		totalDarts:     make(map[string]int32),
		firstNinePts:   make(map[string]int32),
		firstNineDarts: make(map[string]int32),
		legDartCount:   make(map[string]int32),
		checkoutAtts:   make(map[string]int32),
		plus60:         make(map[string]int32),
		plus80:         make(map[string]int32),
		plus100:        make(map[string]int32),
		plus140:        make(map[string]int32),
		plus180:        make(map[string]int32),
		allThrows:      make(map[string][]*remotegame.DartThrow),
	}

	for _, pid := range playerIDs {
		e.scores[pid] = startingScore
		e.legsWon[pid] = 0
		e.setsWon[pid] = 0
		e.isStarted[pid] = (x01Cfg.InRule == remotegame.InOutRule_SINGLE)
		e.lastTurnThrows[pid] = []*remotegame.DartThrow{}
		e.allThrows[pid] = []*remotegame.DartThrow{}
	}

	return e, nil
}

func (e *X01Engine) SetPlayerDisplayName(playerID, displayName string) {
	e.mu.Lock()
	defer e.mu.Unlock()
	e.displayNames[playerID] = displayName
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

	// Track checkout territory attempt
	if currentRemaining <= 170 {
		e.checkoutAtts[playerID]++
	}

	for _, t := range throws {
		points := calculateThrowPoints(t)

		if !started {
			if e.x01Config.InRule == remotegame.InOutRule_DOUBLE && t.Multiplier == 2 {
				started = true
			} else if e.x01Config.InRule == remotegame.InOutRule_MASTER && (t.Multiplier == 2 || t.Multiplier == 3) {
				started = true
			} else {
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
	for _, t := range throws {
		e.allThrows[playerID] = append(e.allThrows[playerID], t)
	}

	numDarts := int32(len(throws))
	e.totalDarts[playerID] += numDarts

	if isBust {
		res.IsBust = true
		res.TurnScore = 0
		e.legDartCount[playerID] += numDarts
	} else if isCheckout {
		res.IsCheckoutValid(playerID)
		res.IsLegWon = true
		turnScore = currentRemaining
		res.TurnScore = turnScore
		e.scores[playerID] = 0
		e.legsWon[playerID]++
		e.totalPoints[playerID] += turnScore

		if e.legDartCount[playerID] < 9 {
			e.firstNinePts[playerID] += turnScore
			e.firstNineDarts[playerID] += numDarts
		}
		e.legDartCount[playerID] += numDarts

		e.recordTurnBucket(playerID, turnScore)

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
		e.totalPoints[playerID] += turnScore

		if e.legDartCount[playerID] < 9 {
			e.firstNinePts[playerID] += turnScore
			e.firstNineDarts[playerID] += numDarts
		}
		e.legDartCount[playerID] += numDarts
		e.recordTurnBucket(playerID, turnScore)
	}

	// Advance turn if game not finished and not won
	if !e.isFinished && !res.IsLegWon {
		e.activeIdx = (e.activeIdx + 1) % len(e.playerIDs)
	}

	res.Snapshot = e.buildSnapshotLocked()
	return res, nil
}

func (e *X01Engine) recordTurnBucket(playerID string, score int32) {
	if score >= 180 {
		e.plus180[playerID]++
	} else if score >= 140 {
		e.plus140[playerID]++
	} else if score >= 100 {
		e.plus100[playerID]++
	} else if score >= 80 {
		e.plus80[playerID]++
	} else if score >= 60 {
		e.plus60[playerID]++
	}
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
		e.legDartCount[pid] = 0
	}
}

func (e *X01Engine) advanceLegStarter() {
	e.legStarterIdx = (e.legStarterIdx + 1) % len(e.playerIDs)
	e.activeIdx = e.legStarterIdx
}

func (e *X01Engine) buildSnapshotLocked() *remotegame.MatchSnapshot {
	players := make([]*remotegame.PlayerScoreState, len(e.playerIDs))
	for i, pid := range e.playerIDs {
		avg := float32(0)
		if e.totalDarts[pid] > 0 {
			avg = (float32(e.totalPoints[pid]) / float32(e.totalDarts[pid])) * 3.0
		}

		f9Avg := float32(0)
		if e.firstNineDarts[pid] > 0 {
			f9Avg = (float32(e.firstNinePts[pid]) / float32(e.firstNineDarts[pid])) * 3.0
		}

		checkoutPct := float32(0)
		if e.checkoutAtts[pid] > 0 {
			checkoutPct = (float32(e.legsWon[pid]) / float32(e.checkoutAtts[pid])) * 100.0
		}

		throwsCopy := make([]*remotegame.DartThrow, len(e.allThrows[pid]))
		copy(throwsCopy, e.allThrows[pid])

		name := e.displayNames[pid]
		if name == "" {
			name = pid
		}

		players[i] = &remotegame.PlayerScoreState{
			PlayerId:           pid,
			DisplayName:        name,
			CurrentScore:       e.scores[pid],
			LegsWon:            e.legsWon[pid],
			SetsWon:            e.setsWon[pid],
			CurrentTurnThrows:  e.lastTurnThrows[pid],
			IsTurn:             (!e.isFinished && i == e.activeIdx),
			Average:            avg,
			FirstNineAverage:   f9Avg,
			CheckoutPercentage: checkoutPct,
			Plus_60:            e.plus60[pid],
			Plus_80:            e.plus80[pid],
			Plus_100:           e.plus100[pid],
			Plus_140:           e.plus140[pid],
			Plus_180:           e.plus180[pid],
			MatchThrows:        throwsCopy,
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
