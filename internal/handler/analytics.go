package handler

import (
	"context"
	"net/http"

	"shortener/internal/model"
	"shortener/internal/repository"
)

func (h *Handler) analytics(w http.ResponseWriter, r *http.Request) {
	id, ok := h.userID(w, r)
	if !ok {
		return
	}
	h.analyticsFor(w, r, id)
}

// analyticsFor writes the report for a known owner, shared by /api and /api/v1.
func (h *Handler) analyticsFor(w http.ResponseWriter, r *http.Request, id int64) {
	query := r.URL.Query()
	report, err := h.report(r.Context(), id, query.Get("code"), query.Get("days"), query.Get("excludeBots") == "true")
	if err != nil {
		fail(w, err)
		return
	}
	respond(w, 200, report)
}

// report validates the filters and loads the report. A bad filter is a refusal.
func (h *Handler) report(ctx context.Context, id int64, code, period string, excludeBots bool) (model.Analytics, error) {
	var days int
	switch period {
	case "7":
		days = 7
	case "", "30":
		days = 30
	case "90":
		days = 90
	case "all":
		days = repository.AllTime
	default:
		return model.Analytics{}, refusal{400, "Choose 7, 30, 90 or all for days."}
	}
	if code != "" && !validAlias.MatchString(code) {
		return model.Analytics{}, refusal{400, "Invalid link code."}
	}
	report, err := h.repos.Links.Analytics(ctx, id, code, days, excludeBots)
	return report, missing(err)
}
