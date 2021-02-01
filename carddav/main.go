package main

import (
	"net/http"

	"github.com/adauguet/notebook-carddav/backend"
	"github.com/adauguet/notebook-carddav/carddav"
	"github.com/gin-gonic/gin"
)

// func main() {

// 	h := carddav.Handler{
// 		Backend: backend.New(),
// 	}

// 	middlewares := basicAuth(&h, "antoine", "coucou")
// 	http.ListenAndServe(":8080", middlewares)
// }

func main() {
	r := gin.Default()

	r.Use(gin.BasicAuth(gin.Accounts{
		"antoine": "coucou",
	}))

	h := carddav.Handler{
		Backend: backend.New(),
	}

	const PROPFIND = "PROPFIND"
	const REPORT = "REPORT"

	r.Handle(PROPFIND, "/.well-known/carddav", func(c *gin.Context) {
		c.Redirect(http.StatusMovedPermanently, "/carddav")
	})

	dav := r.Group("/carddav")
	{
		dav.Handle(PROPFIND, "/", h.HandlePropfindAddressBook)
		dav.Handle(REPORT, "/", h.HandleReport)
	}

	adauguet := r.Group("/adauguet")
	{
		adauguet.OPTIONS("/", h.HandleOptions)
		adauguet.GET("/", h.HandleGet)
		adauguet.Handle(PROPFIND, "/", h.HandlePropfindAddressBook)
		adauguet.Handle(REPORT, "/", h.HandleReport)

		id := adauguet.Group("/:id")
		{
			id.PUT("/", methodNotAllowed)
			id.DELETE("/", methodNotAllowed)
		}
	}

	r.Run()
}

func methodNotAllowed(c *gin.Context) {
	c.Status(http.StatusMethodNotAllowed)
}
