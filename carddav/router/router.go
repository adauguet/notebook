package router

import (
	"net/http"
	"strconv"

	carddav_ "github.com/adauguet/notebook-carddav/carddav"
	"github.com/adauguet/notebook-carddav/domain"
	"github.com/adauguet/notebook-carddav/service"
	"github.com/gin-gonic/gin"
)

type Router struct {
	AuthRepo    domain.AuthRepo
	CardDAV     carddav_.Server
	SessionRepo domain.SessionRepo
	Service     service.AvatarService
}

const (
	PROPFIND = "PROPFIND"
	REPORT   = "REPORT"
)

func (r *Router) Run(port int, allowOrigins []string) {
	e := gin.Default()

	e.Handle(PROPFIND, "/.well-known/carddav", r.basicAuth(), func(c *gin.Context) {
		c.Redirect(http.StatusMovedPermanently, "/carddav/")
	})

	carddav := e.Group("/carddav")
	{
		carddav.Use(r.basicAuth())

		path := "/carddav/propfind-response-path"

		carddav.Handle(PROPFIND, "/", r.handlePropfindAddressBook(path))
		carddav.Handle(REPORT, "/", r.handleReport)

		carddav.OPTIONS("/current-user-principal", r.handleOptions)
		carddav.Handle(PROPFIND, "/current-user-principal", r.handlePropfindAddressBook(path))

		carddav.Handle(PROPFIND, "/home-set", r.handlePropfindAddressBook(path))

		carddav.Handle(PROPFIND, "/propfind-response-path", r.handlePropfindAddressBook(path))
		carddav.Handle(REPORT, "/propfind-response-path", r.handleReport)

		carddav.PUT("/address-book-path/:id", methodNotAllowed)
		carddav.DELETE("/address-book-path/:id", methodNotAllowed)
	}

	avatar := e.Group("/avatar")
	{
		// access control origin middleware
		avatar.Use(CORSMiddleware(allowOrigins))

		avatar.Use(r.sessionAuth())
		avatar.POST("", r.updateAvatar)
		avatar.DELETE("", r.deleteAvatar)

		avatar.POST("cards/:id", r.updateCardImage)
	}

	e.Run(":" + strconv.Itoa(port))
}

func methodNotAllowed(c *gin.Context) {
	c.Status(http.StatusMethodNotAllowed)
}
