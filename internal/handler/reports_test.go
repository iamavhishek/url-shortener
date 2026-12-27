package handler

import (
	"context"
	"encoding/json"
	"net/http/httptest"
	"strings"
	"testing"

	"shortener/internal/model"
)

func reportBody(link, reason, details string) string {
	body, _ := json.Marshal(map[string]string{"link": link, "reason": reason, "details": details})
	return string(body)
}

func TestCodeFrom(t *testing.T) {
	for _, test := range []struct{ in, want string }{
		{"abc123", "abc123"},
		{"  abc123  ", "abc123"},
		{"abc123/", "abc123"},
		{"abc123?utm_source=x", "abc123"},
		{"abc123#top", "abc123"},
		{"snip.example.com/abc123", "abc123"},
		{"snip.example.com/abc123?x=1#y", "abc123"},
		{"https://snip.example.com/abc123", "abc123"},
		{"http://snip.example.com/abc123/", "abc123"},
		{"https://snip.example.com/s/abc123", "abc123"},
		{"https://snip.example.com/s/abc123?x=1#y", "abc123"},
		{" https://other.example/s/abc123/ ", "abc123"},
		{"https://snip.example.com/", ""},
		{"https://snip.example.com", ""},
		{"snip.example.com/", ""},
		{"", ""},
		{"   ", ""},
		{"not a link", ""},
		{"https://snip.example.com/s/", ""},
		{"https://other.example/news/launch", ""},
		{"https://localhost/", ""},
	} {
		if got := codeFrom(test.in); got != test.want {
			t.Errorf("codeFrom(%q) = %q, want %q", test.in, got, test.want)
		}
	}
}

func TestReportLink(t *testing.T) {
	a := testApp(t)
	code := guestLink(t, a, "")
	for _, link := range []string{
		code,
		"example.com/" + code,
		"https://example.com/" + code,
		"https://example.com/s/" + code + "/?x=1#top",
	} {
		request(t, a, "POST", "/api/reports", reportBody(link, "phishing", "  stolen login  "), "", nil, 204)
	}
	var count int
	if err := a.db.QueryRow("SELECT count(*) FROM reports WHERE code=$1", code).Scan(&count); err != nil || count != 4 {
		t.Fatalf("reports = %d: %v", count, err)
	}
	var reason, details string
	if err := a.db.QueryRow("SELECT reason, details FROM reports WHERE code=$1 ORDER BY id LIMIT 1", code).Scan(&reason, &details); err != nil || reason != "phishing" || details != "stolen login" {
		t.Fatalf("stored report = %q %q: %v", reason, details, err)
	}
}

func TestReportBadInput(t *testing.T) {
	a := testApp(t)
	code := guestLink(t, a, "")

	w := request(t, a, "POST", "/api/reports", reportBody("https://example.com/", "phishing", ""), "", nil, 400)
	if errorText(t, w) != "Enter a Snip link, such as example.com/abc123." {
		t.Fatalf("unexpected link error: %s", w.Body)
	}
	a.UsePublicURL("https://snip.example.org")
	w = request(t, a, "POST", "/api/reports", reportBody("https://example.com/", "phishing", ""), "", nil, 400)
	if errorText(t, w) != "Enter a Snip link, such as snip.example.org/abc123." {
		t.Fatalf("unexpected public link error: %s", w.Body)
	}
	for _, reason := range []string{"", "PHISHING", "unknown"} {
		w = request(t, a, "POST", "/api/reports", reportBody(code, reason, ""), "", nil, 400)
		if errorText(t, w) != "Choose a reason." {
			t.Fatalf("unexpected reason error %q: %s", reason, w.Body)
		}
	}
	w = request(t, a, "POST", "/api/reports", reportBody(code, "spam", strings.Repeat("é", 1001)), "", nil, 400)
	if errorText(t, w) != "Use up to 1,000 characters for the details." {
		t.Fatalf("unexpected details error: %s", w.Body)
	}
	// Exactly 1,000 characters is allowed.
	request(t, a, "POST", "/api/reports", reportBody(code, "spam", strings.Repeat("é", 1000)), "", nil, 204)
}

func TestReportUnknownLink(t *testing.T) {
	a := testApp(t)
	w := request(t, a, "POST", "/api/reports", reportBody(randomString(12), "spam", ""), "", nil, 404)
	if errorText(t, w) != "We can’t find that link. Check the address and try again." {
		t.Fatalf("unexpected unknown link error: %s", w.Body)
	}
}

func TestReportLimit(t *testing.T) {
	a := testApp(t)
	code := guestLink(t, a, "")
	// Bad input is refused before it takes a place in the limit.
	for range reportLimit + 1 {
		request(t, a, "POST", "/api/reports", reportBody("https://example.com/", "spam", ""), "", nil, 400)
		request(t, a, "POST", "/api/reports", reportBody(code, "nope", ""), "", nil, 400)
	}
	for range reportLimit {
		request(t, a, "POST", "/api/reports", reportBody(code, "spam", ""), "", nil, 204)
	}
	w := request(t, a, "POST", "/api/reports", reportBody(code, "spam", ""), "", nil, 429)
	if w.Header().Get("Retry-After") == "" || !strings.HasPrefix(errorText(t, w), "Too many reports. Try again in ") {
		t.Fatalf("unexpected limit answer: %v %s", w.Header(), w.Body)
	}
	// Another address is unaffected.
	r := httptest.NewRequest("POST", "/api/reports", strings.NewReader(reportBody(code, "spam", "")))
	r.RemoteAddr = "198.51.100.8:1234"
	r.Header.Set("Content-Type", "application/json")
	other := httptest.NewRecorder()
	a.Routes().ServeHTTP(other, r)
	if other.Code != 204 {
		t.Fatalf("other address got %d: %s", other.Code, other.Body)
	}
}

func TestLinkNotice(t *testing.T) {
	a := testApp(t)
	w := request(t, a, "GET", "/"+randomString(12), "", "", nil, 404)
	if w.Header().Get("Content-Type") != "text/html; charset=utf-8" || w.Header().Get("Cache-Control") != "no-store" {
		t.Fatalf("unexpected headers: %v", w.Header())
	}
	if !strings.Contains(w.Body.String(), "This link doesn’t exist") || !strings.Contains(w.Body.String(), "Check the address for typing mistakes") {
		t.Fatalf("unexpected notice: %s", w.Body)
	}
	request(t, a, "GET", "/s/"+randomString(12), "", "", nil, 404)
}

func TestReservedAlias(t *testing.T) {
	a := testApp(t)
	for _, alias := range []string{"login", "LOGIN", "api", "Docs", "privacy"} {
		w := request(t, a, "POST", "/api/links", `{"url":"https://example.org/","alias":"`+alias+`"}`, "", nil, 409)
		if errorText(t, w) != "That alias is taken. Try another one." {
			t.Fatalf("unexpected reserved alias error for %q: %s", alias, w.Body)
		}
	}
}

func TestPublicURL(t *testing.T) {
	a := testApp(t)
	a.UsePublicURL("https://snip.example.com/")
	_, owner := registerTestUser(t, a)
	token := access(t, owner)
	key := newKey(t, a, token, "pub")
	w := request(t, a, "POST", "/api/v1/links", `{"url":"https://example.org/"}`, key.Key, nil, 201)
	var link struct {
		Code     string `json:"code"`
		ShortURL string `json:"shortUrl"`
	}
	if err := json.Unmarshal(w.Body.Bytes(), &link); err != nil {
		t.Fatal(err)
	}
	if link.ShortURL != "https://snip.example.com/"+link.Code {
		t.Fatalf("shortUrl = %q", link.ShortURL)
	}
	// A link with a reserved code made before the rule still uses /s/.
	if _, err := a.db.Exec("UPDATE links SET code='login' WHERE code=$1", link.Code); err != nil {
		t.Fatal(err)
	}
	got := request(t, a, "GET", "/api/v1/links/login", "", key.Key, nil, 200)
	var old struct {
		ShortURL string `json:"shortUrl"`
	}
	if err := json.Unmarshal(got.Body.Bytes(), &old); err != nil {
		t.Fatal(err)
	}
	if old.ShortURL != "https://snip.example.com/s/login" {
		t.Fatalf("reserved shortUrl = %q", old.ShortURL)
	}
}

func TestBlockedLink(t *testing.T) {
	a := testApp(t)
	_, owner := registerTestUser(t, a)
	token := access(t, owner)
	code := "blk-" + randomString(8)
	request(t, a, "POST", "/api/links", `{"url":"https://example.org/","alias":"`+code+`"}`, token, nil, 201)
	request(t, a, "GET", "/"+code, "", "", nil, 302)
	var clicksBefore int
	if err := a.db.QueryRow("SELECT clicks FROM links WHERE code=$1", code).Scan(&clicksBefore); err != nil || clicksBefore != 1 {
		t.Fatalf("clicks before block = %d: %v", clicksBefore, err)
	}

	request(t, a, "POST", "/api/reports", reportBody(code, "malware", "bad"), "", nil, 204)
	if err := a.repos.Reports.Block(context.Background(), code); err != nil {
		t.Fatal(err)
	}
	open, err := a.repos.Reports.ListOpen(context.Background())
	if err != nil {
		t.Fatal(err)
	}
	for _, item := range open {
		if item.Code == code {
			t.Fatal("block did not close the report")
		}
	}

	get := request(t, a, "GET", "/"+code, "", "", nil, 410)
	if get.Header().Get("Content-Type") != "text/html; charset=utf-8" || get.Header().Get("Cache-Control") != "no-store" {
		t.Fatalf("unexpected headers: %v", get.Header())
	}
	if !strings.Contains(get.Body.String(), "This link was blocked") || !strings.Contains(get.Body.String(), "reported as harmful") {
		t.Fatalf("unexpected notice: %s", get.Body)
	}
	request(t, a, "HEAD", "/"+code, "", "", nil, 410)
	request(t, a, "GET", "/s/"+code, "", "", nil, 410)
	var clicks int
	if err := a.db.QueryRow("SELECT clicks FROM links WHERE code=$1", code).Scan(&clicks); err != nil || clicks != clicksBefore {
		t.Fatalf("blocked link recorded a click: %d, %v", clicks, err)
	}
	var events int
	if err := a.db.QueryRow("SELECT count(*) FROM click_events WHERE code=$1", code).Scan(&events); err != nil || events != 1 {
		t.Fatalf("blocked link recorded an event: %d, %v", events, err)
	}

	list := request(t, a, "GET", "/api/links", "", token, nil, 200)
	var links []model.Link
	if err := json.Unmarshal(list.Body.Bytes(), &links); err != nil || len(links) != 1 || !links[0].Blocked {
		t.Fatalf("owner cannot see blocked flag: %s", list.Body)
	}
	key := newKey(t, a, token, "mod")
	got := request(t, a, "GET", "/api/v1/links/"+code, "", key.Key, nil, 200)
	var one model.Link
	if err := json.Unmarshal(got.Body.Bytes(), &one); err != nil || !one.Blocked {
		t.Fatalf("v1 does not show blocked flag: %s", got.Body)
	}

	refused := request(t, a, "DELETE", "/api/links/"+code, "", token, nil, 403)
	if errorText(t, refused) != "This link was blocked and can’t be deleted." {
		t.Fatalf("unexpected delete refusal: %s", refused.Body)
	}
	refused = request(t, a, "DELETE", "/api/v1/links/"+code, "", key.Key, nil, 403)
	if errorText(t, refused) != "This link was blocked and can’t be deleted." {
		t.Fatalf("unexpected v1 delete refusal: %s", refused.Body)
	}
	again := request(t, a, "POST", "/api/links", `{"url":"https://example.org/","alias":"`+code+`"}`, token, nil, 409)
	if errorText(t, again) != "That alias is taken. Try another one." {
		t.Fatalf("unexpected alias reuse answer: %s", again.Body)
	}

	server := httptest.NewServer(a.Routes())
	defer server.Close()
	session := connect(t, server, newMCPKey(t, a, token, model.AccessFull).Key)
	if text := call(t, session, "delete_link", map[string]any{"code": code}, nil); text != "This link was blocked and can’t be deleted." {
		t.Fatalf("unexpected MCP delete refusal: %s", text)
	}

	if err := a.repos.Reports.Unblock(context.Background(), code); err != nil {
		t.Fatal(err)
	}
	request(t, a, "GET", "/"+code, "", "", nil, 302)

	request(t, a, "POST", "/api/reports", reportBody(code, "spam", ""), "", nil, 204)
	if err := a.repos.Reports.Dismiss(context.Background(), code); err != nil {
		t.Fatal(err)
	}
	open, err = a.repos.Reports.ListOpen(context.Background())
	if err != nil {
		t.Fatal(err)
	}
	for _, item := range open {
		if item.Code == code {
			t.Fatal("dismiss did not close the report")
		}
	}
	request(t, a, "GET", "/"+code, "", "", nil, 302)
	request(t, a, "DELETE", "/api/links/"+code, "", token, nil, 204)
}
