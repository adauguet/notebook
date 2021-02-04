package router

import (
	"encoding/base64"
	"fmt"
	"log"
	"net/http"
	"strings"

	"github.com/gin-gonic/gin"
)

func (r Router) basicAuth() gin.HandlerFunc {
	return func(c *gin.Context) {
		userId, err := r.authorize(c.Request.Header.Get("Authorization"))
		if err != nil {
			log.Printf("could not authorize user: %v", err)
			c.Header("WWW-Authenticate", "Basic")
			c.AbortWithStatus(http.StatusUnauthorized)
			return
		}
		c.Set("current-user-id", userId)
	}
}

func (r Router) authorize(header string) (userId int64, err error) {
	auth := strings.SplitN(header, " ", 2)
	if len(auth) != 2 || auth[0] != "Basic" {
		return 0, fmt.Errorf("could not decode basic authorization header")
	}
	payload, err := base64.StdEncoding.DecodeString(auth[1])
	if err != nil {
		return 0, fmt.Errorf("could not decode base64 string: %v", err)
	}
	pair := strings.SplitN(string(payload), ":", 2)
	if len(pair) != 2 {
		return 0, fmt.Errorf("could not decode username password")
	}
	userId, err = r.AuthRepo.Authenticate(pair[0], pair[1])
	if err != nil {
		return 0, fmt.Errorf("could not authenticate user %s: %v", pair[0], err)
	}
	return userId, nil
}
