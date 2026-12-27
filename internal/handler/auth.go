package handler

import (
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"errors"
	"net/http"
	"net/mail"
	"strings"
	"time"

	"shortener/internal/model"
	"shortener/internal/repository"

	"github.com/golang-jwt/jwt/v5"
)

type credentials struct {
	Email    string
	Password string
}

func readCredentials(w http.ResponseWriter, r *http.Request) (credentials, bool) {
	var c credentials
	if !readBody(w, r, &c) {
		return c, false
	}
	ok := c.check(w)
	return c, ok
}

// check tidies the email, or answers 400 and returns false.
func (c *credentials) check(w http.ResponseWriter) bool {
	email, ok := cleanEmail(w, c.Email)
	if !ok {
		return false
	}
	c.Email = email
	return validPassword(w, c.Password)
}

func cleanEmail(w http.ResponseWriter, email string) (string, bool) {
	email = strings.ToLower(strings.TrimSpace(email))
	addr, err := mail.ParseAddress(email)
	if err != nil || addr.Address != email || len(email) > 254 {
		problem(w, 400, "Enter a valid email address.")
		return "", false
	}
	return email, true
}

func validPassword(w http.ResponseWriter, password string) bool {
	if len(password) < 8 || len(password) > 72 {
		problem(w, 400, "Use a password between 8 and 72 bytes.")
		return false
	}
	return true
}

func (h *Handler) register(w http.ResponseWriter, r *http.Request) {
	s, ok := readSignup(w, r)
	if !ok {
		return
	}
	address := h.byAddress(r)
	if !h.allowed(w, address) {
		return
	}
	user := model.User{Email: s.Email, FirstName: s.FirstName, LastName: s.LastName, Phone: s.Phone}
	user, err := h.repos.Users.Create(r.Context(), user, hashPassword(s.Password))
	if errors.Is(err, repository.ErrConflict) {
		problem(w, 409, "Email already registered. Try signing in.")
		return
	}
	if err != nil {
		h.limits.undo(address)
		serverError(w, err)
		return
	}
	h.startSession(w, r, user)
}

func (h *Handler) login(w http.ResponseWriter, r *http.Request) {
	c, ok := readCredentials(w, r)
	if !ok {
		return
	}
	address, account := h.byAddress(r), h.byAccount(r, c.Email)
	if !h.allowed(w, address, account) {
		return
	}
	user, hash, err := h.repos.Users.ForLogin(r.Context(), c.Email)
	if err != nil && !errors.Is(err, repository.ErrNotFound) {
		h.limits.undo(address, account)
		serverError(w, err)
		return
	}
	known := err == nil
	if !known {
		hash = unknownHash
	}
	if !checkPassword(hash, c.Password) || !known {
		problem(w, 401, "Incorrect email or password.")
		return
	}
	h.limits.undo(address)
	h.limits.clear(account)
	// Only a login has the password, so this is where an old hash is replaced.
	if isBcrypt(hash) {
		if err := h.repos.Users.ReplaceHash(r.Context(), user.ID, hash, hashPassword(c.Password)); err != nil {
			serverError(w, err)
			return
		}
	}
	h.startSession(w, r, user)
}

func randomString(size int) string {
	b := make([]byte, size)
	rand.Read(b)
	return base64.RawURLEncoding.EncodeToString(b)
}

func tokenHash(raw string) []byte {
	sum := sha256.Sum256([]byte(raw))
	return sum[:]
}

func (h *Handler) startSession(w http.ResponseWriter, r *http.Request, user model.User) {
	raw := randomString(32)
	if err := h.repos.Sessions.Create(r.Context(), tokenHash(raw), user.ID); err != nil {
		serverError(w, err)
		return
	}
	h.sendTokens(w, user, raw)
}

// A single UPDATE replaces the old token. Two requests cannot reuse it.
func (h *Handler) refresh(w http.ResponseWriter, r *http.Request) {
	cookie, err := r.Cookie("refresh")
	if err != nil {
		problem(w, 401, "Please sign in.")
		return
	}
	raw := randomString(32)
	user, err := h.repos.Sessions.Rotate(r.Context(), tokenHash(cookie.Value), tokenHash(raw))
	if errors.Is(err, repository.ErrNotFound) {
		problem(w, 401, "Please sign in again.")
		return
	}
	if err != nil {
		serverError(w, err)
		return
	}
	h.sendTokens(w, user, raw)
}

func (h *Handler) setCookie(w http.ResponseWriter, value string, age int) {
	http.SetCookie(w, &http.Cookie{Name: "refresh", Value: value, Path: "/api/", MaxAge: age,
		HttpOnly: true, Secure: h.secure, SameSite: http.SameSiteStrictMode})
}

func (h *Handler) logout(w http.ResponseWriter, r *http.Request) {
	if cookie, err := r.Cookie("refresh"); err == nil {
		if err := h.repos.Sessions.Delete(r.Context(), tokenHash(cookie.Value)); err != nil {
			serverError(w, err)
			return
		}
	}
	h.setCookie(w, "", -1)
	w.WriteHeader(204)
}

type claims struct {
	UserID int64
	jwt.RegisteredClaims
}

func (h *Handler) sendTokens(w http.ResponseWriter, user model.User, raw string) {
	data := claims{UserID: user.ID}
	data.ExpiresAt = jwt.NewNumericDate(time.Now().Add(15 * time.Minute))
	token, err := jwt.NewWithClaims(jwt.SigningMethodHS256, data).SignedString(h.secret)
	if err != nil {
		serverError(w, err)
		return
	}
	h.setCookie(w, raw, 30*24*60*60)
	respond(w, 200, struct {
		AccessToken string `json:"accessToken"`
		model.User
	}{token, user})
}

func (h *Handler) userID(w http.ResponseWriter, r *http.Request) (int64, bool) {
	raw, ok := strings.CutPrefix(r.Header.Get("Authorization"), "Bearer ")
	var data claims
	key := func(*jwt.Token) (any, error) { return h.secret, nil }
	if ok {
		token, err := jwt.ParseWithClaims(raw, &data, key, jwt.WithValidMethods([]string{"HS256"}), jwt.WithExpirationRequired())
		if err == nil && token.Valid && data.UserID > 0 {
			return data.UserID, true
		}
	}
	problem(w, 401, "Please sign in again.")
	return 0, false
}
