package handler

import (
	"context"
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
	var guest attempt
	if owner == nil {
		var ok bool
		if guest, ok = h.guestAllowed(w, r); !ok {
			return
		}
	}
	item, ok := h.createLinkFor(w, r, owner)
	if !ok {
		if owner == nil {
			h.limits.undo(guest)
		}
		return
	}
	respond(w, 201, item)
}

// createLinkFor reads the request body and creates a link for a known owner.
func (h *Handler) createLinkFor(w http.ResponseWriter, r *http.Request, owner *int64) (model.Link, bool) {
	var input struct{ URL, Alias string }
	if !readBody(w, r, &input) {
		return model.Link{}, false
	}
	item, err := h.newLink(r.Context(), input.URL, input.Alias, owner)
	if err != nil {
		fail(w, err)
		return model.Link{}, false
	}
	return item, true
}

// newLink validates and creates a link. A bad input is a refusal.
func (h *Handler) newLink(ctx context.Context, destination, alias string, owner *int64) (model.Link, error) {
	destination = strings.TrimSpace(destination)
	if !validURL(destination) {
		return model.Link{}, refusal{400, "Enter a valid http:// or https:// URL."}
	}
	if alias != "" && !validAlias.MatchString(alias) {
		return model.Link{}, refusal{400, "Use 3–40 letters, digits, hyphens or underscores."}
	}
	if alias != "" && reserved(alias) {
		return model.Link{}, refusal{409, "That alias is taken. Try another one."}
	}
	for attempt := 0; attempt < 3; attempt++ {
		code := alias
		if code == "" {
			code = randomString(6)
			if reserved(code) {
				continue
			}
		}
		item, err := h.repos.Links.Create(ctx, code, destination, owner)
		if !errors.Is(err, repository.ErrConflict) {
			return item, err
		}
		if alias != "" {
			return model.Link{}, refusal{409, "That alias is taken. Try another one."}
		}
	}
	return model.Link{}, refusal{503, "Please try again."}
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
		notice(w, 404, "This link doesn’t exist", "Check the address for typing mistakes. The person who shared it may also have deleted it.")
		return
	}
	if errors.Is(err, repository.ErrBlocked) {
		notice(w, 410, "This link was blocked", "It was reported as harmful, so Snip no longer opens it.")
		return
	}
	if err != nil {
		serverError(w, err)
		return
	}
	w.Header().Set("Cache-Control", "no-store")
	// Keep the referrer of the page the link was clicked on for the destination.
	w.Header().Del("Referrer-Policy")
	http.Redirect(w, r, destination, http.StatusFound)
}

func (h *Handler) listLinks(w http.ResponseWriter, r *http.Request) {
	id, ok := h.userID(w, r)
	if !ok {
		return
	}
	items, ok := h.listLinksFor(w, r, id)
	if !ok {
		return
	}
	respond(w, 200, items)
}

func (h *Handler) listLinksFor(w http.ResponseWriter, r *http.Request, owner int64) ([]model.Link, bool) {
	items, err := h.repos.Links.ListByUser(r.Context(), owner)
	if err != nil {
		serverError(w, err)
		return nil, false
	}
	return items, true
}

func (h *Handler) deleteLink(w http.ResponseWriter, r *http.Request) {
	id, ok := h.userID(w, r)
	if !ok {
		return
	}
	if !h.deleteLinkFor(w, r, id) {
		return
	}
	w.WriteHeader(204)
}

func (h *Handler) deleteLinkFor(w http.ResponseWriter, r *http.Request, owner int64) bool {
	if err := deleteError(h.repos.Links.Delete(r.Context(), r.PathValue("code"), owner)); err != nil {
		fail(w, err)
		return false
	}
	return true
}

func (h *Handler) getLinkFor(w http.ResponseWriter, r *http.Request, owner int64) (model.Link, bool) {
	item, err := h.repos.Links.Get(r.Context(), r.PathValue("code"), owner)
	if err := missing(err); err != nil {
		fail(w, err)
		return model.Link{}, false
	}
	return item, true
}

// missing turns "no such row" into an answer. Another account's link looks the same.
func missing(err error) error {
	if errors.Is(err, repository.ErrNotFound) {
		return refusal{404, "Link not found."}
	}
	return err
}

// deleteError explains why a link could not be deleted.
func deleteError(err error) error {
	if errors.Is(err, repository.ErrBlocked) {
		return refusal{403, "This link was blocked and can’t be deleted."}
	}
	return missing(err)
}
