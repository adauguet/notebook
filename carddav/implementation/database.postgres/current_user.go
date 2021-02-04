package postgres

import "github.com/adauguet/notebook-carddav/domain"

func (p postgres) GetCurrentUserByEmail(email string) (*domain.CurrentUser, error) {
	row := p.db.QueryRow(`
		SELECT
			id,
			first_name,
			last_name,
			email,
			salt,
			password
		FROM users
		WHERE email = $1`, email)
	user, err := scanCurrentUser(row)
	if err != nil {
		return nil, err
	}
	return &user, nil
}
