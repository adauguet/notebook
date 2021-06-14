package backend

import (
	"fmt"
	"strconv"
	"strings"
	"time"

	carddav "github.com/adauguet/notebook-carddav/carddav/domain"
	"github.com/adauguet/notebook-carddav/domain"
	"github.com/emersion/go-vcard"
)

type backend struct {
	Database domain.Database
	Config   Config
}

type Config struct {
	AddressBookPath      string `yaml:"address_book_path"`
	HomeSet              string `yaml:"home_set"`
	PrincipalURL         string `yaml:"principal_url"`
	CurrentUserPrincipal string `yaml:"current_user_principal"`
}

func New(db domain.Database, c Config) carddav.Backend {
	return backend{
		Config:   c,
		Database: db,
	}
}

func (b backend) AddressBook() (*carddav.AddressBook, error) {
	return &carddav.AddressBook{
		Path:            b.Config.AddressBookPath,
		Name:            "CoRépertoire",
		Description:     "CoRépertoire est le premier répertoire privé en réseau !",
		MaxResourceSize: 4096,
		SupportedAddressData: []carddav.AddressDataType{
			{
				ContentType: "text/vcard",
				Version:     "3.0",
			},
		},
		HomeSet:              b.Config.HomeSet,
		PrincipalURL:         b.Config.PrincipalURL,
		CurrentUserPrincipal: b.Config.CurrentUserPrincipal,
	}, nil
}

func (b backend) GetAddressObject(userId int64, path string, req *carddav.AddressDataRequest) (*carddav.AddressObject, error) {
	components := strings.Split(path, "/")

	if len(components) < 1 {
		return nil, fmt.Errorf("path [%s] is invalid", path)
	}
	id, err := strconv.ParseInt(components[len(components)-1], 10, 64)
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
	ao := NewAddressObject(b.Config.AddressBookPath, *user)
	return &ao, nil
}

func (b backend) ListAddressObjects(userId int64, req *carddav.AddressDataRequest) ([]carddav.AddressObject, error) {
	users, err := b.Database.GetUsers(userId)
	if err != nil {
		return []carddav.AddressObject{}, err
	}
	values := make([]carddav.AddressObject, len(users))
	for i, v := range users {
		values[i] = NewAddressObject(b.Config.AddressBookPath, v)
	}
	return values, nil
}

// NewAddressObject converts a user to an carddav.AddressObject
func NewAddressObject(root string, user domain.User) carddav.AddressObject {
	return carddav.AddressObject{
		Path:    root + fmt.Sprint(user.ID),
		ModTime: user.LastUpdate,
		ETag:    time.Now().Format("2006-01-02T15:04:05.000000-09:00"),
		Card:    ToVCard(user),
	}
}

// ToVCard converts a user to a vCard
func ToVCard(user domain.User) vcard.Card {
	card := vcard.Card{}
	card.AddValue(vcard.FieldVersion, "3.0")
	card.AddValue(vcard.FieldUID, strconv.FormatInt(user.ID, 10))
	card.AddName(&vcard.Name{
		FamilyName: strings.ToUpper(user.FamilyName),
		GivenName:  strings.Title(strings.ToLower(user.GivenName)),
	})
	for _, e := range user.Emails {
		card.AddValue(vcard.FieldEmail, e)
	}
	for _, pn := range user.PhoneNumbers {
		card.AddValue(vcard.FieldTelephone, pn)
	}
	for _, a := range user.Addresses {
		card.AddAddress(&vcard.Address{
			StreetAddress:   a.Street,
			ExtendedAddress: a.StreetLine2,
			PostalCode:      a.PostalCode,
			Locality:        a.City,
			Country:         a.Country,
		})
	}
	return card
}
