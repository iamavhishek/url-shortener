package handler

import (
	"context"
	"errors"
	"testing"
)

func TestHealthz(t *testing.T) {
	a := testApp(t)
	w := request(t, a, "GET", "/healthz", "", "", nil, 200)
	if w.Body.String() != "ok" || w.Header().Get("Cache-Control") != "no-store" {
		t.Fatalf("healthz = %q, headers %v", w.Body, w.Header())
	}
	a.repos.Ping = func(context.Context) error { return errors.New("down") }
	request(t, a, "GET", "/healthz", "", "", nil, 503)
}
