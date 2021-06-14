package postgres

import "github.com/adauguet/notebook-carddav/domain"

func (p postgres) GetCurrentUserByEmail(email string) (*domain.CurrentUser, error) {
	row := p.db.QueryRow(`
		SELECT
			id,
			given_name,
			family_name,
			avatar_url,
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

func (p postgres) GetCurrentUserById(id int64) (*domain.CurrentUser, error) {
	row := p.db.QueryRow(`
		SELECT
			id,
			given_name,
			family_name,
			avatar_url,
			email,
			salt,
			password
		FROM users
		WHERE id = $1`, id)
	user, err := scanCurrentUser(row)
	if err != nil {
		return nil, err
	}
	return &user, nil
}
