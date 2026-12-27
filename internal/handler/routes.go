package handler

import (
	"net/http"
	"strings"
)

// app serves the web app, which picks the page from the address.
func (h *Handler) app(w http.ResponseWriter, r *http.Request) {
	http.ServeFile(w, r, "web/dist/index.html")
}

// Routes registers every URL the server answers.
func (h *Handler) Routes() http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("POST /api/register", h.register)
	mux.HandleFunc("POST /api/login", h.login)
	mux.HandleFunc("POST /api/refresh", h.refresh)
	mux.HandleFunc("POST /api/logout", h.logout)
	mux.HandleFunc("PUT /api/account", h.updateProfile)
	mux.HandleFunc("PUT /api/account/password", h.changePassword)
	mux.HandleFunc("PUT /api/account/access", h.setEnabled)
	mux.HandleFunc("POST /api/links", h.createLink)
	mux.HandleFunc("GET /api/links", h.listLinks)
	mux.HandleFunc("GET /api/analytics", h.analytics)
	mux.HandleFunc("DELETE /api/links/{code}", h.deleteLink)
	mux.HandleFunc("POST /api/keys", h.createKey)
	mux.HandleFunc("GET /api/keys", h.listKeys)
	mux.HandleFunc("DELETE /api/keys/{id}", h.deleteKey)
	mux.HandleFunc("POST /api/v1/links", h.v1CreateLink)
	mux.HandleFunc("GET /api/v1/links", h.v1ListLinks)
	mux.HandleFunc("GET /api/v1/links/{code}", h.v1GetLink)
	mux.HandleFunc("DELETE /api/v1/links/{code}", h.v1DeleteLink)
	mux.HandleFunc("GET /api/v1/analytics", h.v1Analytics)
	mux.HandleFunc("GET /api/v1/openapi.json", h.openAPI)
	tools := h.mcp()
	for _, method := range []string{"POST", "GET", "DELETE"} {
		mux.HandleFunc(method+" /mcp", tools)
	}
	mux.HandleFunc("GET /s/{code}", h.redirect)
	for _, path := range []string{"/dashboard", "/dashboard/", "/login", "/signup"} {
		mux.HandleFunc("GET "+path, h.app)
	}
	mux.Handle("GET /", http.FileServer(http.Dir("web/dist")))
	handler := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if (r.URL.Path == "/api/v1" || strings.HasPrefix(r.URL.Path, "/api/v1/")) && !v1Route(mux, r) {
			v1Unmatched(mux, w, r)
			return
		}
		mux.ServeHTTP(w, r)
	})
	// Block cross-site writes, including requests that carry a refresh cookie.
	return http.NewCrossOriginProtection().Handler(handler)
}

// v1Route reports whether the mux sends a request to an /api/v1 route.
func v1Route(mux *http.ServeMux, r *http.Request) bool {
	_, pattern := mux.Handler(r)
	return strings.Contains(pattern, " /api/v1/")
}

// v1Unmatched answers in JSON where the mux would use plain text or the web app.
func v1Unmatched(mux *http.ServeMux, w http.ResponseWriter, r *http.Request) {
	var allow []string
	for _, method := range []string{"DELETE", "GET", "POST"} {
		probe := r.Clone(r.Context())
		probe.Method = method
		if v1Route(mux, probe) {
			allow = append(allow, method)
		}
	}
	if allow != nil {
		w.Header().Set("Allow", strings.Join(allow, ", "))
		problem(w, 405, "Method not allowed.")
		return
	}
	problem(w, 404, "Not found.")
}
