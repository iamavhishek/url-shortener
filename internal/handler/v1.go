package handler

import (
	"net/http"

	"shortener/internal/model"
)

type apiLink struct {
	model.Link
	ShortURL string `json:"shortUrl"`
}

func (h *Handler) withShortURL(r *http.Request, item model.Link) apiLink {
	return apiLink{Link: item, ShortURL: h.shortURL(r, item.Code)}
}

func (h *Handler) shortURL(r *http.Request, code string) string {
	base := h.publicURL
	if base == "" {
		scheme := "http"
		if r.TLS != nil || h.secure {
			scheme = "https"
		}
		base = scheme + "://" + r.Host
	}
	// A link whose code is reserved may exist from before; the old path still works.
	if reserved(code) {
		return base + "/s/" + code
	}
	return base + "/" + code
}

func (h *Handler) v1CreateLink(w http.ResponseWriter, r *http.Request) {
	id, ok := h.keyFor(w, r, model.Access.CanCreate, "create links")
	if !ok {
		return
	}
	item, ok := h.createLinkFor(w, r, &id)
	if !ok {
		return
	}
	respond(w, 201, h.withShortURL(r, item))
}

func (h *Handler) v1ListLinks(w http.ResponseWriter, r *http.Request) {
	id, ok := h.keyFor(w, r, model.Access.CanRead, "read links")
	if !ok {
		return
	}
	items, ok := h.listLinksFor(w, r, id)
	if !ok {
		return
	}
	links := make([]apiLink, 0, len(items))
	for _, item := range items {
		links = append(links, h.withShortURL(r, item))
	}
	respond(w, 200, map[string][]apiLink{"links": links})
}

func (h *Handler) v1GetLink(w http.ResponseWriter, r *http.Request) {
	id, ok := h.keyFor(w, r, model.Access.CanRead, "read links")
	if !ok {
		return
	}
	item, ok := h.getLinkFor(w, r, id)
	if !ok {
		return
	}
	respond(w, 200, h.withShortURL(r, item))
}

func (h *Handler) v1DeleteLink(w http.ResponseWriter, r *http.Request) {
	id, ok := h.keyFor(w, r, model.Access.CanDelete, "delete links")
	if !ok {
		return
	}
	if !h.deleteLinkFor(w, r, id) {
		return
	}
	w.WriteHeader(204)
}

func (h *Handler) v1Analytics(w http.ResponseWriter, r *http.Request) {
	id, ok := h.keyFor(w, r, model.Access.CanRead, "read links")
	if !ok {
		return
	}
	h.analyticsFor(w, r, id)
}
