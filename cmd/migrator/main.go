package main

import (
	"log"

	"shortener/internal/config"
	"shortener/internal/db"
)

func main() {
	cfg, err := config.Load()
	if err != nil {
		log.Fatal(err)
	}
	if err := db.Migrate(cfg.DatabaseURL); err != nil {
		log.Fatal(err)
	}
	log.Println("Database schema is up to date.")
}
