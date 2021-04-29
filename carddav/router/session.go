package router

import (
	"log"
	"net/http"

	"github.com/gin-gonic/gin"
)

func (r *Router) sessionAuth() gin.HandlerFunc {
	return func(c *gin.Context) {

		sessionId, err := c.Cookie("session_id")
		if err != nil {
			log.Printf("could not read session_id cookie: %v", err)
			c.AbortWithStatus(http.StatusBadRequest)
			return
		}

		userId, err := r.SessionRepo.Check(sessionId)
		if err != nil {
			log.Printf("could not authorize user with invalid session id: %v", err)
			c.AbortWithStatus(http.StatusUnauthorized)
			return
		}

		c.Set("user_id", userId)
	}
}
