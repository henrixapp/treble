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
	ID         string         `gorm:"primaryKey" json:"id"`
	MatchCode  string         `gorm:"index;not null" json:"match_code"`
	GameType   int32          `json:"game_type"` // 0: X01, 1: Cricket
	ConfigJSON string         `json:"config_json"`
	WinnerID   string         `json:"winner_id"`
	IsFinished bool           `gorm:"default:false" json:"is_finished"`
	CreatedAt  time.Time      `json:"created_at"`
	UpdatedAt  time.Time      `json:"updated_at"`
	DeletedAt  gorm.DeletedAt `gorm:"index" json:"-"`
	Legs       []LegRecord    `gorm:"foreignKey:MatchID" json:"legs,omitempty"`
}

// LegRecord stores leg summary details.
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
