package authrepo

import (
	"bytes"
	"crypto/sha1"
	"crypto/sha512"
	"encoding/hex"
	"fmt"

	"github.com/adauguet/notebook-carddav/carddav"
	"github.com/adauguet/notebook-carddav/domain"
	"golang.org/x/crypto/pbkdf2"
)

type authrepo struct {
	Database domain.Database
}

func New(db domain.Database) carddav.AuthRepo {
	return authrepo{
		Database: db,
	}
}

func (a authrepo) Authenticate(email, password string) (userId int64, err error) {
	cu, err := a.Database.GetCurrentUserByEmail(email)
	if err != nil {
		return 0, fmt.Errorf("could not get current user by email: %v", err)
	}
	hexHash := frontEnd(email, password)
	if !bytes.Equal(cu.Password, pbkdf2.Key([]byte(hexHash), cu.Salt, 4096, 32, sha512.New)) {
		return 0, fmt.Errorf("password is incorrect")
	}
	return cu.ID, nil
}

func frontEnd(email, password string) (hexHash string) {
	salt := []byte(email + "UQZbWhg2FFJ7da9e")
	hash_ := pbkdf2.Key([]byte(password), salt, 4096, 32, sha1.New)
	hexHash = string(hex.EncodeToString(hash_))
	return
}
