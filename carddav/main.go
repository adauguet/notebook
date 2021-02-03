package main

import (
	"log"

	"github.com/adauguet/notebook-carddav/carddav"
	"github.com/adauguet/notebook-carddav/config"
	postgres "github.com/adauguet/notebook-carddav/implementation/database.postgres"
	"github.com/adauguet/notebook-carddav/store"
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

	h := carddav.Handler{
		Backend: store.New(db),
	}

	h.Run()
}
