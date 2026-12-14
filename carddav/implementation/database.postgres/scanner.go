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
	var givenName, familyName string
	var avatarUrl *string
	err := s.Scan(&id, &givenName, &familyName, &avatarUrl)
	if err != nil {
		return domain.User{}, fmt.Errorf("could not scan user: %v", err)
	}
	return domain.User{
		ID:         id,
		GivenName:  givenName,
		FamilyName: familyName,
		AvatarURL:  avatarUrl,
	}, nil
}

func scanCurrentUser(s scanner) (domain.CurrentUser, error) {
	var id int64
	var givenName, familyName, email string
	var salt, password []byte
	var avatarUrl *string
	err := s.Scan(&id, &givenName, &familyName, &avatarUrl, &email, &salt, &password)
	if err != nil {
		return domain.CurrentUser{}, fmt.Errorf("could not scan user: %v", err)
	}
	return domain.CurrentUser{
		ID:         id,
		GivenName:  givenName,
		FamilyName: familyName,
		AvatarURL:  avatarUrl,
		Email:      email,
		Salt:       salt,
		Password:   password,
	}, nil
}

func scanString(s scanner) (string, error) {
	var str string
	err := s.Scan(&str)
	if err != nil {
		return "", fmt.Errorf("could not scan string: %v", err)
	}
	return str, nil
}

func scanAddress(s scanner) (domain.Address, error) {
	var street, streetLine2, postalCode, city, country string
	err := s.Scan(&street, &streetLine2, &postalCode, &city, &country)
	if err != nil {
		return domain.Address{}, fmt.Errorf("could not scan address: %v", err)
	}
	return domain.Address{
		Street:      street,
		StreetLine2: streetLine2,
		PostalCode:  postalCode,
		City:        city,
		Country:     country,
	}, nil
}

func scanCard(s scanner) (domain.Card, error) {
	var id, userId int64
	var avatarUrl *string
	err := s.Scan(&id, &userId, &avatarUrl)
	if err != nil {
		return domain.Card{}, fmt.Errorf("could not scan card: %v", err)
	}
	return domain.Card{
		ID:        id,
		UserId:    userId,
		AvatarURL: avatarUrl,
	}, nil
}
