package handler

import (
	_ "embed"
	"html/template"
	"net/http"
)

//go:embed notice.html
var noticeHTML string

// noticePage is parsed once, so serving a missing or blocked link needs no setup.
var noticePage = template.Must(template.New("notice").Parse(noticeHTML))

// notice writes a full page for a link that cannot be opened.
func notice(w http.ResponseWriter, status int, title, text string) {
	w.Header().Set("Content-Type", "text/html; charset=utf-8")
	w.Header().Set("Cache-Control", "no-store")
	w.WriteHeader(status)
	noticePage.Execute(w, struct{ Title, Text string }{title, text})
}
