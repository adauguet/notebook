package domain

type CurrentUser struct {
	ID        int64
	FirstName string
	LastName  string
	Email     string
	Salt      []byte
	Password  []byte
}
