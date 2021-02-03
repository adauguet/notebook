package store

import (
	"fmt"
	"log"
	"strconv"
	"strings"

	"github.com/adauguet/notebook-carddav/carddav"
	"github.com/adauguet/notebook-carddav/domain"
)

type backend struct {
	AddressBookPath      string
	HomeSet              string
	PrincipalURL         string
	CurrentUserPrincipal string
	Database             domain.Database
}

func New(db domain.Database) carddav.Backend {
	return backend{
		AddressBookPath:      "/adauguet/",
		HomeSet:              "/adauguet/",
		PrincipalURL:         "/adauguet/",
		CurrentUserPrincipal: "/adauguet/",
		Database:             db,
	}
}

func (b backend) AddressBook() (*carddav.AddressBook, error) {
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

func (b backend) GetAddressObject(path string, req *carddav.AddressDataRequest) (*carddav.AddressObject, error) {
	components := strings.Split(path, "/")
	log.Printf("path components: %v %d", components, len(components))
	if len(components) != 3 {
		return nil, fmt.Errorf("path is invalid")
	}
	id, err := strconv.ParseInt(components[2], 10, 64)
	if err != nil {
		return nil, fmt.Errorf("could not parse int: %v", err)
	}
	user, err := b.Database.GetUser(id)
	if err != nil {
		return nil, fmt.Errorf("could not get user: %v", err)
	}
	if user == nil {
		return nil, fmt.Errorf("user not found")
	}
	ao := domain.ToAddressObject(b.AddressBookPath, *user)
	return &ao, nil
}

func (b backend) ListAddressObjects(req *carddav.AddressDataRequest) ([]carddav.AddressObject, error) {
	users, err := b.Database.GetUsers()
	if err != nil {
		return []carddav.AddressObject{}, err
	}
	values := make([]carddav.AddressObject, len(users))
	for _, v := range users {
		values = append(values, domain.ToAddressObject(b.AddressBookPath, v))
	}
	return values, nil
}
