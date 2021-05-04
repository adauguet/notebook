package main

import (
	"log"

	"github.com/adauguet/notebook-carddav/carddav"
	"github.com/adauguet/notebook-carddav/config"
	"github.com/adauguet/notebook-carddav/implementation/auth"
	gcs "github.com/adauguet/notebook-carddav/implementation/avatars.gcs"
	backend "github.com/adauguet/notebook-carddav/implementation/carddav.backend"
	postgres "github.com/adauguet/notebook-carddav/implementation/database.postgres"
	uuid "github.com/adauguet/notebook-carddav/implementation/namer.uuid"
	redis "github.com/adauguet/notebook-carddav/implementation/sessions.redis"
	"github.com/adauguet/notebook-carddav/router"
	"github.com/adauguet/notebook-carddav/service"
)

func main() {
	c, err := config.ReadConfigYAML("conf.yaml")
	if err != nil {
		log.Fatalf("could not read configuration YAML file: %v", err)
	}

	db, err := postgres.New(c.Postgres)
	if err != nil {
		log.Fatalf("could not create database: %v", err)
	}

	ar, err := gcs.New(c.GCS)
	if err != nil {
		log.Fatalf("could not create avatars repo: %v", err)
	}

	r := router.Router{
		AuthRepo: auth.New(db),
		CardDAV: carddav.Server{
			Backend: backend.New(db, c.AddressBook),
		},
		SessionRepo: redis.New(),
		Service: service.AvatarService{
			Database:   db,
			AvatarRepo: ar,
			Namer:      uuid.New(),
		},
	}

	r.Run(c.Port, c.AllowOrigins)
}
