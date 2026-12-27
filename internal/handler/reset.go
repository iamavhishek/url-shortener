package handler

import (
	"context"
	"errors"
	"log"
	"net/http"
	"time"

	"shortener/internal/mail"
	"shortener/internal/repository"
)

const (
	resetEmailLimit   = 3  // reset emails one email address may request per hour
	resetAddressLimit = 10 // reset requests one address may make per hour
	resetTimeout      = 30 * time.Second
)

func resetEmailAttempt(email string) attempt {
	return attempt{"reset email " + email, resetEmailLimit, time.Hour}
}

func (h *Handler) byReset(r *http.Request) attempt {
	return attempt{"reset address " + addressKey(h.clientIP(r)), resetAddressLimit, time.Hour}
}

// forgotPassword always answers 204 so the response does not show whether the account exists.
func (h *Handler) forgotPassword(w http.ResponseWriter, r *http.Request) {
	var input struct{ Email string }
	if !readBody(w, r, &input) {
		return
	}
	email, ok := cleanEmail(w, input.Email)
	if !ok {
		return
	}
	if h.sender == nil {
		problem(w, 503, "Password reset by email isn’t set up on this server.")
		return
	}
	if !h.permit(w, "reset emails", h.byReset(r), resetEmailAttempt(email)) {
		return
	}
	w.WriteHeader(204)
	// The lookup, token and email happen after the answer, so its timing is the same either way.
	h.jobs.Add(1)
	go func() {
		defer h.jobs.Done()
		// A small semaphore bounds how many emails and database work run at once.
		h.mailSlots <- struct{}{}
		defer func() { <-h.mailSlots }()
		h.sendReset(email)
	}()
}

// sendReset emails a reset link for a known account. Errors never include the email or token.
func (h *Handler) sendReset(email string) {
	ctx, cancel := context.WithTimeout(context.Background(), resetTimeout)
	defer cancel()
	user, err := h.repos.Users.ByEmail(ctx, email)
	if errors.Is(err, repository.ErrNotFound) {
		return
	}
	if err != nil {
		log.Printf("password reset lookup failed: %v", err)
		return
	}
	raw := randomString(32)
	if err := h.repos.Resets.Create(ctx, user.ID, tokenHash(raw)); err != nil {
		log.Printf("password reset token failed: %v", err)
		return
	}
	link := h.mailBase + "/reset#token=" + raw
	name := user.FirstName
	if name == "" {
		name = "there"
	}
	text := "Hello " + name + ",\n\n" +
		"Someone asked for a new password for your Snip account. Open this link to choose one:\n\n" +
		link + "\n\n" +
		"It works once, for one hour.\n\n" +
		"If this wasn't you, ignore this email. Your password stays the same.\n\n" +
		"Snip\n"
	if err := h.sender.Send(ctx, mail.Message{To: user.Email, Subject: "Choose a new Snip password", Text: text}); err != nil {
		log.Printf("password reset email failed: %v", err)
	}
}

// resetPassword uses a reset token once and signs nobody in.
func (h *Handler) resetPassword(w http.ResponseWriter, r *http.Request) {
	var form struct{ Token, Password string }
	if !readBody(w, r, &form) {
		return
	}
	// A weak password must not use up the token.
	if !validPassword(w, form.Password) {
		return
	}
	address := h.byAddress(r)
	if !h.allowed(w, address) {
		return
	}
	hash := hashPassword(form.Password)
	if err := h.repos.Resets.Consume(r.Context(), tokenHash(form.Token), hash); err != nil {
		if errors.Is(err, repository.ErrNotFound) {
			problem(w, 400, "This link no longer works. Ask for a new one.")
			return
		}
		h.limits.undo(address)
		serverError(w, err)
		return
	}
	h.limits.undo(address)
	h.setCookie(w, "", -1)
	w.WriteHeader(204)
}
