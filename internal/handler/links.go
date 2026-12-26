package handler

import (
	"errors"
	"net/http"
	"net/url"
	"regexp"
	"strings"

	"shortener/internal/model"
	"shortener/internal/repository"
)

var validAlias = regexp.MustCompile("^[A-Za-z0-9_-]{3,40}$")

func validURL(raw string) bool {
	u, err := url.Parse(raw)
	return err == nil && len(raw) <= 4096 && (u.Scheme == "https" || u.Scheme == "http") && u.Hostname() != "" && u.User == nil && !strings.Contains(raw, "\\")
}

func (h *Handler) createLink(w http.ResponseWriter, r *http.Request) {
	// A nil owner means a guest created the link.
	var owner *int64
	if r.Header.Get("Authorization") != "" {
		id, ok := h.userID(w, r)
		if !ok {
			return
		}
		owner = &id
	}
	var input struct{ URL, Alias string }
	if !readBody(w, r, &input) {
		return
	}
	input.URL = strings.TrimSpace(input.URL)
	if !validURL(input.URL) {
		problem(w, 400, "Enter a valid http:// or https:// URL.")
		return
	}
	if input.Alias != "" && !validAlias.MatchString(input.Alias) {
		problem(w, 400, "Use 3–40 letters, digits, hyphens or underscores.")
		return
	}

	for attempt := 0; attempt < 3; attempt++ {
		code := input.Alias
		if code == "" {
			code = randomString(6)
		}
		item, err := h.repos.Links.Create(r.Context(), code, input.URL, owner)
		if errors.Is(err, repository.ErrConflict) {
			if input.Alias == "" {
				continue
			}
			problem(w, 409, "That alias is taken. Try another one.")
			return
		}
		if err != nil {
			serverError(w, err)
			return
		}
		respond(w, 201, item)
		return
	}
	problem(w, 503, "Please try again.")
}

func (h *Handler) redirect(w http.ResponseWriter, r *http.Request) {
	var event *model.Click
	if r.Method != "HEAD" {
		c := describeClick(r)
		c.Location = h.location(r)
		event = &c
	}
	destination, err := h.repos.Links.Destination(r.Context(), r.PathValue("code"), event)
	if errors.Is(err, repository.ErrNotFound) {
		http.NotFound(w, r)
		return
	}
	if err != nil {
		serverError(w, err)
		return
	}
	w.Header().Set("Cache-Control", "no-store")
	http.Redirect(w, r, destination, http.StatusFound)
}

func (h *Handler) listLinks(w http.ResponseWriter, r *http.Request) {
	id, ok := h.userID(w, r)
	if !ok {
		return
	}
	items, err := h.repos.Links.ListByUser(r.Context(), id)
	if err != nil {
		serverError(w, err)
		return
	}
	respond(w, 200, items)
}

func (h *Handler) deleteLink(w http.ResponseWriter, r *http.Request) {
	id, ok := h.userID(w, r)
	if !ok {
		return
	}
	err := h.repos.Links.Delete(r.Context(), r.PathValue("code"), id)
	if errors.Is(err, repository.ErrNotFound) {
		problem(w, 404, "Link not found.")
		return
	}
	if err != nil {
		serverError(w, err)
		return
	}
	w.WriteHeader(204)
}
