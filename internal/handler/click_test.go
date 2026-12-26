package handler

import (
	"encoding/json"
	"github.com/oschwald/maxminddb-golang"
	"net/http/httptest"
	"os"
	"shortener/internal/model"
	"testing"
)

func ownedLink(t *testing.T, a *testEnv, token string) string {
	t.Helper()
	w := request(t, a, "POST", "/api/links", `{"url":"https://example.org/"}`, token, nil, 201)
	var item model.Link
	if err := json.Unmarshal(w.Body.Bytes(), &item); err != nil {
		t.Fatal(err)
	}
	return item.Code
}

func TestClickEvents(t *testing.T) {
	a := testApp(t)
	_, owner := registerTestUser(t, a)
	token := access(t, owner)
	code := ownedLink(t, a, token)
	path := "/s/" + code + "?utm_source=newsletter&utm_campaign=launch"
	r := httptest.NewRequest("GET", path, nil)
	r.Header.Set("Referer", "https://www.example.com/private?secret=123")
	r.Header.Set("User-Agent", "Mozilla/5.0 (iPhone) Mobile Safari/604.1")
	w := httptest.NewRecorder()
	a.Routes().ServeHTTP(w, r)
	if w.Code != 302 || w.Header().Get("Location") != "https://example.org/" {
		t.Fatal(w.Code)
	}
	request(t, a, "HEAD", path, "", "", nil, 302)
	var c model.Click
	err := a.db.QueryRow("SELECT referrer,source,campaign,device,browser,os,automated FROM click_events WHERE code=$1", code).Scan(&c.Referrer, &c.Source, &c.Campaign, &c.Device, &c.Browser, &c.OS, &c.Automated)
	if err != nil || c != (model.Click{Referrer: "example.com", Source: "newsletter", Campaign: "launch", Device: "Mobile", Browser: "Safari", OS: "iOS"}) {
		t.Fatal(c, err)
	}
	count := func(code string, want int) {
		var n int
		if err := a.db.QueryRow("SELECT count(*) FROM click_events WHERE code=$1", code).Scan(&n); err != nil || n != want {
			t.Fatal(n, err)
		}
	}
	count(code, 1)
	request(t, a, "DELETE", "/api/links/"+code, "", token, nil, 204)
	count(code, 0)
	guest := guestLink(t, a, "")
	request(t, a, "GET", "/s/"+guest, "", "", nil, 302)
	count(guest, 0)
}

func TestLocation(t *testing.T) {
	reader, err := maxminddb.Open("../../data/city.mmdb")
	if os.IsNotExist(err) {
		t.Skip("run scripts/geo.sh to test location data")
	}
	if err != nil {
		t.Fatal(err)
	}
	defer reader.Close()
	h := &Handler{}
	h.UseLocation(reader, false)
	r := httptest.NewRequest("GET", "/s/test", nil)
	r.RemoteAddr = "127.0.0.1:4321"
	r.Header.Set("X-Real-IP", "8.8.8.8")
	if h.location(r).Country != "" {
		t.Fatal("untrusted proxy header used")
	}
	h.UseLocation(reader, true)
	if got := h.location(r); got.Country == "" {
		t.Fatal("expected a public IP lookup")
	} else {
		t.Log(got)
	}
	r.Header.Set("X-Real-IP", "192.168.1.1")
	if h.location(r).Country != "" {
		t.Fatal("private address assigned a country")
	}
}
