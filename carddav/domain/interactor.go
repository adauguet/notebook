package domain

type Database interface {
	GetUser(id int64) (*User, error)
	GetUsers() ([]User, error)
}
