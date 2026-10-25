package database

import (
	"gorm.io/gorm"

	"treble-game-server/remotegame"
)

// UpdatePlayerStats updates aggregate player metrics when a match finishes.
func UpdatePlayerStats(db *gorm.DB, winnerID string, playerStats []*remotegame.PlayerMatchStats) error {
	if db == nil {
		return nil
	}

	for _, ps := range playerStats {
		if ps == nil || ps.PlayerId == "" {
			continue
		}

		var stats PlayerStats
		if err := db.Where("user_id = ?", ps.PlayerId).First(&stats).Error; err != nil {
			stats = PlayerStats{UserID: ps.PlayerId}
		}

		prevPlayed := stats.MatchesPlayed
		stats.MatchesPlayed++
		if ps.PlayerId == winnerID {
			stats.MatchesWon++
		}
		stats.TotalPoints += ps.TotalPoints
		stats.TotalThrows += int64(ps.TotalThrows)

		// 3-dart average update
		if stats.TotalThrows > 0 && stats.TotalPoints > 0 {
			stats.Average = float32(float64(stats.TotalPoints) / float64(stats.TotalThrows) * 3.0)
		} else if ps.Average > 0 {
			stats.Average = (stats.Average*float32(prevPlayed) + ps.Average) / float32(stats.MatchesPlayed)
		}

		// Checkout percentage update
		if ps.CheckoutPercentage > 0 || prevPlayed > 0 {
			stats.CheckoutPercentage = (stats.CheckoutPercentage*float32(prevPlayed) + ps.CheckoutPercentage) / float32(stats.MatchesPlayed)
		}

		if err := db.Save(&stats).Error; err != nil {
			return err
		}
	}

	return nil
}
