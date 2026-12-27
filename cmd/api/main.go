package main

import (
	"context"
	"errors"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/oschwald/maxminddb-golang"
	"shortener/internal/config"
	"shortener/internal/db"
	"shortener/internal/handler"
	"shortener/internal/mail"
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
	h.UsePublicURL(cfg.PublicURL)
	geo, err := maxminddb.Open("data/country.mmdb")
	if err == nil {
		defer geo.Close()
	} else if os.IsNotExist(err) {
		log.Println("Location lookup is off; run ./scripts/geo.sh to enable it")
	} else {
		log.Printf("Location lookup unavailable: %v", err)
	}
	// Login limits need the proxy setting even without location data.
	h.UseLocation(geo, cfg.TrustedProxies)
	var sender mail.Sender
	switch {
	case cfg.SMTPHost != "":
		sender = &mail.SMTP{Host: cfg.SMTPHost, Port: cfg.SMTPPort, User: cfg.SMTPUser,
			Password: cfg.SMTPPassword, From: cfg.MailFrom}
	case cfg.Dev:
		sender = mail.Log{}
	default:
		log.Println("Password reset is off: set SMTP_HOST to send emails")
	}
	if sender != nil {
		base := cfg.PublicURL
		if base == "" {
			base = "http://" + cfg.ListenAddr
		}
		h.UseMail(sender, base)
	}
	if cfg.Dev {
		h.DisableLimits()
		log.Println("ENV=dev: all limits are off")
	}
	server := http.Server{
		Addr:              cfg.ListenAddr,
		Handler:           h.Routes(),
		ReadHeaderTimeout: 5 * time.Second,
		ReadTimeout:       10 * time.Second,
		WriteTimeout:      15 * time.Second,
		IdleTimeout:       60 * time.Second,
		MaxHeaderBytes:    64 << 10,
	}
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()
	errc := make(chan error, 1)
	go func() { errc <- server.ListenAndServe() }()
	log.Printf("Snip is running at http://%s", cfg.ListenAddr)
	select {
	case <-ctx.Done():
		stop()
		shutdown, cancel := context.WithTimeout(context.Background(), 10*time.Second)
		defer cancel()
		if err := server.Shutdown(shutdown); err != nil {
			log.Printf("Shutdown: %v", err)
		}
		h.Wait()
	case err := <-errc:
		if err != nil && !errors.Is(err, http.ErrServerClosed) {
			log.Fatal(err)
		}
	}
}
