package domain

import (
	"encoding/json"
	"fmt"
	"regexp"
)

type Email struct {
	raw string
}

func (email *Email) UnmarshalJSON(b []byte) error {
	var s string
	if err := json.Unmarshal(b, &s); err != nil {
		return err
	}
	*email = Email{raw: s}
	return nil
}

func (email Email) MarshalJSON() ([]byte, error) {
	return json.Marshal(email.raw)
}

func MakeEmail(s string) (*Email, error) {
	m, err := regexp.MatchString(`^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,64}$`, s)
	if err != nil {
		return nil, fmt.Errorf("could not make email: %v", err)
	}
	if m {
		return &Email{raw: s}, nil
	}
	return nil, fmt.Errorf("could not make email: invalid")
}
