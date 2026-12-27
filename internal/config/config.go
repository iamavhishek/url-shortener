// Package config reads settings shared by the API and migration commands.
package config

import (
	"errors"
	"os"

	"github.com/joho/godotenv"
)

type Config struct {
	Dev           bool
	TrustProxy    bool
	DatabaseURL   string
	JWTSecret     string
	SecureCookies bool
}

func Load() (Config, error) {
	// Local development uses .env. Environment variables also work on their own.
	if err := godotenv.Load(); err != nil && !os.IsNotExist(err) {
		return Config{}, err
	}
	// A missing ENV means prod, so forgetting it never turns protection off.
	env := os.Getenv("ENV")
	if env != "" && env != "prod" && env != "dev" {
		return Config{}, errors.New("set ENV to prod or dev")
	}
	cfg := Config{
		Dev:           env == "dev",
		TrustProxy:    os.Getenv("TRUST_LOCAL_PROXY") == "true",
		DatabaseURL:   os.Getenv("DATABASE_URL"),
		JWTSecret:     os.Getenv("JWT_SECRET"),
		SecureCookies: os.Getenv("COOKIE_SECURE") != "false",
	}
	if cfg.DatabaseURL == "" {
		return Config{}, errors.New("set DATABASE_URL in .env or the environment")
	}
	return cfg, nil
}
