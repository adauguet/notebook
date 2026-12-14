package domain

import (
	"time"
)

// User holds the user data
type User struct {
	ID           int64     `json:"id"`
	GivenName    string    `json:"given_name"`
	FamilyName   string    `json:"family_name"`
	AvatarURL    *string   `json:"avatar_url"`
	Emails       []string  `json:"emails"`
	PhoneNumbers []string  `json:"phone_numbers"`
	Addresses    []Address `json:"addresses"`
	LastUpdate   time.Time
}
