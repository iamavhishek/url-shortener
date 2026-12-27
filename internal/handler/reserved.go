package handler

import "strings"

// reservedNames is built from the app pages and the names we may need later.
var reservedNames = func() map[string]bool {
	names := map[string]bool{}
	for _, page := range appPages {
		names[strings.Trim(page, "/")] = true
	}
	for _, name := range []string{
		"api", "mcp", "s", "assets", "static", "healthz",
		"home", "about", "admin", "account", "settings", "pricing",
		"help", "support", "contact", "blog", "docs", "status",
		"security", "abuse", "terms", "signin", "register", "logout", "links",
		"qr", "app", "www", "snip", "favicon", "robots", "sitemap",
	} {
		names[name] = true
	}
	return names
}()

// reserved reports whether a code would collide with a page or a name we may
// need later. It ignores case because people read them the same way.
func reserved(code string) bool {
	return reservedNames[strings.ToLower(code)]
}
