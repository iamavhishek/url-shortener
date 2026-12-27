package main

import (
	"github.com/oschwald/maxminddb-golang"
	"log"
	"net/http"
	"os"
	"time"

	"shortener/internal/config"
	"shortener/internal/db"
	"shortener/internal/handler"
	"shortener/internal/repository"
)

func main() {
	cfg, err := config.Load()
	if err != nil {
		log.Fatal(err)
	}
	secret := cfg.JWTSecret
	if len(secret) < 32 {
		log.Fatal("Set JWT_SECRET to at least 32 random bytes in .env")
	}
	pool, err := db.Open(cfg.DatabaseURL)
	if err != nil {
		log.Fatal(err)
	}
	defer pool.Close()
	h := handler.New(repository.New(pool), []byte(secret), cfg.SecureCookies)
	geo, err := maxminddb.Open("data/country.mmdb")
	if err == nil {
		defer geo.Close()
	} else if os.IsNotExist(err) {
		log.Println("Location lookup is off; run ./scripts/geo.sh to enable it")
	} else {
		log.Printf("Location lookup unavailable: %v", err)
	}
	// Login limits need the proxy setting even without location data.
	h.UseLocation(geo, cfg.TrustProxy)
	if cfg.Dev {
		h.DisableLimits()
		log.Println("ENV=dev: login and sign-up limits are off")
	}
	server := http.Server{
		Addr:         "127.0.0.1:8080",
		Handler:      h.Routes(),
		ReadTimeout:  10 * time.Second,
		WriteTimeout: 15 * time.Second,
		IdleTimeout:  60 * time.Second,
	}
	log.Println("Snip is running at http://127.0.0.1:8080")
	log.Fatal(server.ListenAndServe())
}
