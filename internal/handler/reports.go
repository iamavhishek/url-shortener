package handler

import (
	"errors"
	"log"
	"net/http"
	"net/url"
	"strings"
	"unicode/utf8"

	"shortener/internal/repository"
)

// reportReasons are the choices the form offers.
var reportReasons = map[string]bool{
	"phishing": true,
	"malware":  true,
	"spam":     true,
	"illegal":  true,
	"other":    true,
}

// codeFrom pulls the code out of a Snip link in any form people paste.
// It ignores the host because a short link can be shared under any name.
func codeFrom(link string) string {
	link = strings.TrimSpace(link)
	if strings.Contains(link, "://") {
		u, err := url.Parse(link)
		if err != nil {
			return ""
		}
		link = u.Host + "/" + strings.Trim(u.Path, "/")
	} else {
		if i := strings.IndexAny(link, "?#"); i >= 0 {
			link = link[:i]
		}
		link = strings.Trim(link, "/")
	}
	// What is left is code, host/code or host/s/code. A longer path belongs to
	// another site, so its last part must not name one of our links.
	parts := strings.Split(link, "/")
	switch {
	case len(parts) == 2:
		link = parts[1]
	case len(parts) == 3 && parts[1] == "s":
		link = parts[2]
	}
	if !validAlias.MatchString(link) {
		return ""
	}
	return link
}

// linkHost is the host people see in the example link.
func (h *Handler) linkHost(r *http.Request) string {
	if h.publicURL != "" {
		if u, err := url.Parse(h.publicURL); err == nil && u.Host != "" {
			return u.Host
		}
		return h.publicURL
	}
	return r.Host
}

func (h *Handler) reportLink(w http.ResponseWriter, r *http.Request) {
	var input struct{ Link, Reason, Details string }
	if !readBody(w, r, &input) {
		return
	}
	code := codeFrom(input.Link)
	if code == "" {
		problem(w, 400, "Enter a Snip link, such as "+h.linkHost(r)+"/abc123.")
		return
	}
	if !reportReasons[input.Reason] {
		problem(w, 400, "Choose a reason.")
		return
	}
	details := strings.TrimSpace(input.Details)
	if utf8.RuneCountInString(details) > 1000 {
		problem(w, 400, "Use up to 1,000 characters for the details.")
		return
	}
	// Bad input returns before this point, so only real attempts count.
	if !h.permit(w, "reports", h.byReport(r)) {
		return
	}
	if err := h.repos.Reports.Add(r.Context(), code, input.Reason, details); err != nil {
		if errors.Is(err, repository.ErrNotFound) {
			problem(w, 404, "We can’t find that link. Check the address and try again.")
			return
		}
		serverError(w, err)
		return
	}
	// The operator answers reports by hand, so details go to the database only.
	log.Printf("report: %s %s", code, input.Reason)
	w.WriteHeader(204)
}
