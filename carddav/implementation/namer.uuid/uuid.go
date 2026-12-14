package uuid

import (
	"github.com/adauguet/notebook-carddav/domain"
	uuid_ "github.com/satori/go.uuid"
)

type namer struct{}

func New() domain.Namer {
	return namer{}
}

func (n namer) Create() string {
	return uuid_.NewV4().String()
}
