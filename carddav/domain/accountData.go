package domain

type AccountData struct {
	Email     Email    `json:"email"`
	Password  Password `json:"password"`
	FirstName string   `json:"first_name"`
	LastName  string   `json:"last_name"`
}
