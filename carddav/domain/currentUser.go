package domain

type CurrentUser struct {
	ID         int64   `json:"id"`
	GivenName  string  `json:"given_name"`
	FamilyName string  `json:"family_name"`
	AvatarURL  *string `json:"avatar_url"`
	Email      string  `json:"email"`
	Salt       []byte
	Password   []byte
}
