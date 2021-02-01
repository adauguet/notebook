package main

import (
	"crypto/subtle"
	"fmt"
	"io"
	"net/http"
	"os"

	"github.com/emersion/go-vcard"

	"github.com/adauguet/notebook-carddav/backend"
	"github.com/adauguet/notebook-carddav/carddav"
)

func main() {

	h := carddav.Handler{
		Backend: backend.New(),
	}

	middlewares := basicAuth(&h, "antoine", "coucou")
	http.ListenAndServe(":8080", middlewares)
}

func basicAuth(next http.Handler, username, password string) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		user, pass, ok := r.BasicAuth()
		if !ok || subtle.ConstantTimeCompare([]byte(user), []byte(username)) != 1 || subtle.ConstantTimeCompare([]byte(pass), []byte(password)) != 1 {
			w.Header().Set("WWW-Authenticate", `Basic`)
			w.WriteHeader(401)
			return
		}
		next.ServeHTTP(w, r)
	}
}

func parseVCFFile(fn string) ([]vcard.Card, error) {
	f, err := os.Open(fn)
	if err != nil {
		return []vcard.Card{}, fmt.Errorf("could not open %s: %v", fn, err)
	}
	defer f.Close()

	decoder := vcard.NewDecoder(f)
	var cards []vcard.Card
	for {
		card, err := decoder.Decode()
		if err == io.EOF {
			break
		} else if err != nil {
			return []vcard.Card{}, fmt.Errorf("could not parse vCards: %v", err)
		}
		cards = append(cards, card)
	}

	return cards, nil
}
