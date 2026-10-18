package engine

import (
	"testing"

	"treble-game-server/remotegame"
)

func TestCricketEngine_OpenAndScoring(t *testing.T) {
	cfg := &remotegame.GameConfig{
		GameType: remotegame.GameType_GAME_TYPE_CRICKET,
		Config: &remotegame.GameConfig_Cricket{
			Cricket: &remotegame.CricketConfig{
				Targets:      []int32{20, 19},
				NeededToOpen: 3,
				LegsToWin:    1,
				StartPlayer:  remotegame.StartPlayerRule_FIXED_ORDER,
			},
		},
	}

	players := []string{"p1", "p2"}
	eng, err := NewCricketEngine("crick1", "DRT-200", cfg, players)
	if err != nil {
		t.Fatalf("failed to create cricket engine: %v", err)
	}

	// Turn 1: P1 hits T20 (3 hits on 20).
	// Exactly opens 20, scores 0 points.
	res1, err := eng.ProcessTurn("p1", []*remotegame.DartThrow{
		{Sector: 20, Multiplier: 3},
	})
	if err != nil {
		t.Fatalf("turn 1 error: %v", err)
	}
	if res1.TurnScore != 0 {
		t.Errorf("expected 0 points on opening, got %d", res1.TurnScore)
	}
	if res1.Snapshot.Players[0].CricketHits[20] != 3 {
		t.Errorf("expected 3 hits on 20, got %d", res1.Snapshot.Players[0].CricketHits[20])
	}

	// Turn 2: P2 throws miss
	eng.ProcessTurn("p2", []*remotegame.DartThrow{
		{Sector: 0, Multiplier: 0},
	})

	// Turn 3: P1 hits S20 and D20 (3 more hits on open 20).
	// P2 has NOT opened 20, so P1 scores 20 * 1 + 20 * 2 = 60 points!
	res3, err := eng.ProcessTurn("p1", []*remotegame.DartThrow{
		{Sector: 20, Multiplier: 1},
		{Sector: 20, Multiplier: 2},
	})
	if err != nil {
		t.Fatalf("turn 3 error: %v", err)
	}
	if res3.TurnScore != 60 {
		t.Errorf("expected 60 points, got %d", res3.TurnScore)
	}
	if res3.Snapshot.Players[0].CurrentScore != 60 {
		t.Errorf("expected score 60, got %d", res3.Snapshot.Players[0].CurrentScore)
	}

	// Turn 4: P2 hits T20 (3 hits on 20).
	// P2 now opens 20. Both players have opened 20 -> 20 is closed!
	res4, _ := eng.ProcessTurn("p2", []*remotegame.DartThrow{
		{Sector: 20, Multiplier: 3},
	})
	if res4.TurnScore != 0 {
		t.Errorf("expected 0 points for P2 opening, got %d", res4.TurnScore)
	}

	// Turn 5: P1 hits T20 again.
	// Since 20 is now closed by all players, P1 should score 0 points!
	res5, _ := eng.ProcessTurn("p1", []*remotegame.DartThrow{
		{Sector: 20, Multiplier: 3},
	})
	if res5.TurnScore != 0 {
		t.Errorf("expected 0 points when hitting closed segment, got %d", res5.TurnScore)
	}
	if res5.Snapshot.Players[0].CurrentScore != 60 {
		t.Errorf("expected score to remain 60, got %d", res5.Snapshot.Players[0].CurrentScore)
	}
}

func TestCricketEngine_WinningConditionRequiresHigherOrEqualScore(t *testing.T) {
	// Targets: only 19 and 20, needed 2 hits
	cfg := &remotegame.GameConfig{
		GameType: remotegame.GameType_GAME_TYPE_CRICKET,
		Config: &remotegame.GameConfig_Cricket{
			Cricket: &remotegame.CricketConfig{
				Targets:      []int32{20, 19},
				NeededToOpen: 2,
				LegsToWin:    1,
			},
		},
	}

	eng, _ := NewCricketEngine("crick2", "DRT-201", cfg, []string{"p1", "p2"})

	// P1: opens 20 (D20) and scores 20 (S20). Total score = 20.
	eng.ProcessTurn("p1", []*remotegame.DartThrow{
		{Sector: 20, Multiplier: 2}, // opens 20
		{Sector: 20, Multiplier: 1}, // scores 20
	})

	// P2: opens 19 (D19) and scores 57 (3 x S19 = 57). Total score = 57.
	eng.ProcessTurn("p2", []*remotegame.DartThrow{
		{Sector: 19, Multiplier: 2}, // opens 19
		{Sector: 19, Multiplier: 3}, // scores 57
	})

	// P1 closes 19 (D19).
	// Now P1 has closed BOTH 20 and 19!
	// But P1 score is 20, while P2 score is 57.
	// Therefore P1 has NOT checked out yet because score is lower!
	resP1, err := eng.ProcessTurn("p1", []*remotegame.DartThrow{
		{Sector: 19, Multiplier: 2},
	})
	if err != nil {
		t.Fatalf("turn error: %v", err)
	}
	if resP1.IsLegWon || resP1.IsMatchWon {
		t.Errorf("P1 should NOT win leg while having lower score than P2")
	}

	// P2 misses
	eng.ProcessTurn("p2", []*remotegame.DartThrow{})

	// P1 catches up on 20 (since P2 hasn't opened 20):
	// P1 hits D20 (40) -> score becomes 20 + 40 = 60.
	// Now P1 score (60) > P2 score (57), AND all targets are closed!
	resWin, _ := eng.ProcessTurn("p1", []*remotegame.DartThrow{
		{Sector: 20, Multiplier: 2},
	})
	if !resWin.IsLegWon || !resWin.IsMatchWon {
		t.Errorf("P1 should win now that score is higher and all targets closed")
	}
	if eng.GetWinnerID() != "p1" {
		t.Errorf("expected winner p1, got %s", eng.GetWinnerID())
	}
}

func TestCricketEngine_Forfeit(t *testing.T) {
	cfg := &remotegame.GameConfig{
		GameType: remotegame.GameType_GAME_TYPE_CRICKET,
		Config: &remotegame.GameConfig_Cricket{
			Cricket: &remotegame.CricketConfig{
				Targets:      []int32{20},
				NeededToOpen: 3,
			},
		},
	}
	eng, _ := NewCricketEngine("crick3", "DRT-202", cfg, []string{"p1", "p2"})
	res, err := eng.Forfeit("p2")
	if err != nil {
		t.Fatalf("forfeit error: %v", err)
	}
	if !res.IsMatchWon || res.WinnerID != "p1" {
		t.Errorf("expected p1 to win on p2 forfeit")
	}
}
