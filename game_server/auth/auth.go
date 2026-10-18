package auth

import (
	"encoding/base64"
	"encoding/json"
	"errors"
	"fmt"
	"strings"
	"time"

	"github.com/google/uuid"
	"golang.org/x/crypto/bcrypt"
	"gorm.io/gorm"

	"treble-game-server/database"
	"treble-game-server/remotegame"
)

var (
	ErrUserAlreadyExists = errors.New("user already exists")
	ErrInvalidCredentials = errors.New("invalid username/email or password")
	ErrUserNotFound      = errors.New("user not found")
)

// HashPassword hashes a plaintext password using bcrypt.
func HashPassword(password string) (string, error) {
	bytes, err := bcrypt.GenerateFromPassword([]byte(password), bcrypt.DefaultCost)
	return string(bytes), err
}

// CheckPassword compares a plaintext password against a bcrypt hash.
func CheckPassword(password, hash string) bool {
	err := bcrypt.CompareHashAndPassword([]byte(hash), []byte(password))
	return err == nil
}

// AuthService manages user authentication, identities, and profiles.
type AuthService struct {
	db     *gorm.DB
	secret string
	ttl    time.Duration
}

// NewAuthService creates a new AuthService.
func NewAuthService(db *gorm.DB, secret string, ttl time.Duration) *AuthService {
	if ttl == 0 {
		ttl = 72 * time.Hour
	}
	return &AuthService{
		db:     db,
		secret: secret,
		ttl:    ttl,
	}
}

// Register creates a new local user with username, email, password, and display name.
func (s *AuthService) Register(username, email, password, displayName string) (*remotegame.AuthResponse, error) {
	username = strings.TrimSpace(username)
	email = strings.TrimSpace(strings.ToLower(email))
	if displayName == "" {
		displayName = username
	}

	// Check if user exists
	var existing database.User
	if err := s.db.Where("username = ? OR (email != '' AND email = ?)", username, email).First(&existing).Error; err == nil {
		return nil, ErrUserAlreadyExists
	}

	hash, err := HashPassword(password)
	if err != nil {
		return nil, fmt.Errorf("failed to hash password: %w", err)
	}

	var emailPtr *string
	if email != "" {
		emailPtr = &email
	}

	userID := "usr_" + strings.ReplaceAll(uuid.New().String(), "-", "")[:16]

	user := database.User{
		ID:          userID,
		Username:    username,
		Email:       emailPtr,
		DisplayName: displayName,
		Identities: []database.PlayerIdentity{
			{
				Provider:       "local",
				ProviderUserID: username,
				PasswordHash:   hash,
			},
		},
		Stats: database.PlayerStats{
			UserID: userID,
		},
	}

	if err := s.db.Create(&user).Error; err != nil {
		return nil, fmt.Errorf("failed to create user: %w", err)
	}

	token, err := GenerateToken(user.ID, user.Username, user.DisplayName, s.secret, s.ttl)
	if err != nil {
		return nil, err
	}

	profile := &remotegame.PlayerProfile{
		PlayerId:           user.ID,
		Username:           user.Username,
		DisplayName:        user.DisplayName,
		Average:            0,
		CheckoutPercentage: 0,
		MatchesPlayed:      0,
		MatchesWon:         0,
	}

	return &remotegame.AuthResponse{
		Token:   token,
		Profile: profile,
	}, nil
}

// Login authenticates a local user with username or email and password.
func (s *AuthService) Login(usernameOrEmail, password string) (*remotegame.AuthResponse, error) {
	identifier := strings.TrimSpace(usernameOrEmail)

	var user database.User
	err := s.db.Preload("Identities").Preload("Stats").
		Where("username = ? OR email = ?", identifier, strings.ToLower(identifier)).
		First(&user).Error
	if err != nil {
		return nil, ErrInvalidCredentials
	}

	var localIdentity *database.PlayerIdentity
	for i := range user.Identities {
		if user.Identities[i].Provider == "local" {
			localIdentity = &user.Identities[i]
			break
		}
	}

	if localIdentity == nil || !CheckPassword(password, localIdentity.PasswordHash) {
		return nil, ErrInvalidCredentials
	}

	token, err := GenerateToken(user.ID, user.Username, user.DisplayName, s.secret, s.ttl)
	if err != nil {
		return nil, err
	}

	profile := s.buildProfile(&user, &user.Stats)

	return &remotegame.AuthResponse{
		Token:   token,
		Profile: profile,
	}, nil
}

// FederatedLogin authenticates or provisions a user using Google or Apple identity tokens.
func (s *AuthService) FederatedLogin(provider remotegame.FederatedLoginRequest_Provider, idToken, displayName string) (*remotegame.AuthResponse, error) {
	providerName := "custom"
	switch provider {
	case remotegame.FederatedLoginRequest_GOOGLE:
		providerName = "google"
	case remotegame.FederatedLoginRequest_APPLE:
		providerName = "apple"
	}

	providerUserID, email, name := parseFederatedToken(idToken)
	if providerUserID == "" {
		return nil, errors.New("invalid federated identity token: subject empty")
	}

	if displayName != "" {
		name = displayName
	} else if name == "" {
		name = providerName + "_player"
	}

	// Check if identity already exists
	var identity database.PlayerIdentity
	err := s.db.Where("provider = ? AND provider_user_id = ?", providerName, providerUserID).First(&identity).Error

	var user database.User
	if err == nil {
		// Existing identity, fetch user
		if err := s.db.Preload("Stats").Where("id = ?", identity.UserID).First(&user).Error; err != nil {
			return nil, fmt.Errorf("user not found for existing identity: %w", err)
		}
	} else {
		// New federated identity. Check if user with same email exists
		foundByEmail := false
		if email != "" {
			if err := s.db.Preload("Stats").Where("email = ?", email).First(&user).Error; err == nil {
				foundByEmail = true
			}
		}

		if foundByEmail {
			// Link identity to existing user
			newIdentity := database.PlayerIdentity{
				UserID:         user.ID,
				Provider:       providerName,
				ProviderUserID: providerUserID,
			}
			s.db.Create(&newIdentity)
		} else {
			// Create brand new user
			userID := "usr_" + strings.ReplaceAll(uuid.New().String(), "-", "")[:16]
			username := fmt.Sprintf("%s_%s", providerName, strings.ReplaceAll(uuid.New().String(), "-", "")[:8])

			var emailPtr *string
			if email != "" {
				emailPtr = &email
			}

			user = database.User{
				ID:          userID,
				Username:    username,
				Email:       emailPtr,
				DisplayName: name,
				Identities: []database.PlayerIdentity{
					{
						Provider:       providerName,
						ProviderUserID: providerUserID,
					},
				},
				Stats: database.PlayerStats{
					UserID: userID,
				},
			}
			if err := s.db.Create(&user).Error; err != nil {
				return nil, fmt.Errorf("failed to create federated user: %w", err)
			}
		}
	}

	token, err := GenerateToken(user.ID, user.Username, user.DisplayName, s.secret, s.ttl)
	if err != nil {
		return nil, err
	}

	profile := s.buildProfile(&user, &user.Stats)

	return &remotegame.AuthResponse{
		Token:   token,
		Profile: profile,
	}, nil
}

// GetProfile retrieves player profile by ID.
func (s *AuthService) GetProfile(playerID string) (*remotegame.PlayerProfile, error) {
	var user database.User
	if err := s.db.Preload("Stats").Where("id = ?", playerID).First(&user).Error; err != nil {
		return nil, ErrUserNotFound
	}

	return s.buildProfile(&user, &user.Stats), nil
}

func (s *AuthService) buildProfile(user *database.User, stats *database.PlayerStats) *remotegame.PlayerProfile {
	profile := &remotegame.PlayerProfile{
		PlayerId:    user.ID,
		Username:    user.Username,
		DisplayName: user.DisplayName,
	}

	if stats != nil {
		profile.Average = stats.Average
		profile.CheckoutPercentage = stats.CheckoutPercentage
		profile.MatchesPlayed = stats.MatchesPlayed
		profile.MatchesWon = stats.MatchesWon
	}

	return profile
}

// parseFederatedToken inspects an ID token. Supports JWT format or raw subject string.
func parseFederatedToken(tokenStr string) (sub, email, name string) {
	parts := strings.Split(tokenStr, ".")
	if len(parts) >= 2 {
		payloadBytes, err := base64.RawURLEncoding.DecodeString(parts[1])
		if err == nil {
			var claims struct {
				Sub   string `json:"sub"`
				Email string `json:"email"`
				Name  string `json:"name"`
			}
			if err := json.Unmarshal(payloadBytes, &claims); err == nil && claims.Sub != "" {
				return claims.Sub, claims.Email, claims.Name
			}
		}
	}
	// Fallback: treat raw string as provider user ID
	return tokenStr, "", ""
}
