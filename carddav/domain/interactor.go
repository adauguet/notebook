package domain

import "io"

type Database interface {
	GetUser(currentUserId int64, userId int64) (*User, error)
	GetUsers(currentUserId int64) ([]User, error)
	GetCurrentUserByEmail(email string) (*CurrentUser, error)
	UpdateAvatarURL(currentUserId int64, avatarURL string) error
	GetCurrentUserById(id int64) (*CurrentUser, error)
	GetCardById(currentUserId, cardId int64) (*Card, error)
	UpdateCardImageURL(currentUserId, cardId int64, imageURL string) error
}

type AuthRepo interface {
	Authenticate(username, password string) (userId int64, err error)
}

type AvatarRepo interface {
	Store(reader io.Reader, filename string) (string, error)
	Delete(name string) error
}

type SessionRepo interface {
	Check(sessionId string) (int64, error)
}

type Namer interface {
	Create() string
}
