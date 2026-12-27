package handler

import (
	"encoding/json"
	"net/http/httptest"
	"strings"
	"testing"

	"shortener/internal/model"
)

const testPassword = "test-password"

// newAccount signs up a person and returns the answer and email.
func newAccount(t *testing.T, a *testEnv) (*httptest.ResponseRecorder, string) {
	t.Helper()
	email := "account" + strings.ToLower(randomString(8)) + "@example.org"
	t.Cleanup(func() { a.db.Exec("DELETE FROM users WHERE email=$1", email) })
	return request(t, a, "POST", "/api/register",
		`{"firstName":"Asha","lastName":"Rai","email":"`+email+`","password":"`+testPassword+`"}`, "", nil, 200), email
}

func readUser(t *testing.T, w *httptest.ResponseRecorder) model.User {
	t.Helper()
	var user model.User
	if err := json.Unmarshal(w.Body.Bytes(), &user); err != nil {
		t.Fatal(err)
	}
	return user
}

func TestUpdateProfile(t *testing.T) {
	a := testApp(t)
	w, email := newAccount(t, a)
	_, taken := newAccount(t, a)
	token := access(t, w)
	form := func(first, email, password string) string {
		body, _ := json.Marshal(map[string]string{
			"firstName": first, "lastName": "Rai", "email": email, "phone": "+1 555 010 0199", "password": password})
		return string(body)
	}

	user := readUser(t, request(t, a, "PUT", "/api/account", form(" Maya ", email, ""), token, nil, 200))
	if user.FirstName != "Maya" || user.Phone != "+15550100199" || user.Email != email || !user.APIEnabled || !user.MCPEnabled {
		t.Fatalf("unexpected profile: %+v", user)
	}

	request(t, a, "PUT", "/api/account", form("", email, ""), token, nil, 400)
	request(t, a, "PUT", "/api/account", form("Maya", "nope", testPassword), token, nil, 400)
	request(t, a, "PUT", "/api/account", form("Maya", email, ""), "", nil, 401)

	// A new email needs the password, and must be free.
	next := "new-" + email
	t.Cleanup(func() { a.db.Exec("DELETE FROM users WHERE email=$1", next) })
	request(t, a, "PUT", "/api/account", form("Maya", next, ""), token, nil, 400)
	request(t, a, "PUT", "/api/account", form("Maya", next, "wrong-password"), token, nil, 400)
	request(t, a, "PUT", "/api/account", form("Maya", taken, testPassword), token, nil, 409)
	if got := readUser(t, request(t, a, "PUT", "/api/account", form("Maya", next, testPassword), token, nil, 200)); got.Email != next {
		t.Fatalf("email is %q", got.Email)
	}
	request(t, a, "POST", "/api/login", `{"email":"`+next+`","password":"`+testPassword+`"}`, "", nil, 200)
	request(t, a, "POST", "/api/login", `{"email":"`+email+`","password":"`+testPassword+`"}`, "", nil, 401)
}

func TestChangePassword(t *testing.T) {
	a := testApp(t)
	w, email := newAccount(t, a)
	login := func(password string, want int) *httptest.ResponseRecorder {
		return request(t, a, "POST", "/api/login", `{"email":"`+email+`","password":"`+password+`"}`, "", nil, want)
	}
	other := login(testPassword, 200).Result().Cookies()[0]
	token, here := access(t, w), w.Result().Cookies()[0]

	request(t, a, "PUT", "/api/account/password", `{"current":"`+testPassword+`","password":"short"}`, token, here, 400)
	request(t, a, "PUT", "/api/account/password", `{"current":"wrong-password","password":"new-password"}`, token, here, 400)
	request(t, a, "PUT", "/api/account/password", `{"current":"`+testPassword+`","password":"new-password"}`, token, here, 204)

	login(testPassword, 401)
	login("new-password", 200)
	// This browser stays signed in, the other one doesn't.
	request(t, a, "POST", "/api/refresh", "", "", here, 200)
	request(t, a, "POST", "/api/refresh", "", "", other, 401)
}

// Guessing the current password from a stolen session is limited like a login.
func TestPasswordGuessesAreLimited(t *testing.T) {
	a := testApp(t)
	w, _ := newAccount(t, a)
	guess := `{"current":"wrong-password","password":"new-password"}`
	for range accountLimit {
		request(t, a, "PUT", "/api/account/password", guess, access(t, w), nil, 400)
	}
	request(t, a, "PUT", "/api/account/password", guess, access(t, w), nil, 429)
}

func TestSwitches(t *testing.T) {
	a := testApp(t)
	w, _ := newAccount(t, a)
	token := access(t, w)
	key := newKey(t, a, token, "switches").Key
	assistant := newMCPKey(t, a, token, model.AccessRead).Key
	call := func(want int) { t.Helper(); request(t, a, "GET", "/api/v1/links", "", key, nil, want) }
	ask := func(want int) string {
		t.Helper()
		r := httptest.NewRequest("POST", "/mcp", strings.NewReader(`{"jsonrpc":"2.0","id":1,"method":"tools/list"}`))
		r.Header.Set("Content-Type", "application/json")
		r.Header.Set("Accept", "application/json, text/event-stream")
		r.Header.Set("Authorization", "Bearer "+assistant)
		w := httptest.NewRecorder()
		a.Routes().ServeHTTP(w, r)
		if w.Code != want {
			t.Fatalf("mcp returned %d, want %d: %s", w.Code, want, w.Body)
		}
		return w.Body.String()
	}
	set := func(body string, api, mcp bool) {
		t.Helper()
		user := readUser(t, request(t, a, "PUT", "/api/account/access", body, token, nil, 200))
		if user.APIEnabled != api || user.MCPEnabled != mcp {
			t.Fatalf("%s gave %+v", body, user)
		}
	}
	call(200)
	ask(200)
	// Each switch leaves the other alone, and works on keys that exist.
	set(`{"api":false}`, false, true)
	call(403)
	ask(200)
	set(`{"api":true,"mcp":false}`, true, false)
	call(200)
	if body := ask(403); !strings.Contains(body, "turned off") {
		t.Fatalf("unhelpful answer: %s", body)
	}
	set(`{}`, true, false)
	set(`{"mcp":true}`, true, true)
	ask(200)
	request(t, a, "PUT", "/api/account/access", `{"api":false}`, key, nil, 401)
}
