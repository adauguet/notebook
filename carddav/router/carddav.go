package router

import (
	"encoding/xml"
	"fmt"
	"log"
	"mime"
	"net/http"
	"strings"

	carddav_ "github.com/adauguet/notebook-carddav/carddav"
	carddav "github.com/adauguet/notebook-carddav/carddav/domain"
	"github.com/gin-gonic/gin"
)

func (r *Router) handlePropfindAddressBook(path string) gin.HandlerFunc {
	return func(c *gin.Context) {
		var propfind carddav.Propfind
		if err := decodeXMLRequest(c.Request, &propfind); err != nil {
			log.Printf("could not decode XML request: %v", err)
			c.AbortWithStatus(http.StatusBadRequest)
			return
		}

		depth := carddav.DepthInfinity
		if s := c.Request.Header.Get("Depth"); s != "" {
			var err error
			depth, err = carddav.ParseDepth(s)
			if err != nil {
				log.Printf("could not parse depth: %v", err)
				c.AbortWithStatus(http.StatusBadGateway)
				return
			}
		}

		// Get current user id provided by the basic auth middleware
		userId := c.MustGet("current-user-id").(int64)

		ms, err := r.CardDAV.PropfindAddressBook(path, userId, &propfind, depth)
		if err != nil {
			log.Printf("could not execute propfind address book: %v", err)
			c.AbortWithStatus(http.StatusBadRequest)
			return
		}

		serveMultistatus(c.Writer, ms)
	}
}

func (router *Router) handleOptions(c *gin.Context) {
	c.Header("DAV", strings.Join([]string{"addressbook", "1", "3"}, ", "))
	c.Header("Allow", strings.Join([]string{http.MethodOptions, PROPFIND, REPORT}, ", "))
	c.Status(http.StatusNoContent)
}

func (r *Router) handleReport(c *gin.Context) {
	var report carddav_.ReportReq
	if err := decodeXMLRequest(c.Request, &report); err != nil {
		log.Printf("could not decode xml request: %v", err)
		c.AbortWithStatus(http.StatusBadRequest)
		return
	}

	userId := c.MustGet("current-user-id").(int64)

	if report.Multiget != nil {
		ms, err := r.CardDAV.HandleMultiget(userId, report.Multiget)
		if err != nil {
			log.Printf("could not handle multi get: %v", err)
			c.AbortWithStatus(http.StatusBadRequest)
			return
		} else {
			serveMultistatus(c.Writer, ms)
			return
		}
	}

	log.Printf("carddav: expected addressbook-query or addressbook-multiget element in REPORT request")
	c.AbortWithStatus(http.StatusBadRequest)
}
func decodeXMLRequest(r *http.Request, v interface{}) error {
	t, _, _ := mime.ParseMediaType(r.Header.Get("Content-Type"))
	if t != "application/xml" && t != "text/xml" {
		return fmt.Errorf("webdav: expected application/xml request")
	}

	if err := xml.NewDecoder(r.Body).Decode(v); err != nil {
		return fmt.Errorf("could not decode body: %v", err)
	}
	return nil
}

func serveXML(w http.ResponseWriter) *xml.Encoder {
	w.Header().Add("Content-Type", "text/xml; charset=\"utf-8\"")
	w.Write([]byte(xml.Header))
	return xml.NewEncoder(w)
}

func serveMultistatus(w http.ResponseWriter, ms *carddav.Multistatus) error {
	// TODO: streaming
	w.WriteHeader(http.StatusMultiStatus)
	return serveXML(w).Encode(ms)
}
