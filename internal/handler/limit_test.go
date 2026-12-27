package handler

import (
	"fmt"
	"net"
	"net/http/httptest"
	"net/netip"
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
	local := []netip.Prefix{netip.MustParsePrefix("127.0.0.0/8"), netip.MustParsePrefix("::1/128")}
	container := []netip.Prefix{netip.MustParsePrefix("172.30.0.0/16")}
	for _, c := range []struct {
		remote, header, want string
		trusted              []netip.Prefix
	}{
		{"203.0.113.9:1", "198.51.100.1", "203.0.113.9", local},
		{"127.0.0.1:1", "198.51.100.1", "127.0.0.1", nil},
		{"127.0.0.1:1", "198.51.100.1", "198.51.100.1", local},
		{"127.0.0.1:1", "", "127.0.0.1", local},
		{"[::1]:1", "198.51.100.1", "198.51.100.1", local},
		{"172.30.0.2:54321", "198.51.100.2", "198.51.100.2", container},
		// A container network reaches Go as an IPv4-mapped IPv6 address.
		{"[::ffff:172.30.0.2]:54321", "198.51.100.3", "198.51.100.3", container},
		{"172.30.0.2:54321", "198.51.100.4", "172.30.0.2", local},
		{"172.30.0.2:54321", "not-an-ip", "172.30.0.2", container},
	} {
		r := httptest.NewRequest("GET", "/", nil)
		r.RemoteAddr = c.remote
		r.Header.Set("X-Real-IP", c.header)
		if got := (&Handler{trusted: c.trusted}).clientIP(r).String(); got != c.want {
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

func TestGuestLimit(t *testing.T) {
	a := testApp(t)
	var codes []string
	t.Cleanup(func() {
		for _, code := range codes {
			a.db.Exec("DELETE FROM links WHERE code=$1", code)
		}
	})
	send := func(remote, body string) *httptest.ResponseRecorder {
		r := httptest.NewRequest("POST", "/api/links", strings.NewReader(body))
		r.Header.Set("Content-Type", "application/json")
		if remote != "" {
			r.RemoteAddr = remote
		}
		w := httptest.NewRecorder()
		a.Routes().ServeHTTP(w, r)
		return w
	}
	aliasBody := func(alias string) string {
		return fmt.Sprintf(`{"url":"https://example.org/","alias":%q}`, alias)
	}
	create := func(alias string) {
		w := send("", aliasBody(alias))
		if w.Code != 201 {
			t.Fatalf("create %s returned %d: %s", alias, w.Code, w.Body)
		}
		codes = append(codes, alias)
	}
	for i := range 5 {
		create(fmt.Sprintf("g-%d", i))
	}
	// Failed tries give their place back.
	for _, test := range []struct {
		body string
		want int
	}{
		{`{"url":"javascript:alert(1)","alias":"g-bad"}`, 400},
		{aliasBody("login"), 409},
		{aliasBody("g-0"), 409},
	} {
		if w := send("", test.body); w.Code != test.want {
			t.Fatalf("failed try returned %d, want %d: %s", w.Code, test.want, w.Body)
		}
	}
	for i := 5; i < guestLimit; i++ {
		create(fmt.Sprintf("g-%d", i))
	}
	w := send("", aliasBody("g-10"))
	if w.Code != 429 {
		t.Fatalf("11th link returned %d: %s", w.Code, w.Body)
	}
	if w.Header().Get("Retry-After") == "" {
		t.Fatal("missing Retry-After")
	}
	if got := errorText(t, w); got != fmt.Sprintf("You can make %d links a day without an account. Sign up for free to make as many as you like.", guestLimit) {
		t.Fatalf("unexpected limit text: %q", got)
	}
	// Another address is unaffected.
	if w := send("198.51.100.9:4321", aliasBody("g-other")); w.Code != 201 {
		t.Fatalf("other address returned %d: %s", w.Code, w.Body)
	}
	codes = append(codes, "g-other")
	// A signed-in account has no link limit, even from the address that is used up.
	_, owner := registerTestUser(t, a)
	token := access(t, owner)
	for i := range guestLimit + 2 {
		payload := fmt.Sprintf(`{"url":"https://example.org/","alias":"u-%d"}`, i)
		request(t, a, "POST", "/api/links", payload, token, nil, 201)
	}
}

func TestGuestLimitDisabled(t *testing.T) {
	a := testApp(t)
	a.DisableLimits()
	for i := range guestLimit + 2 {
		alias := fmt.Sprintf("d-%d", i)
		t.Cleanup(func() { a.db.Exec("DELETE FROM links WHERE code=$1", alias) })
		payload := fmt.Sprintf(`{"url":"https://example.org/","alias":%q}`, alias)
		request(t, a, "POST", "/api/links", payload, "", nil, 201)
	}
}

func TestGuestLimitConcurrent(t *testing.T) {
	a := testApp(t)
	handler := a.Routes()
	const attempts = 20
	statuses := make(chan int, attempts)
	var mu sync.Mutex
	var codes []string
	var wg sync.WaitGroup
	for i := range attempts {
		wg.Add(1)
		go func(i int) {
			defer wg.Done()
			payload := fmt.Sprintf(`{"url":"https://example.org/","alias":"c-%d"}`, i)
			r := httptest.NewRequest("POST", "/api/links", strings.NewReader(payload))
			r.Header.Set("Content-Type", "application/json")
			w := httptest.NewRecorder()
			handler.ServeHTTP(w, r)
			statuses <- w.Code
			if w.Code == 201 {
				mu.Lock()
				codes = append(codes, fmt.Sprintf("c-%d", i))
				mu.Unlock()
			}
		}(i)
	}
	created, limited := 0, 0
	for range attempts {
		switch code := <-statuses; code {
		case 201:
			created++
		case 429:
			limited++
		default:
			t.Fatalf("unexpected status %d", code)
		}
	}
	wg.Wait()
	for _, code := range codes {
		a.db.Exec("DELETE FROM links WHERE code=$1", code)
	}
	if created != guestLimit || limited != attempts-guestLimit {
		t.Fatalf("created=%d limited=%d", created, limited)
	}
}
