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

	"shortener/internal/repository"

	"github.com/golang-jwt/jwt/v5"
	"golang.org/x/crypto/bcrypt"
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
	c.Email = strings.ToLower(strings.TrimSpace(c.Email))
	addr, err := mail.ParseAddress(c.Email)
	if err != nil || addr.Address != c.Email || len(c.Email) > 254 {
		problem(w, 400, "Enter a valid email address.")
		return c, false
	}
	if len(c.Password) < 8 || len(c.Password) > 72 {
		problem(w, 400, "Use a password between 8 and 72 bytes.")
		return c, false
	}
	return c, true
}

func (h *Handler) register(w http.ResponseWriter, r *http.Request) {
	c, ok := readCredentials(w, r)
	if !ok {
		return
	}
	hash, err := bcrypt.GenerateFromPassword([]byte(c.Password), bcrypt.DefaultCost)
	if err != nil {
		serverError(w, err)
		return
	}
	id, err := h.repos.Users.Create(r.Context(), c.Email, string(hash))
	if errors.Is(err, repository.ErrConflict) {
		problem(w, 409, "Email already registered. Try signing in.")
		return
	}
	if err != nil {
		serverError(w, err)
		return
	}
	h.startSession(w, r, id, c.Email)
}

func (h *Handler) login(w http.ResponseWriter, r *http.Request) {
	c, ok := readCredentials(w, r)
	if !ok {
		return
	}
	id, hash, err := h.repos.Users.PasswordHash(r.Context(), c.Email)
	if err != nil && !errors.Is(err, repository.ErrNotFound) {
		serverError(w, err)
		return
	}
	if err != nil || bcrypt.CompareHashAndPassword([]byte(hash), []byte(c.Password)) != nil {
		problem(w, 401, "Incorrect email or password.")
		return
	}
	h.startSession(w, r, id, c.Email)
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

func (h *Handler) startSession(w http.ResponseWriter, r *http.Request, id int64, email string) {
	raw := randomString(32)
	if err := h.repos.Sessions.Create(r.Context(), tokenHash(raw), id); err != nil {
		serverError(w, err)
		return
	}
	h.sendTokens(w, id, email, raw)
}

// A single UPDATE replaces the old token. Two requests cannot reuse it.
func (h *Handler) refresh(w http.ResponseWriter, r *http.Request) {
	cookie, err := r.Cookie("refresh")
	if err != nil {
		problem(w, 401, "Please sign in.")
		return
	}
	raw := randomString(32)
	id, email, err := h.repos.Sessions.Rotate(r.Context(), tokenHash(cookie.Value), tokenHash(raw))
	if errors.Is(err, repository.ErrNotFound) {
		problem(w, 401, "Please sign in again.")
		return
	}
	if err != nil {
		serverError(w, err)
		return
	}
	h.sendTokens(w, id, email, raw)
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

func (h *Handler) sendTokens(w http.ResponseWriter, id int64, email, raw string) {
	data := claims{UserID: id}
	data.ExpiresAt = jwt.NewNumericDate(time.Now().Add(15 * time.Minute))
	token, err := jwt.NewWithClaims(jwt.SigningMethodHS256, data).SignedString(h.secret)
	if err != nil {
		serverError(w, err)
		return
	}
	h.setCookie(w, raw, 30*24*60*60)
	respond(w, 200, map[string]string{"accessToken": token, "email": email})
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
