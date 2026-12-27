package handler

import (
	"encoding/json"
	"fmt"
	"net/http"
	"net/http/httptest"
	"os"
	"strings"
	"testing"
	"time"

	"shortener/internal/model"
)

func newKeyFor(t *testing.T, a *testEnv, token string, access model.Access) createdKey {
	t.Helper()
	return newKeyOf(t, a, token, model.KeyAPI, access)
}

func newMCPKey(t *testing.T, a *testEnv, token string, access model.Access) createdKey {
	t.Helper()
	return newKeyOf(t, a, token, model.KeyMCP, access)
}

func newKeyOf(t *testing.T, a *testEnv, token string, kind model.KeyKind, access model.Access) createdKey {
	t.Helper()
	w := request(t, a, "POST", "/api/keys", fmt.Sprintf(`{"name":"test","kind":%q,"access":%q}`, kind, access), token, nil, 201)
	var key createdKey
	if err := json.Unmarshal(w.Body.Bytes(), &key); err != nil || key.Access != access {
		t.Fatalf("unexpected key %s: %v", w.Body, err)
	}
	return key
}

func TestAPIKeyScopes(t *testing.T) {
	a := testApp(t)
	_, owner := registerTestUser(t, a)
	token := access(t, owner)
	for _, test := range []struct {
		access              model.Access
		read, create, erase int
	}{
		{model.AccessRead, 200, 403, 403},
		{model.AccessCreate, 403, 201, 403},
		{model.AccessReadCreate, 200, 201, 403},
		{model.AccessFull, 200, 201, 204},
	} {
		code := ownedLink(t, a, token)
		key := newKeyFor(t, a, token, test.access).Key
		request(t, a, "GET", "/api/v1/links", "", key, nil, test.read)
		request(t, a, "GET", "/api/v1/links/"+code, "", key, nil, test.read)
		request(t, a, "GET", "/api/v1/analytics", "", key, nil, test.read)
		request(t, a, "POST", "/api/v1/links", `{"url":"https://example.org/"}`, key, nil, test.create)
		request(t, a, "DELETE", "/api/v1/links/"+code, "", key, nil, test.erase)
	}
	request(t, a, "POST", "/api/keys", `{"name":"test","access":"admin"}`, token, nil, 400)
	// Clients from before keys had an access get what they always got.
	if old := newKey(t, a, token, "old"); old.Access != model.AccessFull {
		t.Fatal("unexpected default access", old.Access)
	}
	var keys []model.APIKey
	list := request(t, a, "GET", "/api/keys", "", token, nil, 200)
	if err := json.Unmarshal(list.Body.Bytes(), &keys); err != nil || keys[0].Access != model.AccessFull || keys[4].Access != model.AccessRead {
		t.Fatalf("access missing from the list: %s", list.Body)
	}
}

func TestAPILimits(t *testing.T) {
	a := testApp(t)
	_, owner := registerTestUser(t, a)
	token := access(t, owner)
	first := newKeyFor(t, a, token, model.AccessReadCreate).Key
	second := newKeyFor(t, a, token, model.AccessReadCreate).Key
	id := userOf(t, a, first)

	// A refused link gives its place back.
	request(t, a, "POST", "/api/v1/links", `{"url":"bad"}`, first, nil, 400)
	if n := a.limits.windows[byCreate(id).key].count; n != 0 {
		t.Fatal("a refused link was counted", n)
	}
	for range createLimit {
		a.limits.take(time.Now(), byCreate(id))
	}
	w := request(t, a, "POST", "/api/v1/links", `{"url":"https://example.org/"}`, first, nil, 429)
	if w.Header().Get("Retry-After") == "" || !strings.HasPrefix(errorText(t, w), "Too many new links. Try again in ") {
		t.Fatalf("unexpected answer: %v %s", w.Header(), w.Body)
	}
	request(t, a, "GET", "/api/v1/links", "", first, nil, 200)

	for a.limits.take(time.Now(), byRequest(id)) == 0 {
	}
	// Another key of the same account does not help, but another account is free.
	request(t, a, "GET", "/api/v1/links", "", second, nil, 429)
	request(t, a, "POST", "/mcp", `{}`, second, nil, 429)
	_, other := registerTestUser(t, a)
	request(t, a, "GET", "/api/v1/links", "", newKeyFor(t, a, access(t, other), model.AccessRead).Key, nil, 200)
	a.DisableLimits()
	request(t, a, "GET", "/api/v1/links", "", first, nil, 200)
}

func userOf(t *testing.T, a *testEnv, key string) int64 {
	t.Helper()
	var id int64
	if err := a.db.QueryRow("SELECT user_id FROM api_keys WHERE key_hash=$1", tokenHash(key)).Scan(&id); err != nil {
		t.Fatal(err)
	}
	return id
}

func TestAIReport(t *testing.T) {
	a := testApp(t)
	_, owner := registerTestUser(t, a)
	token := access(t, owner)
	code := ownedLink(t, a, token)
	visit := func(agent, referrer string) {
		r := httptest.NewRequest("GET", "/s/"+code, nil)
		r.Header.Set("User-Agent", agent)
		r.Header.Set("Referer", referrer)
		a.Routes().ServeHTTP(httptest.NewRecorder(), r)
	}
	visit("Mozilla/5.0 (iPhone) Safari/604.1", "https://claude.ai/chat")
	visit("Mozilla/5.0 (iPhone) Safari/604.1", "https://claude.ai/chat")
	visit("Mozilla/5.0 (iPhone) Safari/604.1", "")
	visit("compatible; ClaudeBot/1.0", "")
	read := func(query string) model.Analytics {
		var report model.Analytics
		w := request(t, a, "GET", "/api/analytics"+query, "", token, nil, 200)
		if err := json.Unmarshal(w.Body.Bytes(), &report); err != nil {
			t.Fatal(err)
		}
		return report
	}
	report := read("")
	claude := func(items []model.Count, count int64) bool {
		return len(items) == 1 && items[0] == model.Count{Name: "Claude", Count: count}
	}
	if report.Total != 4 || !claude(report.Breakdown["assistants"], 2) || !claude(report.Breakdown["aiBots"], 1) {
		t.Fatalf("unexpected report: %+v", report)
	}
	if v := report.Recent[0]; v.AI != "Claude" || !v.Automated {
		t.Fatalf("unexpected latest click: %+v", v)
	}
	if without := read("?excludeBots=true"); without.Total != 3 || without.Breakdown["aiBots"] != nil || !claude(without.Breakdown["assistants"], 2) {
		t.Fatalf("unexpected report without bots: %+v", without)
	}
}

func TestAIMigrationMatchesSites(t *testing.T) {
	sql, err := os.ReadFile("../../migrations/000004_ai.up.sql")
	if err != nil {
		t.Fatal(err)
	}
	for host, name := range aiSites {
		if !strings.Contains(string(sql), "('"+host+"', '"+name+"')") {
			t.Errorf("%s is missing from the migration", host)
		}
	}
}

func TestOpenAPI(t *testing.T) {
	a := &Handler{}
	w := request(t, a, "GET", "/api/v1/openapi.json", "", "", nil, 200)
	var doc struct {
		Paths map[string]map[string]json.RawMessage
	}
	if err := json.Unmarshal(w.Body.Bytes(), &doc); err != nil {
		t.Fatal(err)
	}
	described := map[string]bool{}
	for path, methods := range doc.Paths {
		for method := range methods {
			if method != "parameters" {
				described[strings.ToUpper(method)+" /api/v1"+path] = true
			}
		}
	}
	source, err := os.ReadFile("routes.go")
	if err != nil {
		t.Fatal(err)
	}
	routes := 0
	for _, line := range strings.Split(string(source), "\n") {
		_, rest, ok := strings.Cut(line, `mux.HandleFunc("`)
		pattern, _, _ := strings.Cut(rest, `"`)
		if !ok || !strings.Contains(pattern, " /api/v1/") {
			continue
		}
		routes++
		if !described[pattern] {
			t.Errorf("%s is not in openapi.json", pattern)
		}
	}
	if routes != len(described) {
		t.Errorf("openapi.json describes %d routes, the server has %d", len(described), routes)
	}
	request(t, a, "GET", "/mcp", "", "", nil, http.StatusUnauthorized)
}
