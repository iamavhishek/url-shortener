package handler

import (
	"fmt"
	"net"
	"net/http/httptest"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"time"
)

func TestLimiter(t *testing.T) {
	var l limiter
	now := time.Now()
	small, big := attempt{"small", 2, limitWindow}, attempt{"big", 3, limitWindow}
	for range 2 {
		if l.take(now, small, big) != 0 {
			t.Fatal("blocked too early")
		}
	}
	if wait := l.take(now.Add(time.Minute), small, big); wait != limitWindow-time.Minute {
		t.Fatal("wrong wait", wait)
	}
	// The refused attempt must not have used up the other key.
	if l.take(now, big) != 0 || l.take(now, big) == 0 {
		t.Fatal("refused attempt was counted")
	}
	l.undo(big)
	if l.take(now, big) != 0 {
		t.Fatal("undo did not give an attempt back")
	}
	l.clear(small)
	if l.take(now, small) != 0 {
		t.Fatal("clear did not reset the key")
	}
	later := now.Add(limitWindow)
	if l.take(later, big) != 0 {
		t.Fatal("still blocked after the window")
	}
	l.take(later.Add(limitWindow+time.Minute), small)
	if len(l.windows) != 1 {
		t.Fatal("old windows kept", len(l.windows))
	}
}

func TestLimiterParallel(t *testing.T) {
	var l limiter
	var passed atomic.Int32
	var wg sync.WaitGroup
	for range 100 {
		wg.Go(func() {
			if l.take(time.Now(), attempt{"key", 5, limitWindow}) == 0 {
				passed.Add(1)
			}
		})
	}
	wg.Wait()
	if passed.Load() != 5 {
		t.Fatal("allowed", passed.Load())
	}
}

func TestClientIP(t *testing.T) {
	for _, c := range []struct {
		remote, header, want string
		trust                bool
	}{
		{"203.0.113.9:1", "198.51.100.1", "203.0.113.9", true},
		{"127.0.0.1:1", "198.51.100.1", "127.0.0.1", false},
		{"127.0.0.1:1", "198.51.100.1", "198.51.100.1", true},
		{"127.0.0.1:1", "", "127.0.0.1", true},
	} {
		r := httptest.NewRequest("GET", "/", nil)
		r.RemoteAddr = c.remote
		r.Header.Set("X-Real-IP", c.header)
		if got := (&Handler{trustProxy: c.trust}).clientIP(r).String(); got != c.want {
			t.Errorf("%+v gave %s", c, got)
		}
	}
	if addressKey(net.ParseIP("2001:db8::1")) != addressKey(net.ParseIP("2001:db8::ffff:2")) {
		t.Error("one IPv6 network counted twice")
	}
}

func TestLoginLimit(t *testing.T) {
	a := testApp(t)
	body, _ := registerTestUser(t, a)
	wrong := strings.Replace(body, "test-password", "wrong-password", 1)
	for range accountLimit - 1 {
		request(t, a, "POST", "/api/login", wrong, "", nil, 401)
	}
	// A correct password starts the count again.
	request(t, a, "POST", "/api/login", body, "", nil, 200)
	for range accountLimit {
		request(t, a, "POST", "/api/login", wrong, "", nil, 401)
	}
	w := request(t, a, "POST", "/api/login", body, "", nil, 429)
	if w.Header().Get("Retry-After") == "" || !strings.Contains(w.Body.String(), "Try again in 15 minutes.") {
		t.Fatal("missing wait time", w.Body)
	}
	// The owner can still log in from another address.
	r := httptest.NewRequest("POST", "/api/login", strings.NewReader(body))
	r.RemoteAddr = "198.51.100.7:1234"
	other := httptest.NewRecorder()
	a.Routes().ServeHTTP(other, r)
	if other.Code != 200 {
		t.Fatal("locked out from another address", other.Code)
	}
}

func TestAddressLimit(t *testing.T) {
	a := testApp(t)
	for i := range addressLimit {
		body := fmt.Sprintf(`{"email":"nobody%d@example.org","password":"wrong-password"}`, i)
		request(t, a, "POST", "/api/login", body, "", nil, 401)
	}
	body := `{"firstName":"Test","lastName":"Person","email":"new` + strings.ToLower(randomString(8)) + `@example.org","password":"test-password"}`
	request(t, a, "POST", "/api/login", body, "", nil, 429)
	request(t, a, "POST", "/api/register", body, "", nil, 429)
}

func TestNoLimits(t *testing.T) {
	a := testApp(t)
	a.DisableLimits()
	for range addressLimit + 1 {
		request(t, a, "POST", "/api/login", `{"email":"nobody@example.org","password":"wrong-password"}`, "", nil, 401)
	}
}
