package domain

type AccountData struct {
	Email      Email    `json:"email"`
	Password   Password `json:"password"`
	GivenName  string   `json:"given_name"`
	FamilyName string   `json:"family_name"`
}
