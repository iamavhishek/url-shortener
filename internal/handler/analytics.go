package handler

import (
	"errors"
	"net/http"
	"strconv"

	"shortener/internal/repository"
)

func (h *Handler) analytics(w http.ResponseWriter, r *http.Request) {
	id, ok := h.userID(w, r)
	if !ok {
		return
	}

	query := r.URL.Query()
	days := 30
	if query.Get("days") != "" {
		days, _ = strconv.Atoi(query.Get("days"))
	}
	if days != 7 && days != 30 && days != 90 {
		problem(w, 400, "Choose 7, 30 or 90 days.")
		return
	}
	code := query.Get("code")
	if code != "" && !validAlias.MatchString(code) {
		problem(w, 400, "Invalid link code.")
		return
	}
	report, err := h.repos.Links.Analytics(r.Context(), id, code, days, query.Get("excludeBots") == "true")
	if errors.Is(err, repository.ErrNotFound) {
		problem(w, 404, "Link not found.")
		return
	}
	if err != nil {
		serverError(w, err)
		return
	}
	respond(w, 200, report)
}
