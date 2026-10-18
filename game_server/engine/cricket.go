package engine

import (
	"fmt"
	"math/rand"
	"sync"

	"treble-game-server/remotegame"
)

// CricketEngine implements authoritative Dynamic Cricket rules with Flutter parity.
type CricketEngine struct {
	mu            sync.Mutex
	matchID       string
	matchCode     string
	config        *remotegame.GameConfig
	cricketConfig *remotegame.CricketConfig
	playerIDs     []string
	activeIdx     int
	currentLeg    int32
	isFinished    bool
	winnerID      string

	targets       []int32
	neededToOpen  int32
	legsToWin     int32

	// Per-player state
	scores         map[string]int32
	hits           map[string]map[int32]int32 // playerID -> sector -> hits
	legsWon        map[string]int32
	lastTurnThrows map[string][]*remotegame.DartThrow
	legStarterIdx  int

	// Statistics
	displayNames   map[string]string
	totalPoints    map[string]int32
	totalDarts     map[string]int32
	plus60         map[string]int32
	plus80         map[string]int32
	plus100        map[string]int32
	allThrows      map[string][]*remotegame.DartThrow
}

// NewCricketEngine initializes Cricket game engine.
func NewCricketEngine(matchID, matchCode string, config *remotegame.GameConfig, playerIDs []string) (*CricketEngine, error) {
	if len(playerIDs) == 0 {
		return nil, fmt.Errorf("at least one player required")
	}

	cricketCfg := config.GetCricket()
	if cricketCfg == nil {
		cricketCfg = &remotegame.CricketConfig{
			Targets:      []int32{15, 16, 17, 18, 19, 20, 25},
			NeededToOpen: 3,
			LegsToWin:    1,
			StartPlayer:  remotegame.StartPlayerRule_FIXED_ORDER,
		}
	}

	targets := cricketCfg.Targets
	if len(targets) == 0 {
		targets = []int32{15, 16, 17, 18, 19, 20, 25}
	}

	neededToOpen := cricketCfg.NeededToOpen
	if neededToOpen < 1 {
		neededToOpen = 3
	}

	legsToWin := cricketCfg.LegsToWin
	if legsToWin <= 0 {
		legsToWin = 1
	}

	e := &CricketEngine{
		matchID:        matchID,
		matchCode:      matchCode,
		config:         config,
		cricketConfig:  cricketCfg,
		playerIDs:      playerIDs,
		activeIdx:      0,
		currentLeg:     1,
		targets:        targets,
		neededToOpen:   neededToOpen,
		legsToWin:      legsToWin,
		legStarterIdx:  0,
		scores:         make(map[string]int32),
		hits:           make(map[string]map[int32]int32),
		legsWon:        make(map[string]int32),
		lastTurnThrows: make(map[string][]*remotegame.DartThrow),
		displayNames:   make(map[string]string),
		totalPoints:    make(map[string]int32),
		totalDarts:     make(map[string]int32),
		plus60:         make(map[string]int32),
		plus80:         make(map[string]int32),
		plus100:        make(map[string]int32),
		allThrows:      make(map[string][]*remotegame.DartThrow),
	}

	for _, pid := range playerIDs {
		e.scores[pid] = 0
		e.hits[pid] = make(map[int32]int32)
		e.legsWon[pid] = 0
		e.lastTurnThrows[pid] = []*remotegame.DartThrow{}
		e.allThrows[pid] = []*remotegame.DartThrow{}
	}

	return e, nil
}

func (e *CricketEngine) SetPlayerDisplayName(playerID, displayName string) {
	e.mu.Lock()
	defer e.mu.Unlock()
	e.displayNames[playerID] = displayName
}

func (e *CricketEngine) GetGameType() remotegame.GameType {
	return remotegame.GameType_GAME_TYPE_CRICKET
}

func (e *CricketEngine) GetActivePlayerID() string {
	e.mu.Lock()
	defer e.mu.Unlock()
	if e.isFinished || len(e.playerIDs) == 0 {
		return ""
	}
	return e.playerIDs[e.activeIdx]
}

func (e *CricketEngine) IsFinished() bool {
	e.mu.Lock()
	defer e.mu.Unlock()
	return e.isFinished
}

func (e *CricketEngine) GetWinnerID() string {
	e.mu.Lock()
	defer e.mu.Unlock()
	return e.winnerID
}

// ProcessTurn executes an active player's turn in Cricket.
func (e *CricketEngine) ProcessTurn(playerID string, throws []*remotegame.DartThrow) (*TurnResult, error) {
	e.mu.Lock()
	defer e.mu.Unlock()

	if e.isFinished {
		return nil, ErrMatchFinished
	}
	if e.playerIDs[e.activeIdx] != playerID {
		return nil, ErrNotPlayerTurn
	}

	openTargets := e.computeOpenTargets()
	totalPlayers := len(e.playerIDs)
	currentHits := e.hits[playerID]

	turnPoints := int32(0)
	for _, t := range throws {
		pts := e.applyThrow(t, currentHits, openTargets, totalPlayers)
		turnPoints += pts
		e.allThrows[playerID] = append(e.allThrows[playerID], t)
	}

	e.scores[playerID] += turnPoints
	e.totalPoints[playerID] += turnPoints
	e.totalDarts[playerID] += int32(len(throws))
	e.lastTurnThrows[playerID] = throws

	if turnPoints >= 100 {
		e.plus100[playerID]++
	} else if turnPoints >= 80 {
		e.plus80[playerID]++
	} else if turnPoints >= 60 {
		e.plus60[playerID]++
	}

	res := &TurnResult{
		PlayerID:   playerID,
		TurnScore:  turnPoints,
		Throws:     throws,
		CurrentLeg: e.currentLeg,
		CurrentSet: 1,
	}

	// Check Checkout / Leg win
	if e.isCheckout(playerID) {
		res.IsLegWon = true
		res.WinnerID = playerID
		e.legsWon[playerID]++

		if e.legsWon[playerID] >= e.legsToWin {
			e.isFinished = true
			e.winnerID = playerID
			res.IsMatchWon = true
		} else {
			e.currentLeg++
			e.resetLeg()
			e.advanceLegStarter(playerID)
		}
	} else {
		e.activeIdx = (e.activeIdx + 1) % len(e.playerIDs)
	}

	res.Snapshot = e.buildSnapshotLocked()
	return res, nil
}

// computeOpenTargets returns the number of players that have opened each target segment.
func (e *CricketEngine) computeOpenTargets() map[int32]int {
	open := make(map[int32]int)
	for _, pid := range e.playerIDs {
		playerHits := e.hits[pid]
		for _, target := range e.targets {
			if playerHits[target] >= e.neededToOpen {
				open[target]++
			}
		}
	}
	return open
}

// applyThrow processes a single dart throw, updating hits and returning scored points.
func (e *CricketEngine) applyThrow(
	t *remotegame.DartThrow,
	playerHits map[int32]int32,
	openTargets map[int32]int,
	totalPlayers int,
) int32 {
	if t == nil || t.Multiplier <= 0 {
		return 0
	}

	sector := t.Sector
	if !e.isTarget(sector) {
		return 0
	}

	mult := t.Multiplier
	if sector == 25 && mult > 2 {
		mult = 2
	}

	beforeHits := playerHits[sector]
	newHits := beforeHits + mult
	playerHits[sector] = newHits

	if newHits >= e.neededToOpen && beforeHits < e.neededToOpen {
		openTargets[sector]++
	}

	if newHits > e.neededToOpen {
		scoringMult := mult
		if beforeHits < e.neededToOpen {
			scoringMult = newHits - e.neededToOpen
		}

		if openTargets[sector] < totalPlayers {
			return sector * scoringMult
		} else {
			if beforeHits > e.neededToOpen {
				playerHits[sector] = beforeHits
			} else {
				playerHits[sector] = e.neededToOpen
			}
		}
	}

	return 0
}

func (e *CricketEngine) isTarget(sector int32) bool {
	for _, tgt := range e.targets {
		if tgt == sector {
			return true
		}
	}
	return false
}

// isCheckout checks if the player has closed all targets AND has score >= all opponents.
func (e *CricketEngine) isCheckout(playerID string) bool {
	playerHits := e.hits[playerID]
	for _, target := range e.targets {
		if playerHits[target] < e.neededToOpen {
			return false
		}
	}

	playerScore := e.scores[playerID]
	for pid, score := range e.scores {
		if pid != playerID && score > playerScore {
			return false
		}
	}

	return true
}

func (e *CricketEngine) resetLeg() {
	for _, pid := range e.playerIDs {
		e.scores[pid] = 0
		e.hits[pid] = make(map[int32]int32)
		e.lastTurnThrows[pid] = []*remotegame.DartThrow{}
	}
}

func (e *CricketEngine) advanceLegStarter(lastWinnerID string) {
	switch e.cricketConfig.StartPlayer {
	case remotegame.StartPlayerRule_RANDOM:
		e.activeIdx = rand.Intn(len(e.playerIDs))
	case remotegame.StartPlayerRule_LOSER_STARTS:
		for i, pid := range e.playerIDs {
			if pid != lastWinnerID {
				e.activeIdx = i
				return
			}
		}
		e.activeIdx = 0
	case remotegame.StartPlayerRule_FIXED_ORDER:
		fallthrough
	default:
		e.legStarterIdx = (e.legStarterIdx + 1) % len(e.playerIDs)
		e.activeIdx = e.legStarterIdx
	}
}

// Forfeit forfeits match for the specified player.
func (e *CricketEngine) Forfeit(forfeitingPlayerID string) (*TurnResult, error) {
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
		CurrentSet: 1,
		Snapshot:   e.buildSnapshotLocked(),
	}
	return res, nil
}

func (e *CricketEngine) GetSnapshot() *remotegame.MatchSnapshot {
	e.mu.Lock()
	defer e.mu.Unlock()
	return e.buildSnapshotLocked()
}

func (e *CricketEngine) buildSnapshotLocked() *remotegame.MatchSnapshot {
	players := make([]*remotegame.PlayerScoreState, len(e.playerIDs))
	for i, pid := range e.playerIDs {
		hitsCopy := make(map[int32]int32)
		for k, v := range e.hits[pid] {
			hitsCopy[k] = v
		}

		avg := float32(0)
		if e.totalDarts[pid] > 0 {
			avg = (float32(e.totalPoints[pid]) / float32(e.totalDarts[pid])) * 3.0
		}

		throwsCopy := make([]*remotegame.DartThrow, len(e.allThrows[pid]))
		copy(throwsCopy, e.allThrows[pid])

		name := e.displayNames[pid]
		if name == "" {
			name = pid
		}

		players[i] = &remotegame.PlayerScoreState{
			PlayerId:          pid,
			DisplayName:       name,
			CurrentScore:      e.scores[pid],
			LegsWon:           e.legsWon[pid],
			SetsWon:           0,
			CricketHits:       hitsCopy,
			CurrentTurnThrows: e.lastTurnThrows[pid],
			IsTurn:            (!e.isFinished && i == e.activeIdx),
			Average:           avg,
			Plus_60:           e.plus60[pid],
			Plus_80:           e.plus80[pid],
			Plus_100:          e.plus100[pid],
			MatchThrows:       throwsCopy,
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
		CurrentSet:     1,
		IsFinished:     e.isFinished,
		WinnerPlayerId: e.winnerID,
	}
}
