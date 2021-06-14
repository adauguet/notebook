package router

import (
	"log"
	"net/http"
	"strconv"

	"github.com/gin-gonic/gin"
)

func (r *Router) updateAvatar(c *gin.Context) {

	fh, err := c.FormFile("avatar")
	if err != nil {
		log.Printf("could not retrieve form file: %v", err)
		c.AbortWithStatusJSON(http.StatusBadRequest, gin.H{"error": "could not retrieve form file"})
		return
	}

	file, err := fh.Open()
	if err != nil {
		log.Printf("could not open file: %v", err)
		c.AbortWithStatusJSON(http.StatusBadRequest, gin.H{"error": "could not open file"})
		return
	}

	userId, ok := c.MustGet("user_id").(int64)
	if !ok {
		log.Printf("could not retrieve user")
		c.AbortWithStatus(http.StatusInternalServerError)
		return
	}

	urlStr, err := r.Service.SetAvatar(file, userId)
	if err != nil {
		log.Printf("could not set avatar: %v", err)
		c.AbortWithStatus(http.StatusInternalServerError)
		return
	}

	c.String(http.StatusOK, urlStr)
}

func (r *Router) updateCardImage(c *gin.Context) {
	fh, err := c.FormFile("image")
	if err != nil {
		log.Printf("could not retrieve form file: %v", err)
		c.AbortWithStatusJSON(http.StatusBadRequest, gin.H{"error": "could not retrieve form file"})
		return
	}

	file, err := fh.Open()
	if err != nil {
		log.Printf("could not open file: %v", err)
		c.AbortWithStatusJSON(http.StatusBadRequest, gin.H{"error": "could not open file"})
		return
	}

	userId, ok := c.MustGet("user_id").(int64)
	if !ok {
		log.Printf("could not retrieve user")
		c.AbortWithStatus(http.StatusBadRequest)
		return
	}

	cardId, err := strconv.ParseInt(c.Param("id"), 10, 64)
	if err != nil {
		log.Printf("could not parse cardId as int64: %v", err)
		c.AbortWithStatus(http.StatusBadRequest)
		return
	}

	urlStr, err := r.Service.SetCardImage(file, userId, cardId)
	if err != nil {
		log.Printf("could not set image: %v", err)
		c.AbortWithStatus(http.StatusInternalServerError)
		return
	}

	c.String(http.StatusOK, urlStr)
}

func (r *Router) deleteAvatar(c *gin.Context) {

	userId, ok := c.MustGet("user_id").(int64)
	if !ok {
		log.Printf("could not retrieve user")
		c.AbortWithStatus(http.StatusInternalServerError)
		return
	}

	err := r.Service.DeleteAvatar(userId)
	if err != nil {
		log.Printf("could not delete avatar: %v", err)
		c.AbortWithStatus(http.StatusInternalServerError)
		return
	}

	c.Status(http.StatusOK)
}
