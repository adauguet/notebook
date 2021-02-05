package main

import (
	"log"

	"github.com/adauguet/notebook-carddav/carddav"
	"github.com/adauguet/notebook-carddav/config"
	"github.com/adauguet/notebook-carddav/implementation/authrepo"
	backend "github.com/adauguet/notebook-carddav/implementation/carddav.backend"
	postgres "github.com/adauguet/notebook-carddav/implementation/database.postgres"
	"github.com/adauguet/notebook-carddav/router"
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

	log.Println(c.AddressBook)

	r := router.Router{
		AuthRepo: authrepo.New(db),
		CardDAV: carddav.Server{
			Backend: backend.New(db, c.AddressBook),
		},
	}

	r.Run(c.Port)
}
