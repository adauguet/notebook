package domain

type CurrentUser struct {
	ID        int64   `json:"id"`
	FirstName string  `json:"first_name"`
	LastName  string  `json:"last_name"`
	AvatarURL *string `json:"avatar_url"`
	Email     string  `json:"email"`
	Salt      []byte
	Password  []byte
}
