package backend

import (
	"fmt"
	"strconv"
	"strings"
	"time"

	carddav "github.com/adauguet/notebook-carddav/carddav/domain"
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

func (b backend) GetAddressObject(userId int64, path string, req *carddav.AddressDataRequest) (*carddav.AddressObject, error) {
	components := strings.Split(path, "/")
	if len(components) != 3 {
		return nil, fmt.Errorf("path is invalid")
	}
	id, err := strconv.ParseInt(components[2], 10, 64)
	if err != nil {
		return nil, fmt.Errorf("could not parse int: %v", err)
	}
	user, err := b.Database.GetUser(userId, id)
	if err != nil {
		return nil, fmt.Errorf("could not get user: %v", err)
	}
	if user == nil {
		return nil, fmt.Errorf("user not found")
	}
	ao := ToAddressObject(b.AddressBookPath, *user)
	return &ao, nil
}

func (b backend) ListAddressObjects(userId int64, req *carddav.AddressDataRequest) ([]carddav.AddressObject, error) {
	users, err := b.Database.GetUsers(userId)
	if err != nil {
		return []carddav.AddressObject{}, err
	}
	values := make([]carddav.AddressObject, len(users))
	for _, v := range users {
		values = append(values, ToAddressObject(b.AddressBookPath, v))
	}
	return values, nil
}

// ToAddressObject converts a user to an carddav.AddressObject
func ToAddressObject(root string, user domain.User) carddav.AddressObject {
	return carddav.AddressObject{
		Path:    root + fmt.Sprint(user.ID),
		ModTime: user.LastUpdate,
		ETag:    time.Now().Format("2006-01-02T15:04:05.000000-09:00"),
		Card:    user.ToVCard(),
	}
}
