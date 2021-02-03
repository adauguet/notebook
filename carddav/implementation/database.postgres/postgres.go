package postgres

import (
	"database/sql"
	"fmt"
	"log"

	"github.com/adauguet/notebook-carddav/domain"
	_ "github.com/lib/pq" // needed
)

type postgres struct {
	db *sql.DB
}

// New ..
func New(c Config) (domain.Database, error) {
	connectionString := c.DatabaseSourceName()
	log.Println(connectionString)
	db, err := sql.Open("postgres", connectionString)
	if err != nil {
		return nil, fmt.Errorf("could not open database: %v", err)
	}
	err = db.Ping()
	if err != nil {
		return nil, fmt.Errorf("could not ping database: %v", err)
	}
	return postgres{
		db: db,
	}, nil
}

// Config represents database connection parameters
type Config struct {
	Host     string `yaml:"host"`
	Port     int    `yaml:"port"`
	User     string `yaml:"user"`
	Password string `yaml:"password"`
	Dbname   string `yaml:"dbname"`
}

// DatabaseSourceName returns a string interpolation of database connection parameters
func (c Config) DatabaseSourceName() string {
	return fmt.Sprintf("host=%s port=%d user=%s dbname=%s sslmode=disable", c.Host, c.Port, c.User, c.Dbname)
}

func (p postgres) GetUser(id int64) (*domain.User, error) {
	row := p.db.QueryRow(`
		SELECT
			id,
			first_name,
			last_name
		FROM users
		WHERE id = $1`, id)
	user, err := scanUser(row)
	if err != nil {
		return nil, err
	}
	return &user, nil
}

func (p postgres) GetUsers() ([]domain.User, error) {
	rows, err := p.db.Query(`
		SELECT
			id,
			first_name,
			last_name
		FROM users`)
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
	return users, nil
}

func (p postgres) SearchUsers(query string, limit int) ([]domain.User, error) {
	return []domain.User{}, nil
}
