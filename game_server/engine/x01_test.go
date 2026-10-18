package engine

import (
	"testing"

	"treble-game-server/remotegame"
)

func TestX01Engine_SingleInDoubleOut(t *testing.T) {
	cfg := &remotegame.GameConfig{
		GameType: remotegame.GameType_GAME_TYPE_X01,
		Config: &remotegame.GameConfig_X01{
			X01: &remotegame.X01Config{
				StartingScore: 501,
				InRule:        remotegame.InOutRule_SINGLE,
				OutRule:       remotegame.InOutRule_DOUBLE,
				LegsToWin:     1,
			},
		},
	}

	players := []string{"player1", "player2"}
	eng, err := NewX01Engine("m1", "DRT-100", cfg, players)
	if err != nil {
		t.Fatalf("failed to create x01 engine: %v", err)
	}

	if eng.GetActivePlayerID() != "player1" {
		t.Fatalf("expected player1 active, got %s", eng.GetActivePlayerID())
	}

	// Turn 1: Player 1 scores 180 (3 x T20)
	t1 := []*remotegame.DartThrow{
		{Sector: 20, Multiplier: 3},
		{Sector: 20, Multiplier: 3},
		{Sector: 20, Multiplier: 3},
	}
	res1, err := eng.ProcessTurn("player1", t1)
	if err != nil {
		t.Fatalf("turn 1 error: %v", err)
	}
	if res1.TurnScore != 180 {
		t.Errorf("expected turn score 180, got %d", res1.TurnScore)
	}
	if res1.Snapshot.Players[0].CurrentScore != 321 {
		t.Errorf("expected remaining score 321, got %d", res1.Snapshot.Players[0].CurrentScore)
	}

	// Now active player should be player 2
	if eng.GetActivePlayerID() != "player2" {
		t.Fatalf("expected player2 active, got %s", eng.GetActivePlayerID())
	}

	// Turn 2: Player 2 throws 3 x S20 (60)
	t2 := []*remotegame.DartThrow{
		{Sector: 20, Multiplier: 1},
		{Sector: 20, Multiplier: 1},
		{Sector: 20, Multiplier: 1},
	}
	res2, err := eng.ProcessTurn("player2", t2)
	if err != nil {
		t.Fatalf("turn 2 error: %v", err)
	}
	if res2.Snapshot.Players[1].CurrentScore != 441 {
		t.Errorf("expected player 2 remaining 441, got %d", res2.Snapshot.Players[1].CurrentScore)
	}

	// Player 1 throws another 180: remaining 141
	res3, _ := eng.ProcessTurn("player1", t1)
	if res3.Snapshot.Players[0].CurrentScore != 141 {
		t.Errorf("expected player 1 remaining 141, got %d", res3.Snapshot.Players[0].CurrentScore)
	}

	// Player 2 misses
	eng.ProcessTurn("player2", []*remotegame.DartThrow{{Sector: 0, Multiplier: 0}})

	// Player 1 checkout on 141: T20 (60), T19 (57), D12 (24) -> 141!
	checkoutThrows := []*remotegame.DartThrow{
		{Sector: 20, Multiplier: 3},
		{Sector: 19, Multiplier: 3},
		{Sector: 12, Multiplier: 2},
	}
	resCheckout, err := eng.ProcessTurn("player1", checkoutThrows)
	if err != nil {
		t.Fatalf("checkout turn error: %v", err)
	}
	if !resCheckout.IsLegWon {
		t.Errorf("expected leg won on valid checkout")
	}
	if !resCheckout.IsMatchWon {
		t.Errorf("expected match won")
	}
	if eng.GetWinnerID() != "player1" {
		t.Errorf("expected winner player1, got %s", eng.GetWinnerID())
	}
}

func TestX01Engine_BustScenarios(t *testing.T) {
	cfg := &remotegame.GameConfig{
		GameType: remotegame.GameType_GAME_TYPE_X01,
		Config: &remotegame.GameConfig_X01{
			X01: &remotegame.X01Config{
				StartingScore: 301,
				InRule:        remotegame.InOutRule_SINGLE,
				OutRule:       remotegame.InOutRule_DOUBLE,
				LegsToWin:     1,
			},
		},
	}

	eng, _ := NewX01Engine("m2", "DRT-101", cfg, []string{"p1", "p2"})

	// Reduce p1 score: 301 - 280 = 21 left
	// Throw T20 (60), T20 (60), T20 (60) = 180, left 121
	eng.ProcessTurn("p1", []*remotegame.DartThrow{
		{Sector: 20, Multiplier: 3},
		{Sector: 20, Multiplier: 3},
		{Sector: 20, Multiplier: 3},
	})
	eng.ProcessTurn("p2", []*remotegame.DartThrow{}) // pass
	// Throw T20 (60), D20 (40) = 100, left 21
	eng.ProcessTurn("p1", []*remotegame.DartThrow{
		{Sector: 20, Multiplier: 3},
		{Sector: 20, Multiplier: 2},
	})
	eng.ProcessTurn("p2", []*remotegame.DartThrow{}) // pass

	// P1 has 21 left.
	// Scenario A: P1 throws 20 (single) -> remaining is 1. In Double Out, 1 is a BUST!
	resBust1, err := eng.ProcessTurn("p1", []*remotegame.DartThrow{
		{Sector: 20, Multiplier: 1},
	})
	if err != nil {
		t.Fatalf("turn error: %v", err)
	}
	if !resBust1.IsBust {
		t.Errorf("expected bust when leaving 1 on double out")
	}
	if resBust1.Snapshot.Players[0].CurrentScore != 21 {
		t.Errorf("expected score to revert to 21 on bust, got %d", resBust1.Snapshot.Players[0].CurrentScore)
	}

	eng.ProcessTurn("p2", []*remotegame.DartThrow{}) // pass

	// Scenario B: P1 throws S1 (leaving 20), then throws S20 (reaching 0, but NOT a double) -> BUST!
	resBust2, _ := eng.ProcessTurn("p1", []*remotegame.DartThrow{
		{Sector: 1, Multiplier: 1},
		{Sector: 20, Multiplier: 1},
	})
	if !resBust2.IsBust {
		t.Errorf("expected bust when reaching 0 with single throw on double out")
	}
	if resBust2.Snapshot.Players[0].CurrentScore != 21 {
		t.Errorf("expected score to revert to 21, got %d", resBust2.Snapshot.Players[0].CurrentScore)
	}

	eng.ProcessTurn("p2", []*remotegame.DartThrow{}) // pass

	// Scenario C: P1 throws S1 (leaving 20), then D10 (20 with double) -> CHECKOUT!
	resValid, _ := eng.ProcessTurn("p1", []*remotegame.DartThrow{
		{Sector: 1, Multiplier: 1},
		{Sector: 10, Multiplier: 2},
	})
	if resValid.IsBust || !resValid.IsLegWon {
		t.Errorf("expected valid checkout with D10")
	}
}

func TestX01Engine_DoubleIn(t *testing.T) {
	cfg := &remotegame.GameConfig{
		GameType: remotegame.GameType_GAME_TYPE_X01,
		Config: &remotegame.GameConfig_X01{
			X01: &remotegame.X01Config{
				StartingScore: 301,
				InRule:        remotegame.InOutRule_DOUBLE,
				OutRule:       remotegame.InOutRule_DOUBLE,
				LegsToWin:     1,
			},
		},
	}

	eng, _ := NewX01Engine("m3", "DRT-102", cfg, []string{"p1", "p2"})

	// Dart 1: S20 (no double -> does not count)
	// Dart 2: D20 (double -> starts! scores 40)
	// Dart 3: T20 (started -> scores 60)
	// Total turn score: 100. Remaining: 301 - 100 = 201.
	res, err := eng.ProcessTurn("p1", []*remotegame.DartThrow{
		{Sector: 20, Multiplier: 1},
		{Sector: 20, Multiplier: 2},
		{Sector: 20, Multiplier: 3},
	})
	if err != nil {
		t.Fatalf("turn error: %v", err)
	}
	if res.TurnScore != 100 {
		t.Errorf("expected turn score 100, got %d", res.TurnScore)
	}
	if res.Snapshot.Players[0].CurrentScore != 201 {
		t.Errorf("expected remaining score 201, got %d", res.Snapshot.Players[0].CurrentScore)
	}
}

func TestX01Engine_Forfeit(t *testing.T) {
	cfg := &remotegame.GameConfig{
		GameType: remotegame.GameType_GAME_TYPE_X01,
		Config: &remotegame.GameConfig_X01{
			X01: &remotegame.X01Config{
				StartingScore: 501,
				LegsToWin:     2,
			},
		},
	}

	eng, _ := NewX01Engine("m4", "DRT-103", cfg, []string{"p1", "p2"})
	res, err := eng.Forfeit("p1")
	if err != nil {
		t.Fatalf("forfeit error: %v", err)
	}
	if !res.IsMatchWon || res.WinnerID != "p2" {
		t.Errorf("expected p2 to win on p1 forfeit")
	}
	if !eng.IsFinished() {
		t.Errorf("expected match to be finished")
	}
}
