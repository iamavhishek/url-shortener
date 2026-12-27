// Package handler contains the HTTP routes, handlers and helpers of the API.
package handler

import (
	"net/netip"
	"strings"
	"sync"

	"github.com/oschwald/maxminddb-golang"
	"shortener/internal/mail"
	"shortener/internal/repository"
)

// Handler holds the repositories and settings shared by all HTTP handlers.
type Handler struct {
	geo       *maxminddb.Reader
	trusted   []netip.Prefix
	repos     repository.Repositories
	secret    []byte
	secure    bool
	publicURL string
	limits    limiter
	noLimits  bool
	sender    mail.Sender
	mailBase  string
	mailSlots chan struct{}
	jobs      sync.WaitGroup
}

// New builds a Handler from its repositories and settings.
func New(repos repository.Repositories, secret []byte, secure bool) *Handler {
	return &Handler{repos: repos, secret: secret, secure: secure, mailSlots: make(chan struct{}, 4)}
}

// UsePublicURL sets the base used in short links, such as https://snip.example.com.
func (h *Handler) UsePublicURL(base string) {
	h.publicURL = strings.TrimRight(base, "/")
}

// UseMail sets the sender for password reset emails and the site address used
// in their links. The address must not come from a request's Host header.
func (h *Handler) UseMail(sender mail.Sender, baseURL string) {
	h.sender = sender
	h.mailBase = strings.TrimRight(baseURL, "/")
	if h.mailSlots == nil {
		h.mailSlots = make(chan struct{}, 4)
	}
}

// Wait blocks until background password reset work has finished.
func (h *Handler) Wait() {
	h.jobs.Wait()
}

// DisableLimits turns off the login, sign-up, guest and report limits, for development only.
func (h *Handler) DisableLimits() {
	h.noLimits = true
}
