package config

import (
	"fmt"
	"io/ioutil"

	gcs "github.com/adauguet/notebook-carddav/implementation/avatars.gcs"
	backend "github.com/adauguet/notebook-carddav/implementation/carddav.backend"
	postgres "github.com/adauguet/notebook-carddav/implementation/database.postgres"
	"gopkg.in/yaml.v2"
)

// Config holds the app configuation
type Config struct {
	Port         int             `yaml:"port"`
	AllowOrigins []string        `yaml:"allow_origins"`
	Postgres     postgres.Config `yaml:"postgres"`
	AddressBook  backend.Config  `yaml:"address_book"`
	GCS          gcs.Config      `yaml:"gcs"`
}

// ReadConfigYAML parses the configuration file
func ReadConfigYAML(fileName string) (Config, error) {
	yamlFile, err := ioutil.ReadFile(fileName)
	if err != nil {
		return Config{}, fmt.Errorf("could not read conf  file: %v", err)
	}
	var config Config
	err = yaml.Unmarshal(yamlFile, &config)
	if err != nil {
		return Config{}, fmt.Errorf("could not unmarshal YAML file %s to config: %v", yamlFile, err)
	}
	return config, nil
}
