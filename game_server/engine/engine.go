package engine

import (
	"errors"

	"treble-game-server/remotegame"
)

var (
	ErrNotPlayerTurn = errors.New("not active player's turn")
	ErrMatchFinished = errors.New("match already finished")
	ErrInvalidThrow  = errors.New("invalid dart throw")
)

// TurnResult summarizes the outcome of committing a turn.
type TurnResult struct {
	PlayerID      string
	TurnScore     int32
	Throws        []*remotegame.DartThrow
	IsBust        bool
	IsLegWon      bool
	IsMatchWon    bool
	WinnerID      string
	CurrentLeg    int32
	CurrentSet    int32
	Snapshot      *remotegame.MatchSnapshot
}

// GameEngine is the authoritative interface for dart game rules.
type GameEngine interface {
	GetGameType() remotegame.GameType
	GetActivePlayerID() string
	ProcessTurn(playerID string, throws []*remotegame.DartThrow) (*TurnResult, error)
	GetSnapshot() *remotegame.MatchSnapshot
	IsFinished() bool
	GetWinnerID() string
	Forfeit(forfeitingPlayerID string) (*TurnResult, error)
	SetPlayerDisplayName(playerID, displayName string)
}
