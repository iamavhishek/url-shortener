package handler

import (
	"net/http"
	"strings"
)

// appPages are the addresses of the web app. Reserved names are derived from them.
var appPages = []string{
	"/dashboard", "/dashboard/", "/login", "/signup",
	"/forgot", "/reset", "/report", "/privacy",
}

// files serves the built web files.
var files = http.FileServer(http.Dir("web/dist"))

// app serves the web app, which picks the page from the address.
func (h *Handler) app(w http.ResponseWriter, r *http.Request) {
	http.ServeFile(w, r, "web/dist/index.html")
}

// root serves a short link, or a static file such as /favicon.ico.
func (h *Handler) root(w http.ResponseWriter, r *http.Request) {
	if !validAlias.MatchString(r.PathValue("code")) {
		files.ServeHTTP(w, r)
		return
	}
	h.redirect(w, r)
}

// Routes registers every URL the server answers.
func (h *Handler) Routes() http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("POST /api/register", h.register)
	mux.HandleFunc("POST /api/login", h.login)
	mux.HandleFunc("POST /api/refresh", h.refresh)
	mux.HandleFunc("POST /api/logout", h.logout)
	mux.HandleFunc("POST /api/password/forgot", h.forgotPassword)
	mux.HandleFunc("POST /api/password/reset", h.resetPassword)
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
	mux.HandleFunc("POST /api/reports", h.reportLink)
	mux.HandleFunc("GET /healthz", h.healthz)
	tools := h.mcp()
	for _, method := range []string{"POST", "GET", "DELETE"} {
		mux.HandleFunc(method+" /mcp", tools)
	}
	mux.HandleFunc("GET /{code}", h.root)
	mux.HandleFunc("GET /s/{code}", h.redirect)
	for _, path := range appPages {
		mux.HandleFunc("GET "+path, h.app)
	}
	mux.Handle("GET /", files)
	handler := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if (r.URL.Path == "/api/v1" || strings.HasPrefix(r.URL.Path, "/api/v1/")) && !v1Route(mux, r) {
			v1Unmatched(mux, w, r)
			return
		}
		mux.ServeHTTP(w, r)
	})
	// Block cross-site writes, including requests that carry a refresh cookie.
	return h.withHeaders(http.NewCrossOriginProtection().Handler(handler))
}

// withHeaders adds the security and caching headers shared by every response.
func (h *Handler) withHeaders(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		header := w.Header()
		header.Set("X-Content-Type-Options", "nosniff")
		header.Set("Referrer-Policy", "strict-origin-when-cross-origin")
		header.Set("X-Frame-Options", "DENY")
		if h.secure {
			header.Set("Strict-Transport-Security", "max-age=31536000")
		}
		if r.URL.Path == "/reset" {
			header.Set("Referrer-Policy", "no-referrer")
		}
		if strings.HasPrefix(r.URL.Path, "/assets/") {
			header.Set("Cache-Control", "public, max-age=31536000, immutable")
		} else if r.URL.Path == "/" || r.URL.Path == "/index.html" || appPage(r.URL.Path) {
			header.Set("Cache-Control", "no-cache")
		}
		next.ServeHTTP(w, r)
	})
}

// appPage reports whether a path is served by the web app shell.
func appPage(path string) bool {
	for _, page := range appPages {
		if strings.HasSuffix(page, "/") {
			if strings.HasPrefix(path, page) {
				return true
			}
		} else if path == page {
			return true
		}
	}
	return false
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
