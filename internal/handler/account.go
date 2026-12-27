package handler

import (
	"errors"
	"net/http"

	"shortener/internal/model"
	"shortener/internal/repository"
)

// These routes back the Settings page.

// confirmed checks the password of a signed-in person before a sensitive
// change. A wrong one is 400: a 401 means the session ended.
func (h *Handler) confirmed(w http.ResponseWriter, r *http.Request, email, hash, password string) bool {
	address, account := h.byAddress(r), h.byAccount(r, email)
	if !h.allowed(w, address, account) {
		return false
	}
	if !checkPassword(hash, password) {
		problem(w, 400, "That isn’t your current password.")
		return false
	}
	h.limits.undo(address)
	h.limits.clear(account)
	return true
}

func (h *Handler) signedInUser(w http.ResponseWriter, r *http.Request) (model.User, string, bool) {
	id, ok := h.userID(w, r)
	if !ok {
		return model.User{}, "", false
	}
	user, hash, err := h.repos.Users.ByID(r.Context(), id)
	if errors.Is(err, repository.ErrNotFound) {
		problem(w, 401, "Please sign in again.")
		return model.User{}, "", false
	}
	if err != nil {
		serverError(w, err)
		return model.User{}, "", false
	}
	return user, hash, true
}

func (h *Handler) updateProfile(w http.ResponseWriter, r *http.Request) {
	user, hash, ok := h.signedInUser(w, r)
	if !ok {
		return
	}
	var form struct {
		person
		Email    string
		Password string // needed only for a new email
	}
	if !readBody(w, r, &form) || !form.person.check(w) {
		return
	}
	email, ok := cleanEmail(w, form.Email)
	if !ok {
		return
	}
	// The email is what logs someone in, so an unlocked screen isn't enough.
	if email != user.Email && !h.confirmed(w, r, user.Email, hash, form.Password) {
		return
	}
	user.Email, user.FirstName, user.LastName, user.Phone = email, form.FirstName, form.LastName, form.Phone
	user, err := h.repos.Users.UpdateProfile(r.Context(), user)
	if errors.Is(err, repository.ErrConflict) {
		problem(w, 409, "Another account uses that email.")
		return
	}
	if err != nil {
		serverError(w, err)
		return
	}
	respond(w, 200, user)
}

func (h *Handler) changePassword(w http.ResponseWriter, r *http.Request) {
	user, hash, ok := h.signedInUser(w, r)
	if !ok {
		return
	}
	var form struct{ Current, Password string }
	if !readBody(w, r, &form) || !validPassword(w, form.Password) {
		return
	}
	if !h.confirmed(w, r, user.Email, hash, form.Current) {
		return
	}
	keep := []byte{}
	if cookie, err := r.Cookie("refresh"); err == nil {
		keep = tokenHash(cookie.Value)
	}
	if err := h.repos.Users.ChangePassword(r.Context(), user.ID, hashPassword(form.Password), keep); err != nil {
		serverError(w, err)
		return
	}
	w.WriteHeader(204)
}

func (h *Handler) setEnabled(w http.ResponseWriter, r *http.Request) {
	id, ok := h.userID(w, r)
	if !ok {
		return
	}
	var form struct{ API, MCP *bool }
	if !readBody(w, r, &form) {
		return
	}
	user, err := h.repos.Users.SetEnabled(r.Context(), id, form.API, form.MCP)
	if errors.Is(err, repository.ErrNotFound) {
		problem(w, 401, "Please sign in again.")
		return
	}
	if err != nil {
		serverError(w, err)
		return
	}
	respond(w, 200, user)
}
