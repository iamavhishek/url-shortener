package handler

import (
	_ "embed"
	"net/http"
)

// openapi.json describes /api/v1 for programs. A test keeps its paths in step
// with the routes; change both together.
//
//go:embed openapi.json
var openAPIDocument []byte

// openAPI needs no key and may be read from any site, so API tools can load it.
func (h *Handler) openAPI(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Content-Type", "application/json")
	w.Header().Set("Access-Control-Allow-Origin", "*")
	w.Write(openAPIDocument)
}
