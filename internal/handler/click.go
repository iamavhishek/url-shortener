package handler

import (
	"net/http"
	"net/url"
	"shortener/internal/model"
	"strings"
	"unicode"
)

// Store categories only. Raw headers and referral paths may contain private information.
func label(raw string) string {
	var result strings.Builder
	for _, c := range strings.TrimSpace(raw) {
		if unicode.IsPrint(c) {
			result.WriteRune(c)
		}
		if result.Len() >= 100 {
			break
		}
	}
	return result.String()
}

func describeClick(r *http.Request) model.Click {
	query := r.URL.Query()
	event := model.Click{Source: label(query.Get("utm_source")), Campaign: label(query.Get("utm_campaign")), Device: "Unknown", Browser: "Unknown", OS: "Unknown"}
	if u, err := url.Parse(r.Referer()); err == nil && (u.Scheme == "http" || u.Scheme == "https") && len(u.Hostname()) <= 253 {
		event.Referrer = strings.TrimPrefix(strings.ToLower(u.Hostname()), "www.")
	}
	ua := strings.ToLower(r.UserAgent())
	has := func(s string) bool { return strings.Contains(ua, s) }
	event.Automated = has("bot") || has("spider") || has("crawler") || has("preview") || has("facebookexternalhit") || has("curl/") || has("wget/") || has("go-http-client")
	if event.AI = aiAgent(ua); event.AI != "" {
		event.Automated = true
	} else if !event.Automated {
		event.AI = aiSite(event.Referrer, event.Source)
	}
	switch {
	case has("ipad") || has("tablet") || has("android") && !has("mobile"):
		event.Device = "Tablet"
	case has("iphone") || has("mobile") || has("ipod"):
		event.Device = "Mobile"
	case has("windows") || has("macintosh") || has("linux") || has("cros"):
		event.Device = "Desktop"
	}
	switch {
	case has("iphone") || has("ipad") || has("ipod"):
		event.OS = "iOS"
	case has("android"):
		event.OS = "Android"
	case has("windows"):
		event.OS = "Windows"
	case has("macintosh"):
		event.OS = "macOS"
	case has("cros"):
		event.OS = "ChromeOS"
	case has("linux"):
		event.OS = "Linux"
	}
	switch {
	case has("edg/") || has("edga/") || has("edgios/"):
		event.Browser = "Edge"
	case has("opr/"):
		event.Browser = "Opera"
	case has("samsungbrowser/"):
		event.Browser = "Samsung Internet"
	case has("firefox/") || has("fxios/"):
		event.Browser = "Firefox"
	case has("chrome/") || has("crios/"):
		event.Browser = "Chrome"
	case has("safari/"):
		event.Browser = "Safari"
	}
	return event
}
