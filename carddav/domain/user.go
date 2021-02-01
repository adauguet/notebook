package domain

import (
	"fmt"
	"strconv"
	"time"

	"github.com/adauguet/notebook-carddav/carddav"
	"github.com/emersion/go-vcard"
)

// User holds the user data
type User struct {
	ID           int64
	FirstName    string
	LastName     string
	Emails       []string
	PhoneNumbers []string
	Addresses    []Address
	LastUpdate   time.Time
}

// ToVCard converts a user to a vCard
func (user User) ToVCard() vcard.Card {
	card := vcard.Card{}

	card.AddValue(vcard.FieldVersion, "3.0")

	card.AddValue(vcard.FieldUID, strconv.FormatInt(user.ID, 10))

	card.AddName(&vcard.Name{
		FamilyName: user.LastName,
		GivenName:  user.FirstName,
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

// ToAddressObject converts a user to an carddav.AddressObject
func ToAddressObject(root string, user User) carddav.AddressObject {
	return carddav.AddressObject{
		Path:    root + fmt.Sprint(user.ID),
		ModTime: user.LastUpdate,
		ETag:    user.LastUpdate.Format("2006-01-02T15:04:05.000000-09:00"),
		Card:    user.ToVCard(),
	}
}
