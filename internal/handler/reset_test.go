package handler

import (
	"context"
	"encoding/json"
	"fmt"
	"net/http/httptest"
	"regexp"
	"strings"
	"sync"
	"testing"

	"shortener/internal/mail"
)

type fakeSender struct {
	mu   sync.Mutex
	sent []mail.Message
	err  error
}

func (f *fakeSender) Send(ctx context.Context, m mail.Message) error {
	f.mu.Lock()
	defer f.mu.Unlock()
	if f.err != nil {
		return f.err
	}
	f.sent = append(f.sent, m)
	return nil
}

func (f *fakeSender) messages() []mail.Message {
	f.mu.Lock()
	defer f.mu.Unlock()
	return append([]mail.Message(nil), f.sent...)
}

var resetLink = regexp.MustCompile(`/reset#token=([A-Za-z0-9_-]+)`)

func tokenFrom(t *testing.T, text string) string {
	t.Helper()
	match := resetLink.FindStringSubmatch(text)
	if len(match) != 2 {
		t.Fatalf("no reset link in mail: %q", text)
	}
	return match[1]
}

func forgotToken(t *testing.T, a *testEnv, sender *fakeSender, email string) string {
	t.Helper()
	before := len(sender.messages())
	request(t, a, "POST", "/api/password/forgot", `{"email":"`+email+`"}`, "", nil, 204)
	a.Wait()
	msgs := sender.messages()
	if len(msgs) != before+1 {
		t.Fatalf("expected one more reset mail, got %d", len(msgs))
	}
	return tokenFrom(t, msgs[len(msgs)-1].Text)
}

func TestPasswordResetFlow(t *testing.T) {
	a := testApp(t)
	sender := &fakeSender{}
	a.UseMail(sender, "https://snip.example/")
	w, email := newAccount(t, a)
	firstCookie := w.Result().Cookies()[0]
	login := request(t, a, "POST", "/api/login", `{"email":"`+email+`","password":"`+testPassword+`"}`, "", nil, 200)
	secondCookie := login.Result().Cookies()[0]

	token := forgotToken(t, a, sender, email)
	msgs := sender.messages()
	msg := msgs[0]
	if msg.To != email || msg.Subject != "Choose a new Snip password" {
		t.Fatalf("unexpected mail: %+v", msg)
	}
	if !strings.HasPrefix(msg.Text, "Hello Asha,\n\n") ||
		!strings.Contains(msg.Text, "https://snip.example/reset#token="+token) ||
		!strings.Contains(msg.Text, "\n\nIt works once, for one hour.\n\n") ||
		!strings.Contains(msg.Text, "\n\nIf this wasn't you, ignore this email. Your password stays the same.\n\nSnip\n") {
		t.Fatalf("unexpected body:\n%s", msg.Text)
	}
	// A weak password must not use up the token.
	bad := request(t, a, "POST", "/api/password/reset", `{"token":"`+token+`","password":"short"}`, "", nil, 400)
	if errorText(t, bad) != "Use a password between 8 and 72 bytes." {
		t.Fatalf("unexpected weak password error: %s", bad.Body)
	}
	reset := request(t, a, "POST", "/api/password/reset", `{"token":"`+token+`","password":"new-password"}`, "", nil, 204)
	expiredCookie := false
	for _, cookie := range reset.Result().Cookies() {
		if cookie.Name == "refresh" && cookie.MaxAge < 0 {
			expiredCookie = true
		}
	}
	if !expiredCookie {
		t.Fatal("refresh cookie was not expired")
	}
	// The old password stops working, the new one works, and old sessions are gone.
	request(t, a, "POST", "/api/login", `{"email":"`+email+`","password":"`+testPassword+`"}`, "", nil, 401)
	request(t, a, "POST", "/api/login", `{"email":"`+email+`","password":"new-password"}`, "", nil, 200)
	request(t, a, "POST", "/api/refresh", "", "", firstCookie, 401)
	request(t, a, "POST", "/api/refresh", "", "", secondCookie, 401)
	// A used token cannot be used again.
	reuse := request(t, a, "POST", "/api/password/reset", `{"token":"`+token+`","password":"another-password"}`, "", nil, 400)
	if errorText(t, reuse) != "This link no longer works. Ask for a new one." {
		t.Fatalf("unexpected reuse error: %s", reuse.Body)
	}
}

func TestForgotUnknownEmail(t *testing.T) {
	a := testApp(t)
	sender := &fakeSender{}
	a.UseMail(sender, "https://snip.example")
	w := request(t, a, "POST", "/api/password/forgot", `{"email":"nobody@example.org"}`, "", nil, 204)
	if w.Body.Len() != 0 {
		t.Fatalf("204 has body: %q", w.Body)
	}
	a.Wait()
	if len(sender.messages()) != 0 {
		t.Fatalf("unknown email sent mail: %+v", sender.messages())
	}
}

func TestForgotExpiredToken(t *testing.T) {
	a := testApp(t)
	sender := &fakeSender{}
	a.UseMail(sender, "https://snip.example")
	_, email := newAccount(t, a)
	token := forgotToken(t, a, sender, email)
	if _, err := a.db.Exec("UPDATE password_resets SET expires_at=now()-interval '1 minute' WHERE token_hash=$1", tokenHash(token)); err != nil {
		t.Fatal(err)
	}
	w := request(t, a, "POST", "/api/password/reset", `{"token":"`+token+`","password":"new-password"}`, "", nil, 400)
	if errorText(t, w) != "This link no longer works. Ask for a new one." {
		t.Fatalf("unexpected expired error: %s", w.Body)
	}
}

func TestResetConcurrentUse(t *testing.T) {
	a := testApp(t)
	sender := &fakeSender{}
	a.UseMail(sender, "https://snip.example")
	_, email := newAccount(t, a)
	token := forgotToken(t, a, sender, email)
	const attempts = 2
	results := make(chan int, attempts)
	handler := a.Routes()
	for i := range attempts {
		go func(i int) {
			body := fmt.Sprintf(`{"token":%q,"password":"new-password-%d"}`, token, i)
			r := httptest.NewRequest("POST", "/api/password/reset", strings.NewReader(body))
			r.Header.Set("Content-Type", "application/json")
			w := httptest.NewRecorder()
			handler.ServeHTTP(w, r)
			results <- w.Code
		}(i)
	}
	ok, failed := 0, 0
	for range attempts {
		switch <-results {
		case 204:
			ok++
		case 400:
			failed++
		default:
			t.Fatal("unexpected status")
		}
	}
	if ok != 1 || failed != 1 {
		t.Fatalf("ok=%d failed=%d", ok, failed)
	}
}

func TestForgotLimits(t *testing.T) {
	a := testApp(t)
	sender := &fakeSender{}
	a.UseMail(sender, "https://snip.example")
	unknown := "nobody" + randomString(8) + "@example.org"
	for range resetEmailLimit {
		request(t, a, "POST", "/api/password/forgot", `{"email":"`+unknown+`"}`, "", nil, 204)
	}
	w := request(t, a, "POST", "/api/password/forgot", `{"email":"`+unknown+`"}`, "", nil, 429)
	if w.Header().Get("Retry-After") == "" || !strings.HasPrefix(errorText(t, w), "Too many reset emails. Try again in ") {
		t.Fatalf("unexpected limit answer: %v %s", w.Header(), w.Body)
	}
	a.Wait()
	// A known email gets the same per-email limit.
	_, email := newAccount(t, a)
	for range resetEmailLimit {
		request(t, a, "POST", "/api/password/forgot", `{"email":"`+email+`"}`, "", nil, 204)
	}
	request(t, a, "POST", "/api/password/forgot", `{"email":"`+email+`"}`, "", nil, 429)
	a.Wait()
}

func TestForgotAddressLimit(t *testing.T) {
	a := testApp(t)
	sender := &fakeSender{}
	a.UseMail(sender, "https://snip.example")
	for i := range resetAddressLimit {
		email := fmt.Sprintf("nobody%d@example.org", i)
		request(t, a, "POST", "/api/password/forgot", `{"email":"`+email+`"}`, "", nil, 204)
	}
	w := request(t, a, "POST", "/api/password/forgot", `{"email":"last@example.org"}`, "", nil, 429)
	if !strings.HasPrefix(errorText(t, w), "Too many reset emails. Try again in ") {
		t.Fatalf("unexpected answer: %s", w.Body)
	}
	a.Wait()
}

func TestForgotIgnoresHost(t *testing.T) {
	a := testApp(t)
	sender := &fakeSender{}
	a.UseMail(sender, "https://snip.example")
	_, email := newAccount(t, a)
	r := httptest.NewRequest("POST", "/api/password/forgot", strings.NewReader(`{"email":"`+email+`"}`))
	r.Header.Set("Content-Type", "application/json")
	r.Host = "evil.example"
	r.Header.Set("X-Forwarded-Host", "evil.example")
	w := httptest.NewRecorder()
	a.Routes().ServeHTTP(w, r)
	if w.Code != 204 {
		t.Fatalf("status %d: %s", w.Code, w.Body)
	}
	a.Wait()
	msgs := sender.messages()
	if len(msgs) != 1 {
		t.Fatalf("sent %d mails", len(msgs))
	}
	if strings.Contains(msgs[0].Text, "evil.example") || !strings.Contains(msgs[0].Text, "https://snip.example/reset#token=") {
		t.Fatalf("link used the request host:\n%s", msgs[0].Text)
	}
}

func TestForgotNoSender(t *testing.T) {
	a := testApp(t)
	w := request(t, a, "POST", "/api/password/forgot", `{"email":"nobody@example.org"}`, "", nil, 503)
	if errorText(t, w) != "Password reset by email isn’t set up on this server." {
		t.Fatalf("unexpected answer: %s", w.Body)
	}
}

func TestEmailChangeClearsReset(t *testing.T) {
	a := testApp(t)
	sender := &fakeSender{}
	a.UseMail(sender, "https://snip.example")
	w, email := newAccount(t, a)
	token := forgotToken(t, a, sender, email)
	next := "new-" + email
	t.Cleanup(func() { a.db.Exec("DELETE FROM users WHERE email=$1", next) })
	form, _ := json.Marshal(map[string]string{
		"firstName": "Asha", "lastName": "Rai", "email": next, "password": testPassword})
	request(t, a, "PUT", "/api/account", string(form), access(t, w), nil, 200)
	used := request(t, a, "POST", "/api/password/reset", `{"token":"`+token+`","password":"new-password"}`, "", nil, 400)
	if errorText(t, used) != "This link no longer works. Ask for a new one." {
		t.Fatalf("pending token survived the email change: %s", used.Body)
	}
}

func TestPasswordChangeClearsReset(t *testing.T) {
	a := testApp(t)
	sender := &fakeSender{}
	a.UseMail(sender, "https://snip.example")
	w, email := newAccount(t, a)
	token := forgotToken(t, a, sender, email)
	request(t, a, "PUT", "/api/account/password",
		`{"current":"`+testPassword+`","password":"new-password"}`, access(t, w), w.Result().Cookies()[0], 204)
	used := request(t, a, "POST", "/api/password/reset", `{"token":"`+token+`","password":"other-password"}`, "", nil, 400)
	if errorText(t, used) != "This link no longer works. Ask for a new one." {
		t.Fatalf("pending token survived the password change: %s", used.Body)
	}
}
