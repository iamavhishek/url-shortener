package handler

import (
	"errors"
	"net/http"
	"strconv"
	"strings"
	"unicode/utf8"

	"shortener/internal/model"
	"shortener/internal/repository"
)

type newAPIKey struct {
	model.APIKey
	Key string `json:"key"`
}

func (h *Handler) createKey(w http.ResponseWriter, r *http.Request) {
	id, ok := h.userID(w, r)
	if !ok {
		return
	}
	var input struct {
		Name   string
		Kind   model.KeyKind
		Access model.Access
	}
	if !readBody(w, r, &input) {
		return
	}
	name := strings.TrimSpace(input.Name)
	if count := utf8.RuneCountInString(name); count < 1 || count > 60 {
		problem(w, 400, "Name the key with 1–60 characters.")
		return
	}
	if input.Kind == "" {
		input.Kind = model.KeyAPI // clients from before keys had a kind
	}
	if !input.Kind.Valid() {
		problem(w, 400, "Choose api or mcp for kind.")
		return
	}
	if input.Access == "" {
		input.Access = model.AccessFull // clients from before keys had an access
	}
	if !input.Access.Valid() {
		problem(w, 400, "Choose read, create, read_create or full for access.")
		return
	}
	// The start shows in the list, and tells people what a key they find is for.
	start := "snip_"
	if input.Kind == model.KeyMCP {
		start = "snip_mcp_"
	}
	key := start + randomString(32)
	item, err := h.repos.Keys.Create(r.Context(), id, input.Kind, name, key[:len(start)+7], input.Access, tokenHash(key))
	if errors.Is(err, repository.ErrLimit) {
		problem(w, 409, "You can have up to 10 keys. Delete one first.")
		return
	}
	if err != nil {
		serverError(w, err)
		return
	}
	respond(w, 201, newAPIKey{APIKey: item, Key: key})
}

func (h *Handler) listKeys(w http.ResponseWriter, r *http.Request) {
	id, ok := h.userID(w, r)
	if !ok {
		return
	}
	items, err := h.repos.Keys.ListByUser(r.Context(), id)
	if err != nil {
		serverError(w, err)
		return
	}
	respond(w, 200, items)
}

func (h *Handler) deleteKey(w http.ResponseWriter, r *http.Request) {
	id, ok := h.userID(w, r)
	if !ok {
		return
	}
	keyID, err := strconv.ParseInt(r.PathValue("id"), 10, 64)
	if err != nil {
		problem(w, 404, "Key not found.")
		return
	}
	err = h.repos.Keys.Delete(r.Context(), keyID, id)
	if errors.Is(err, repository.ErrNotFound) {
		problem(w, 404, "Key not found.")
		return
	}
	if err != nil {
		serverError(w, err)
		return
	}
	w.WriteHeader(204)
}

// apiKeyUser resolves the bearer API key to its owner and counts the request.
// JWTs are rejected.
func (h *Handler) apiKeyUser(w http.ResponseWriter, r *http.Request) (model.KeyOwner, bool) {
	raw, ok := strings.CutPrefix(r.Header.Get("Authorization"), "Bearer ")
	if !ok || !strings.HasPrefix(raw, "snip_") {
		problem(w, 401, "Use a valid API key.")
		return model.KeyOwner{}, false
	}
	owner, err := h.repos.Keys.Owner(r.Context(), tokenHash(raw))
	if errors.Is(err, repository.ErrNotFound) {
		problem(w, 401, "Use a valid API key.")
		return model.KeyOwner{}, false
	}
	if err != nil {
		serverError(w, err)
		return model.KeyOwner{}, false
	}
	if !h.permit(w, "requests", byRequest(owner.UserID)) {
		return model.KeyOwner{}, false
	}
	return owner, true
}

// keyFor also checks that it is an API key, the API is on and the key may do what the route does.
func (h *Handler) keyFor(w http.ResponseWriter, r *http.Request, can func(model.Access) bool, action string) (int64, bool) {
	owner, ok := h.apiKeyUser(w, r)
	if !ok {
		return 0, false
	}
	if owner.Kind != model.KeyAPI {
		problem(w, 403, "This key is for AI assistants. Create an API key to use the API.")
		return 0, false
	}
	if !owner.APIEnabled {
		problem(w, 403, "The API is turned off for this account. Turn it on in Settings.")
		return 0, false
	}
	if !can(owner.Access) {
		problem(w, 403, "This API key can’t "+action+". Create one with more access.")
		return 0, false
	}
	return owner.UserID, true
}
