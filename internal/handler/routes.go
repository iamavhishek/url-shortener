package handler

import "net/http"

// Routes registers every URL the server answers.
func (h *Handler) Routes() http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("POST /api/register", h.register)
	mux.HandleFunc("POST /api/login", h.login)
	mux.HandleFunc("POST /api/refresh", h.refresh)
	mux.HandleFunc("POST /api/logout", h.logout)
	mux.HandleFunc("POST /api/links", h.createLink)
	mux.HandleFunc("GET /api/links", h.listLinks)
	mux.HandleFunc("GET /api/analytics", h.analytics)
	mux.HandleFunc("DELETE /api/links/{code}", h.deleteLink)
	mux.HandleFunc("GET /s/{code}", h.redirect)
	mux.Handle("GET /", http.FileServer(http.Dir("web/dist")))
	// Block cross-site writes, including requests that carry a refresh cookie.
	return http.NewCrossOriginProtection().Handler(mux)
}
