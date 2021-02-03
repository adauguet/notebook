package postgres

import (
	"fmt"

	"github.com/adauguet/notebook-carddav/domain"
)

type scanner interface {
	Scan(dest ...interface{}) error
}

func scanUser(s scanner) (domain.User, error) {
	var id int64
	var firstName, lastName string
	err := s.Scan(&id, &firstName, &lastName)
	if err != nil {
		return domain.User{}, fmt.Errorf("could not scan user: %v", err)
	}
	return domain.User{
		ID:        id,
		FirstName: firstName,
		LastName:  lastName,
	}, nil
}
