// Package handler contains the HTTP routes, handlers and helpers of the API.
package handler

import (
	"github.com/oschwald/maxminddb-golang"
	"shortener/internal/repository"
)

// Handler holds the repositories and settings shared by all HTTP handlers.
type Handler struct {
	geo        *maxminddb.Reader
	trustProxy bool
	repos      repository.Repositories
	secret     []byte
	secure     bool
	limits     limiter
	noLimits   bool
}

// New builds a Handler from its repositories and settings.
func New(repos repository.Repositories, secret []byte, secure bool) *Handler {
	return &Handler{repos: repos, secret: secret, secure: secure}
}

// DisableLimits turns off the login and sign-up limits, for development only.
func (h *Handler) DisableLimits() {
	h.noLimits = true
}
