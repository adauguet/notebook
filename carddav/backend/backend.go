package backend

import (
	"fmt"
	"strconv"
	"strings"
	"time"

	"github.com/adauguet/notebook-carddav/carddav"
	"github.com/adauguet/notebook-carddav/domain"
	"github.com/emersion/go-vcard"
)

// Backend ...
type Backend struct {
	Users                map[int64]domain.User
	AddressBookPath      string
	HomeSet              string
	PrincipalURL         string
	CurrentUserPrincipal string
}

func New() Backend {
	users := []domain.User{
		{
			ID:           1,
			FirstName:    "Jean-Pierre",
			LastName:     "RAFFARIN",
			Emails:       []string{"person1@example.com"},
			PhoneNumbers: []string{"06 00 00 00 03"},
			Addresses: []domain.Address{
				{
					Street:     "10 rue des Lilas",
					PostalCode: "69001",
					City:       "LYON",
					Country:    "FRANCE",
				},
			},
			LastUpdate: time.Now(),
		},
		{
			ID:           2,
			FirstName:    "Edouard",
			LastName:     "PHILIPPE",
			Emails:       []string{"person3@example.com"},
			PhoneNumbers: []string{"02 00 00 00 04"},
			Addresses: []domain.Address{
				{
					Street:     "5 avenue des Tilleuls",
					PostalCode: "44000",
					City:       "NANTES",
					Country:    "FRANCE",
				},
			},
			LastUpdate: time.Now(),
		},
		{
			ID:           3,
			FirstName:    "Emmanuel",
			LastName:     "MACRON",
			Emails:       []string{"person4@example.com"},
			PhoneNumbers: []string{"02 00 00 00 05"},
			Addresses: []domain.Address{
				{
					Street:      "Palais de l'Élysée",
					StreetLine2: "55 rue du Faubourg-Saint-Honoré",
					PostalCode:  "75008",
					City:        "PARIS",
					Country:     "FRANCE",
				},
			},
			LastUpdate: time.Now(),
		},
	}

	usersMap := make(map[int64]domain.User, len(users))
	for _, user := range users {
		usersMap[user.ID] = user
	}

	return Backend{
		Users:                usersMap,
		AddressBookPath:      "/adauguet/",
		HomeSet:              "/adauguet/",
		PrincipalURL:         "/adauguet/",
		CurrentUserPrincipal: "/adauguet/",
	}
}

// AddressBook ...
func (b Backend) AddressBook() (*carddav.AddressBook, error) {
	return &carddav.AddressBook{
		Path:            b.AddressBookPath,
		Name:            "CoRépertoire",
		Description:     "CoRépertoire est le premier répertoire privé en réseau !",
		MaxResourceSize: 4096,
		SupportedAddressData: []carddav.AddressDataType{
			{
				ContentType: "text/vcard",
				Version:     "3.0",
			},
		},
		HomeSet:              b.HomeSet,
		PrincipalURL:         b.PrincipalURL,
		CurrentUserPrincipal: b.CurrentUserPrincipal,
	}, nil
}

// GetAddressObject ...
func (b Backend) GetAddressObject(path string, req *carddav.AddressDataRequest) (*carddav.AddressObject, error) {
	components := strings.Split(path, "/")
	id, err := strconv.ParseInt(components[2], 10, 64)
	if err != nil {
		return nil, nil
	}
	ao := domain.ToAddressObject(b.AddressBookPath, b.Users[id])
	return &ao, nil
}

// ListAddressObjects ...
func (b Backend) ListAddressObjects(req *carddav.AddressDataRequest) ([]carddav.AddressObject, error) {
	values := make([]carddav.AddressObject, len(b.Users))
	for _, v := range b.Users {
		values = append(values, domain.ToAddressObject(b.AddressBookPath, v))
	}
	return values, nil
}

// QueryAddressObjects ...
func (b Backend) QueryAddressObjects(query *carddav.AddressBookQuery) ([]carddav.AddressObject, error) {
	values := make([]carddav.AddressObject, len(b.Users))
	for _, v := range b.Users {
		values = append(values, domain.ToAddressObject(b.AddressBookPath, v))
	}
	return values, nil
}

// PutAddressObject ...
func (b Backend) PutAddressObject(path string, card vcard.Card) (loc string, err error) {
	return "", fmt.Errorf("not implemented")
}

// DeleteAddressObject ...
func (b Backend) DeleteAddressObject(path string) error {
	return fmt.Errorf("not implemented")
}
