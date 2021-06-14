package postgres

import (
	"fmt"

	"github.com/adauguet/notebook-carddav/domain"
)

func (p postgres) GetUser(currentUserId int64, userId int64) (*domain.User, error) {
	row := p.db.QueryRow(`
		SELECT id, given_name, family_name, avatar_url
		FROM (
			SELECT contact_id
			FROM contacts_view
			WHERE user_id = $1 AND contact_id = $2) contacts
		INNER JOIN users ON contacts.contact_id = users.id`, currentUserId, userId)
	user, err := scanUser(row)
	if err != nil {
		return nil, err
	}
	err = p.hydrateUser(&user)
	if err != nil {
		return nil, fmt.Errorf("could not hydrate user: %v", err)
	}
	return &user, nil
}

func (p postgres) GetUsers(currentUserId int64) ([]domain.User, error) {
	rows, err := p.db.Query(`
		SELECT id, given_name, family_name, avatar_url
		FROM (
			SELECT contact_id
			FROM contacts_view
			WHERE user_id = $1) contacts
		INNER JOIN users ON contacts.contact_id = users.id`, currentUserId)
	if err != nil {
		return []domain.User{}, err
	}
	defer rows.Close()
	users := make([]domain.User, 0)
	for rows.Next() {
		user, err := scanUser(rows)
		if err != nil {
			return []domain.User{}, fmt.Errorf("could not scan row: %v", err)
		}
		users = append(users, user)
	}
	err = rows.Err()
	if err != nil {
		return []domain.User{}, fmt.Errorf("could not scan rows: %v", err)
	}
	for _, user := range users {
		err := p.hydrateUser(&user)
		if err != nil {
			return []domain.User{}, fmt.Errorf("could not hydrate user: %v", err)
		}
	}
	return users, nil
}

func (p postgres) hydrateUser(user *domain.User) error {
	emails, err := p.getUserEmails(user.ID)
	if err != nil {
		return fmt.Errorf("could not get user emails: %v", err)
	}
	user.Emails = emails
	phoneNumbers, err := p.getUserPhoneNumbers(user.ID)
	if err != nil {
		return fmt.Errorf("could not get user phone numbers: %v", err)
	}
	user.PhoneNumbers = phoneNumbers
	addresses, err := p.getUserAddresses(user.ID)
	if err != nil {
		return fmt.Errorf("could not get user addresses: %v", err)
	}
	user.Addresses = addresses
	return nil
}

func (p postgres) getUserEmails(userId int64) ([]string, error) {
	rows, err := p.db.Query(`SELECT email FROM emails WHERE user_id = $1`, userId)
	if err != nil {
		return []string{}, err
	}
	defer rows.Close()
	emails := make([]string, 0)
	for rows.Next() {
		email, err := scanString(rows)
		if err != nil {
			return []string{}, fmt.Errorf("could not scan row: %v", err)
		}
		emails = append(emails, email)
	}
	err = rows.Err()
	if err != nil {
		return []string{}, fmt.Errorf("could not scan rows: %v", err)
	}
	return emails, nil
}

func (p postgres) getUserPhoneNumbers(userId int64) ([]string, error) {
	rows, err := p.db.Query(`SELECT phone_number FROM phone_numbers WHERE user_id = $1`, userId)
	if err != nil {
		return []string{}, err
	}
	defer rows.Close()
	phoneNumbers := make([]string, 0)
	for rows.Next() {
		phoneNumber, err := scanString(rows)
		if err != nil {
			return []string{}, fmt.Errorf("could not scan row: %v", err)
		}
		phoneNumbers = append(phoneNumbers, phoneNumber)
	}
	err = rows.Err()
	if err != nil {
		return []string{}, fmt.Errorf("could not scan rows: %v", err)
	}
	return phoneNumbers, nil
}

func (p postgres) getUserAddresses(userId int64) ([]domain.Address, error) {
	rows, err := p.db.Query(`SELECT street, street_line_2, postal_code, city, country FROM addresses WHERE user_id = $1`, userId)
	if err != nil {
		return []domain.Address{}, err
	}
	defer rows.Close()
	addresses := make([]domain.Address, 0)
	for rows.Next() {
		address, err := scanAddress(rows)
		if err != nil {
			return []domain.Address{}, fmt.Errorf("could not scan row: %v", err)
		}
		addresses = append(addresses, address)
	}
	err = rows.Err()
	if err != nil {
		return []domain.Address{}, fmt.Errorf("could not scan rows: %v", err)
	}
	return addresses, nil
}

func (p postgres) UpdateAvatarURL(currentUserId int64, avatarURL string) error {
	_, err := p.db.Exec(`UPDATE users SET avatar_url = $1 WHERE id = $2`, avatarURL, currentUserId)
	return err
}

func (p postgres) GetCardById(currentUserId, cardId int64) (*domain.Card, error) {
	row := p.db.QueryRow(`SELECT id, user_id, image_url FROM cards WHERE id = $1 AND user_id = $2`, cardId, currentUserId)
	user, err := scanCard(row)
	if err != nil {
		return nil, err
	}
	return &user, nil
}

func (p postgres) UpdateCardImageURL(currentUserId, cardId int64, imageURL string) error {
	_, err := p.db.Exec(`UPDATE cards SET image_url = $1 WHERE id = $2 AND user_id = $3`, imageURL, cardId, currentUserId)
	return err
}
