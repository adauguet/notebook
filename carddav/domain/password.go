package domain

import (
	"encoding/json"
	"fmt"
)

type Password struct {
	raw string
}

func (password *Password) UnmarshalJSON(b []byte) error {
	var s string
	if err := json.Unmarshal(b, &s); err != nil {
		return err
	}
	*password = Password{raw: s}
	return nil
}

func (password Password) MarshalJSON() ([]byte, error) {
	return json.Marshal(password.raw)
}

func MakePassword(s string) (*Password, error) {
	if len(s) >= 8 {
		return &Password{raw: s}, nil
	} else {
		return nil, fmt.Errorf("could not make password: password should make at least 8 characters")
	}
}
