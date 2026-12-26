package handler

import (
	"database/sql"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"os"
	"strings"
	"testing"
	"time"

	"shortener/internal/db"
	"shortener/internal/model"
	"shortener/internal/repository"

	"github.com/golang-jwt/jwt/v5"
)

// router is implemented by both Handler and the database-backed testEnv.
type router interface {
	Routes() http.Handler
}

// httptest runs handlers directly, so these tests don't need a listening port.
func request(t *testing.T, a router, method, path, body, token string, cookie *http.Cookie, want int) *httptest.ResponseRecorder {
	t.Helper()
	r := httptest.NewRequest(method, path, strings.NewReader(body))
	r.Header.Set("Content-Type", "application/json")
	if token != "" {
		r.Header.Set("Authorization", "Bearer "+token)
	}
	if cookie != nil {
		r.AddCookie(cookie)
	}
	w := httptest.NewRecorder()
	a.Routes().ServeHTTP(w, r)
	if w.Code != want {
		t.Fatalf("%s %s returned %d, want %d: %s", method, path, w.Code, want, w.Body)
	}
	return w
}

func TestValidation(t *testing.T) {
	a := &Handler{}
	for _, raw := range []string{"javascript:alert(1)", "https://", "https://user@example.com", "//example.com", "https://example.com\n"} {
		if validURL(raw) {
			t.Errorf("accepted %q", raw)
		}
	}
	if !validURL("https://example.org/a?x=1#ok") {
		t.Error("valid destination rejected")
	}
	request(t, a, "POST", "/api/links", `{"url":"https://example.org","alias":"../"}`, "", nil, 400)
	request(t, a, "POST", "/api/register", `{"email":"bad"}`, "", nil, 400)
	request(t, a, "GET", "/api/links", "", "", nil, 401)
	request(t, a, "DELETE", "/api/links/abc", "", "invalid", nil, 401)
	request(t, a, "POST", "/api/refresh", "", "", nil, 401)
}

func access(t *testing.T, w *httptest.ResponseRecorder) string {
	t.Helper()
	var data struct{ AccessToken string }
	if err := json.Unmarshal(w.Body.Bytes(), &data); err != nil || data.AccessToken == "" {
		t.Fatal("missing access token")
	}
	return data.AccessToken
}

func TestTokens(t *testing.T) {
	a := &Handler{secret: []byte(randomString(32)), secure: true}
	w := httptest.NewRecorder()
	a.sendTokens(w, 42, "test@example.org", "sample")
	cookie := w.Result().Cookies()[0]
	if !cookie.HttpOnly || !cookie.Secure || cookie.SameSite != http.SameSiteStrictMode {
		t.Fatal("missing cookie protection")
	}
	r := httptest.NewRequest("GET", "/", nil)
	r.Header.Set("Authorization", "Bearer "+access(t, w))
	if id, ok := a.userID(httptest.NewRecorder(), r); !ok || id != 42 {
		t.Fatal("wrong JWT identity")
	}
	a.secret = []byte(randomString(32))
	if _, ok := a.userID(httptest.NewRecorder(), r); ok {
		t.Fatal("accepted a token from a different key")
	}
}

// testEnv pairs a Handler with its database for cleanup and direct checks.
type testEnv struct {
	*Handler
	db *sql.DB
}

func testApp(t *testing.T) *testEnv {
	t.Helper()
	dsn := os.Getenv("TEST_DATABASE_URL")
	if dsn == "" {
		t.Skip("set TEST_DATABASE_URL to a dedicated test database")
	}
	if err := db.Migrate(dsn); err != nil {
		t.Fatal(err)
	}
	pool, err := db.Open(dsn)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { pool.Close() })
	return &testEnv{
		Handler: New(repository.New(pool), []byte(randomString(32)), false),
		db:      pool,
	}
}

func TestMigration(t *testing.T) {
	a := testApp(t)
	code := randomString(10)
	_, err := a.db.Exec("INSERT INTO links(code,destination) VALUES($1,'https://example.org')", code)
	if err != nil {
		t.Fatal(err)
	}
	defer a.db.Exec("DELETE FROM links WHERE code=$1", code)
	if err := db.Migrate(os.Getenv("TEST_DATABASE_URL")); err != nil {
		t.Fatal(err)
	}
	var destination string
	if err := a.db.QueryRow("SELECT destination FROM links WHERE code=$1", code).Scan(&destination); err != nil || destination != "https://example.org" {
		t.Fatal("lost data during second migration", err)
	}
}

func TestOwnership(t *testing.T) {
	a := testApp(t)
	_, owner := registerTestUser(t, a)
	_, other := registerTestUser(t, a)
	token := access(t, owner)
	code := randomString(8)
	payload := `{"url":"https://example.org/","alias":"` + code + `"}`
	request(t, a, "POST", "/api/links", payload, token, nil, 201)
	request(t, a, "POST", "/api/links", payload, token, nil, 409)
	result := request(t, a, "GET", "/s/"+code, "", "", nil, 302)
	if result.Header().Get("Location") != "https://example.org/" {
		t.Fatal("wrong redirect")
	}
	list := request(t, a, "GET", "/api/links", "", token, nil, 200)
	var items []model.Link
	if err := json.Unmarshal(list.Body.Bytes(), &items); err != nil || len(items) != 1 || items[0].Clicks != 1 {
		t.Fatal("expected one link with one click")
	}
	otherList := request(t, a, "GET", "/api/links", "", access(t, other), nil, 200)
	if strings.TrimSpace(otherList.Body.String()) != "[]" {
		t.Fatal("private link visible to other account")
	}
	request(t, a, "DELETE", "/api/links/"+code, "", access(t, other), nil, 404)
	request(t, a, "DELETE", "/api/links/"+code, "", token, nil, 204)
	request(t, a, "GET", "/s/"+code, "", "", nil, 404)
}
func registerTestUser(t *testing.T, a *testEnv) (string, *httptest.ResponseRecorder) {
	t.Helper()
	email := "test" + randomString(8) + "@example.org"
	body := `{"email":"` + email + `","password":"test-password"}`
	w := request(t, a, "POST", "/api/register", body, "", nil, 200)
	t.Cleanup(func() { a.db.Exec("DELETE FROM users WHERE email=lower($1)", email) })
	return body, w
}

func TestCredentials(t *testing.T) {
	a := testApp(t)
	body, _ := registerTestUser(t, a)
	request(t, a, "POST", "/api/register", body, "", nil, 409)
	request(t, a, "POST", "/api/register", `{"email":"invalid","password":"test-password"}`, "", nil, 400)
	request(t, a, "POST", "/api/login", strings.Replace(body, "test-password", "wrong-password", 1), "", nil, 401)
	request(t, a, "POST", "/api/login", body, "", nil, 200)
	var c credentials
	json.Unmarshal([]byte(body), &c)
	var hash string
	err := a.db.QueryRow("SELECT password_hash FROM users WHERE email=lower($1)", c.Email).Scan(&hash)
	if err != nil || !strings.HasPrefix(hash, "$2") {
		t.Fatal("expected bcrypt hash", err)
	}
}
func TestSession(t *testing.T) {
	a := testApp(t)
	a.secure = true
	_, login := registerTestUser(t, a)
	old := login.Result().Cookies()[0]
	if !old.HttpOnly || !old.Secure || old.SameSite != http.SameSiteStrictMode {
		t.Fatal("missing cookie protection")
	}
	expired := claims{UserID: 1}
	expired.ExpiresAt = jwt.NewNumericDate(time.Now().Add(-time.Minute))
	raw, err := jwt.NewWithClaims(jwt.SigningMethodHS256, expired).SignedString(a.secret)
	if err != nil {
		t.Fatal(err)
	}
	request(t, a, "GET", "/api/links", "", raw, nil, 401)
	refreshed := request(t, a, "POST", "/api/refresh", "", "", old, 200)
	request(t, a, "POST", "/api/refresh", "", "", old, 401)
	current := refreshed.Result().Cookies()[0]
	request(t, a, "POST", "/api/logout", "", "", current, 204)
	request(t, a, "POST", "/api/refresh", "", "", current, 401)
}
func guestLink(t *testing.T, a *testEnv, alias string) string {
	t.Helper()
	payload := `{"url":"https://example.org/","alias":"` + alias + `"}`
	w := request(t, a, "POST", "/api/links", payload, "", nil, 201)
	var item model.Link
	if err := json.Unmarshal(w.Body.Bytes(), &item); err != nil || !validAlias.MatchString(item.Code) {
		t.Fatal("missing valid code")
	}
	t.Cleanup(func() { a.db.Exec("DELETE FROM links WHERE code=$1", item.Code) })
	if alias != "" {
		if item.Code != alias {
			t.Fatal("wrong custom alias")
		}
		request(t, a, "POST", "/api/links", payload, "", nil, 409)
	}
	return item.Code
}

func TestGuest(t *testing.T) {
	a := testApp(t)
	guestLink(t, a, "")
	guestLink(t, a, randomString(9))
	request(t, a, "POST", "/api/links", `{"url":"javascript:alert(1)"}`, "", nil, 400)
}
func TestRedirect(t *testing.T) {
	a := testApp(t)
	code := guestLink(t, a, "")
	request(t, a, "HEAD", "/s/"+code, "", "", nil, 302)
	request(t, a, "GET", "/s/"+randomString(15), "", "", nil, 404)
	handler := a.Routes()
	const visits = 12
	results := make(chan bool, visits)
	for range visits {
		go func() {
			w := httptest.NewRecorder()
			handler.ServeHTTP(w, httptest.NewRequest("GET", "/s/"+code, nil))
			results <- w.Code == 302 && w.Header().Get("Location") == "https://example.org/"
		}()
	}
	for range visits {
		if !<-results {
			t.Error("redirect failed")
		}
	}
	var clicks int
	err := a.db.QueryRow("SELECT clicks FROM links WHERE code=$1", code).Scan(&clicks)
	if err != nil || clicks != visits {
		t.Fatalf("expected %d clicks, got %d: %v", visits, clicks, err)
	}
}
