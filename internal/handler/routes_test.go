package handler

import (
	"net/http/httptest"
	"os"
	"path/filepath"
	"testing"
)

func TestAppPages(t *testing.T) {
	const page = "<!doctype html><title>Snip</title>"
	dir := t.TempDir()
	if err := os.MkdirAll(filepath.Join(dir, "web", "dist"), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(dir, "web", "dist", "index.html"), []byte(page), 0o644); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(dir, "web", "dist", "favicon.ico"), []byte("icon"), 0o644); err != nil {
		t.Fatal(err)
	}
	t.Chdir(dir)

	a := &Handler{}
	for _, path := range []string{
		"/dashboard", "/dashboard/", "/dashboard/links", "/dashboard/analytics?link=abc",
		"/login", "/signup", "/forgot", "/reset", "/report", "/privacy",
	} {
		w := request(t, a, "GET", path, "", "", nil, 200)
		if w.Body.String() != page {
			t.Errorf("%s served %q, want the app shell", path, w.Body)
		}
	}
	// Single-segment files do not look like codes, so the file server answers.
	if w := request(t, a, "GET", "/favicon.ico", "", "", nil, 200); w.Body.String() != "icon" {
		t.Errorf("favicon served %q", w.Body)
	}
	request(t, a, "GET", "/nope/deeper", "", "", nil, 404)
	request(t, a, "GET", "/api/nope", "", "", nil, 404)
}

func TestHeadersAndCache(t *testing.T) {
	const page = "<!doctype html><title>Snip</title>"
	dir := t.TempDir()
	if err := os.MkdirAll(filepath.Join(dir, "web", "dist", "assets"), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(dir, "web", "dist", "index.html"), []byte(page), 0o644); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(dir, "web", "dist", "assets", "app-abc.js"), []byte("app"), 0o644); err != nil {
		t.Fatal(err)
	}
	t.Chdir(dir)

	a := &Handler{secure: true}
	checkSecurity := func(w *httptest.ResponseRecorder) {
		t.Helper()
		for key, want := range map[string]string{
			"X-Content-Type-Options":    "nosniff",
			"X-Frame-Options":           "DENY",
			"Strict-Transport-Security": "max-age=31536000",
		} {
			if got := w.Header().Get(key); got != want {
				t.Errorf("%s = %q, want %q", key, got, want)
			}
		}
	}
	login := request(t, a, "GET", "/login", "", "", nil, 200)
	checkSecurity(login)
	if login.Header().Get("Referrer-Policy") != "strict-origin-when-cross-origin" ||
		login.Header().Get("Cache-Control") != "no-cache" {
		t.Fatalf("login headers: %v", login.Header())
	}
	reset := request(t, a, "GET", "/reset", "", "", nil, 200)
	checkSecurity(reset)
	if reset.Header().Get("Referrer-Policy") != "no-referrer" || reset.Header().Get("Cache-Control") != "no-cache" {
		t.Fatalf("reset headers: %v", reset.Header())
	}
	asset := request(t, a, "GET", "/assets/app-abc.js", "", "", nil, 200)
	checkSecurity(asset)
	if asset.Header().Get("Cache-Control") != "public, max-age=31536000, immutable" {
		t.Fatalf("asset cache: %v", asset.Header())
	}
	root := request(t, a, "GET", "/", "", "", nil, 200)
	if root.Header().Get("Cache-Control") != "no-cache" {
		t.Fatalf("index cache: %v", root.Header())
	}
}

func TestShortLinkRedirectKeepsReferrer(t *testing.T) {
	a := testApp(t)
	code := guestLink(t, a, "")
	w := request(t, a, "GET", "/"+code, "", "", nil, 302)
	if got := w.Header().Get("Referrer-Policy"); got != "" {
		t.Fatalf("redirect got Referrer-Policy %q", got)
	}
	if w.Header().Get("X-Content-Type-Options") != "nosniff" || w.Header().Get("X-Frame-Options") != "DENY" {
		t.Fatalf("redirect lost security headers: %v", w.Header())
	}
}
