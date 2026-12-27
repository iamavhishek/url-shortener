package handler

import (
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
	t.Chdir(dir)

	a := &Handler{}
	for _, path := range []string{"/dashboard", "/dashboard/", "/dashboard/links", "/dashboard/analytics?link=abc", "/login", "/signup"} {
		w := request(t, a, "GET", path, "", "", nil, 200)
		if w.Body.String() != page {
			t.Errorf("%s served %q, want the app shell", path, w.Body)
		}
	}
	request(t, a, "GET", "/nope", "", "", nil, 404)
	request(t, a, "GET", "/api/nope", "", "", nil, 404)
}
