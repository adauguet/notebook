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
		uname, pass, err := parseAuthHeader(c.Request.Header.Get("Authorization"))
		if err != nil {
			log.Printf("could not authorize user: %v", err)
			c.Header("WWW-Authenticate", "Basic")
			c.AbortWithStatus(http.StatusUnauthorized)
			return
		}

		userId, err := r.AuthRepo.Authenticate(uname, pass)
		if err != nil {
			log.Printf("could not authenticate user %s: %v", uname, err)
			c.AbortWithStatus(http.StatusUnauthorized)
			return
		}

		c.Set("current-user-id", userId)
	}
}

func parseAuthHeader(header string) (username string, password string, err error) {
	auth := strings.SplitN(header, " ", 2)
	if len(auth) != 2 || auth[0] != "Basic" {
		return "", "", fmt.Errorf("could not decode basic authorization header")
	}
	payload, err := base64.StdEncoding.DecodeString(auth[1])
	if err != nil {
		return "", "", fmt.Errorf("could not decode base64 string: %v", err)
	}
	pair := strings.SplitN(string(payload), ":", 2)
	if len(pair) != 2 {
		return "", "", fmt.Errorf("could not decode username password")
	}
	return pair[0], pair[1], nil
}
