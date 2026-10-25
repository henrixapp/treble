package database

import (
	"testing"

	"treble-game-server/remotegame"
)

func TestUpdatePlayerStats(t *testing.T) {
	db, err := InitDB(":memory:")
	if err != nil {
		t.Fatalf("failed to init db: %v", err)
	}

	p1 := "user_1"
	p2 := "user_2"

	// Match 1: p1 wins, 501 points in 15 throws (avg 100.2), 50% checkout
	// p2 loses, 400 points in 15 throws (avg 80.0), 0% checkout
	stats1 := []*remotegame.PlayerMatchStats{
		{
			PlayerId:           p1,
			TotalPoints:        501,
			TotalThrows:        15,
			Average:            100.2,
			CheckoutPercentage: 50.0,
		},
		{
			PlayerId:           p2,
			TotalPoints:        400,
			TotalThrows:        15,
			Average:            80.0,
			CheckoutPercentage: 0.0,
		},
	}

	if err := UpdatePlayerStats(db, p1, stats1); err != nil {
		t.Fatalf("update player stats failed: %v", err)
	}

	var ps1 PlayerStats
	if err := db.Where("user_id = ?", p1).First(&ps1).Error; err != nil {
		t.Fatalf("failed to query player stats: %v", err)
	}
	if ps1.MatchesPlayed != 1 || ps1.MatchesWon != 1 {
		t.Errorf("expected 1 played, 1 won, got %d/%d", ps1.MatchesPlayed, ps1.MatchesWon)
	}
	if ps1.TotalPoints != 501 || ps1.TotalThrows != 15 {
		t.Errorf("expected 501 points, 15 throws, got %d/%d", ps1.TotalPoints, ps1.TotalThrows)
	}
	if ps1.Average < 100.1 || ps1.Average > 100.3 {
		t.Errorf("expected average around 100.2, got %f", ps1.Average)
	}
	if ps1.CheckoutPercentage != 50.0 {
		t.Errorf("expected checkout percentage 50.0, got %f", ps1.CheckoutPercentage)
	}

	var ps2 PlayerStats
	if err := db.Where("user_id = ?", p2).First(&ps2).Error; err != nil {
		t.Fatalf("failed to query player stats: %v", err)
	}
	if ps2.MatchesPlayed != 1 || ps2.MatchesWon != 0 {
		t.Errorf("expected 1 played, 0 won, got %d/%d", ps2.MatchesPlayed, ps2.MatchesWon)
	}

	// Match 2: p2 wins, 501 points in 15 throws, 100% checkout
	// p1 loses, 300 points in 15 throws
	stats2 := []*remotegame.PlayerMatchStats{
		{
			PlayerId:           p1,
			TotalPoints:        300,
			TotalThrows:        15,
			CheckoutPercentage: 0.0,
		},
		{
			PlayerId:           p2,
			TotalPoints:        501,
			TotalThrows:        15,
			CheckoutPercentage: 100.0,
		},
	}
	if err := UpdatePlayerStats(db, p2, stats2); err != nil {
		t.Fatalf("update player stats failed: %v", err)
	}

	db.Where("user_id = ?", p1).First(&ps1)
	if ps1.MatchesPlayed != 2 || ps1.MatchesWon != 1 {
		t.Errorf("expected 2 played, 1 won, got %d/%d", ps1.MatchesPlayed, ps1.MatchesWon)
	}
	// TotalPoints = 801, TotalThrows = 30 -> 3-dart avg = 801/30*3 = 80.1
	if ps1.Average < 80.0 || ps1.Average > 80.2 {
		t.Errorf("expected average around 80.1, got %f", ps1.Average)
	}
	// Checkout: (50 + 0)/2 = 25.0
	if ps1.CheckoutPercentage != 25.0 {
		t.Errorf("expected checkout percentage 25.0, got %f", ps1.CheckoutPercentage)
	}

	db.Where("user_id = ?", p2).First(&ps2)
	if ps2.MatchesPlayed != 2 || ps2.MatchesWon != 1 {
		t.Errorf("expected 2 played, 1 won, got %d/%d", ps2.MatchesPlayed, ps2.MatchesWon)
	}
	// Checkout: (0 + 100)/2 = 50.0
	if ps2.CheckoutPercentage != 50.0 {
		t.Errorf("expected checkout percentage 50.0, got %f", ps2.CheckoutPercentage)
	}
}
