package domain

type Database interface {
	GetUser(currentUserId int64, userId int64) (*User, error)
	GetUsers(currentUserId int64) ([]User, error)
	GetCurrentUserByEmail(email string) (*CurrentUser, error)
}

type Router interface {
	Run()
}

// AuthRepo is able to authenticate a given user
type AuthRepo interface {
	Authenticate(username, password string) (userId int64, err error)
}
