package postgres

import (
	"database/sql"
	"fmt"

	"github.com/adauguet/notebook-carddav/domain"
	_ "github.com/lib/pq" // needed
)

type postgres struct {
	db *sql.DB
}

// New creates a new postgresql database with a given configuration
func New(c Config) (domain.Database, error) {
	connectionString := c.DatabaseSourceName()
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
	if c.Password == "" {
		return fmt.Sprintf("host=%s port=%d user=%s dbname=%s sslmode=disable", c.Host, c.Port, c.User, c.Dbname)
	}
	return fmt.Sprintf("host=%s port=%d user=%s password=%s dbname=%s sslmode=disable", c.Host, c.Port, c.User, c.Password, c.Dbname)
}
