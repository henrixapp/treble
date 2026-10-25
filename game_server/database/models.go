package database

import (
	"time"

	"gorm.io/gorm"
)

// User represents a player account in the system.
type User struct {
	ID          string           `gorm:"primaryKey" json:"id"`
	Username    string           `gorm:"uniqueIndex;not null" json:"username"`
	Email       *string          `gorm:"uniqueIndex" json:"email"`
	DisplayName string           `gorm:"not null" json:"display_name"`
	CreatedAt   time.Time        `json:"created_at"`
	UpdatedAt   time.Time        `json:"updated_at"`
	DeletedAt   gorm.DeletedAt   `gorm:"index" json:"-"`
	Identities  []PlayerIdentity `gorm:"foreignKey:UserID" json:"identities,omitempty"`
	Stats       PlayerStats      `gorm:"foreignKey:UserID" json:"stats,omitempty"`
}

// PlayerIdentity supports local credentials (password hash) or federated identity (Google, Apple, Custom).
type PlayerIdentity struct {
	ID             uint           `gorm:"primaryKey;autoIncrement" json:"id"`
	UserID         string         `gorm:"index;not null" json:"user_id"`
	Provider       string         `gorm:"not null" json:"provider"` // "local", "google", "apple", "custom"
	ProviderUserID string         `gorm:"index" json:"provider_user_id"`
	PasswordHash   string         `json:"-"`
	CreatedAt      time.Time      `json:"created_at"`
	UpdatedAt      time.Time      `json:"updated_at"`
	DeletedAt      gorm.DeletedAt `gorm:"index" json:"-"`
}

// PlayerStats stores historical and aggregated performance metrics.
type PlayerStats struct {
	UserID                string         `gorm:"primaryKey" json:"user_id"`
	Average               float32        `gorm:"default:0" json:"average"`
	CheckoutPercentage    float32        `gorm:"default:0" json:"checkout_percentage"`
	MatchesPlayed         int32          `gorm:"default:0" json:"matches_played"`
	MatchesWon            int32          `gorm:"default:0" json:"matches_won"`
	TotalThrows           int64          `gorm:"default:0" json:"total_throws"`
	TotalPoints           int64          `gorm:"default:0" json:"total_points"`
	TotalCheckoutAttempts int64          `gorm:"default:0" json:"total_checkout_attempts"`
	TotalCheckouts        int64          `gorm:"default:0" json:"total_checkouts"`
	CreatedAt             time.Time      `json:"created_at"`
	UpdatedAt             time.Time      `json:"updated_at"`
	DeletedAt             gorm.DeletedAt `gorm:"index" json:"-"`
}

// MatchRecord represents a persisted remote match record.
type MatchRecord struct {
	ID               string         `gorm:"primaryKey" json:"id"`
	MatchCode        string         `gorm:"index;not null" json:"match_code"`
	GameMode         string         `json:"game_mode"`
	RulesetVersion   string         `json:"ruleset_version"`
	ConfigJSON       string         `json:"config_json"`
	WinnerID         string         `json:"winner_id"`
	IsFinished       bool           `gorm:"default:false" json:"is_finished"`
	StatsSummaryJSON string         `json:"stats_summary_json"`
	CreatedAt        time.Time      `json:"created_at"`
	UpdatedAt        time.Time      `json:"updated_at"`
	DeletedAt        gorm.DeletedAt `gorm:"index" json:"-"`
	Turns            []TurnRecord   `gorm:"foreignKey:MatchID" json:"turns,omitempty"`
}

// TurnRecord stores individual committed turns with raw throw data and state hashes.
type TurnRecord struct {
	ID          uint      `gorm:"primaryKey;autoIncrement" json:"id"`
	MatchID     string    `gorm:"index;not null" json:"match_id"`
	PlayerID    string    `gorm:"index;not null" json:"player_id"`
	TurnIndex   int32     `gorm:"not null" json:"turn_index"`
	LegIndex    int32     `json:"leg_index"`
	ThrowsJSON  string    `json:"throws_json"`
	StateHash   string    `json:"state_hash"`
	TimestampMS int64     `json:"timestamp_ms"`
	CreatedAt   time.Time `json:"created_at"`
}

// LegRecord stores leg summary details (preserved for legacy data compatibility).
type LegRecord struct {
	ID        uint           `gorm:"primaryKey;autoIncrement" json:"id"`
	MatchID   string         `gorm:"index;not null" json:"match_id"`
	LegNumber int32          `json:"leg_number"`
	WinnerID  string         `json:"winner_id"`
	TurnsJSON string         `json:"turns_json"`
	CreatedAt time.Time      `json:"created_at"`
	UpdatedAt time.Time      `json:"updated_at"`
	DeletedAt gorm.DeletedAt `gorm:"index" json:"-"`
}
