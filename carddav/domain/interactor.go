package domain

type Database interface {
	GetUser(currentUserId int64, userId int64) (*User, error)
	GetUsers(currentUserId int64) ([]User, error)
	GetCurrentUserByEmail(email string) (*CurrentUser, error)
}
