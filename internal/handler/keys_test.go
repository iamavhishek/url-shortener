package handler

import (
	"bytes"
	"encoding/json"
	"net/http/httptest"
	"strconv"
	"strings"
	"testing"
	"time"

	"shortener/internal/model"
)

type createdKey struct {
	model.APIKey
	Key string `json:"key"`
}

func keyBody(name string) string {
	body, _ := json.Marshal(map[string]string{"name": name})
	return string(body)
}

func newKey(t *testing.T, a *testEnv, token, name string) createdKey {
	t.Helper()
	w := request(t, a, "POST", "/api/keys", keyBody(name), token, nil, 201)
	var key createdKey
	if err := json.Unmarshal(w.Body.Bytes(), &key); err != nil {
		t.Fatal(err)
	}
	if !strings.HasPrefix(key.Key, "snip_") || len(key.Key) <= 12 || key.Prefix != key.Key[:12] {
		t.Fatalf("unexpected key format: %+v", key)
	}
	return key
}

func errorText(t *testing.T, w *httptest.ResponseRecorder) string {
	t.Helper()
	var data struct{ Error string }
	if err := json.Unmarshal(w.Body.Bytes(), &data); err != nil {
		t.Fatal(err)
	}
	return data.Error
}

func TestAPIKeyLifecycle(t *testing.T) {
	a := testApp(t)
	_, owner := registerTestUser(t, a)
	token := access(t, owner)

	created := newKey(t, a, token, "  Deploy  ")
	if created.ID == 0 || created.Name != "Deploy" || created.Created.IsZero() || created.LastUsed != nil {
		t.Fatalf("unexpected key: %+v", created)
	}

	var row string
	if err := a.db.QueryRow("SELECT row_to_json(k)::text FROM api_keys k WHERE id=$1", created.ID).Scan(&row); err != nil {
		t.Fatal(err)
	}
	var stored []byte
	if err := a.db.QueryRow("SELECT key_hash FROM api_keys WHERE id=$1", created.ID).Scan(&stored); err != nil {
		t.Fatal(err)
	}
	if strings.Contains(row, created.Key) || !bytes.Equal(stored, tokenHash(created.Key)) {
		t.Fatal("expected only the raw key hash in the row")
	}

	list := request(t, a, "GET", "/api/keys", "", token, nil, 200)
	if strings.Contains(list.Body.String(), created.Key) {
		t.Fatal("key list leaked the secret")
	}
	var keys []model.APIKey
	if err := json.Unmarshal(list.Body.Bytes(), &keys); err != nil || len(keys) != 1 || keys[0].ID != created.ID || keys[0].LastUsed != nil {
		t.Fatalf("unexpected key list: %s", list.Body)
	}

	code := randomString(8)
	payload := `{"url":"https://example.org/","alias":"` + code + `"}`
	createdLink := request(t, a, "POST", "/api/v1/links", payload, created.Key, nil, 201)
	var link struct {
		model.Link
		ShortURL string `json:"shortUrl"`
	}
	if err := json.Unmarshal(createdLink.Body.Bytes(), &link); err != nil {
		t.Fatal(err)
	}
	if link.Code != code || link.ShortURL != "http://example.com/s/"+code {
		t.Fatalf("unexpected v1 link: %+v", link)
	}

	// Reading with the key works right after the timestamp write and when it is skipped.
	request(t, a, "GET", "/api/v1/links/"+code, "", created.Key, nil, 200)
	request(t, a, "GET", "/api/v1/links", "", created.Key, nil, 200)
	request(t, a, "GET", "/api/v1/analytics?days=7&code="+code, "", created.Key, nil, 200)

	var first time.Time
	if err := a.db.QueryRow("SELECT last_used_at FROM api_keys WHERE id=$1", created.ID).Scan(&first); err != nil || first.IsZero() {
		t.Fatalf("expected lastUsed to be set: %v", err)
	}
	// A busy key is not written on every request.
	request(t, a, "GET", "/api/v1/links", "", created.Key, nil, 200)
	var second time.Time
	if err := a.db.QueryRow("SELECT last_used_at FROM api_keys WHERE id=$1", created.ID).Scan(&second); err != nil {
		t.Fatal(err)
	}
	if !second.Equal(first) {
		t.Fatal("busy key timestamp was rewritten")
	}
	// After a minute the timestamp is updated again.
	if _, err := a.db.Exec("UPDATE api_keys SET last_used_at=now()-interval '2 minutes' WHERE id=$1", created.ID); err != nil {
		t.Fatal(err)
	}
	request(t, a, "GET", "/api/v1/links", "", created.Key, nil, 200)
	var third time.Time
	if err := a.db.QueryRow("SELECT last_used_at FROM api_keys WHERE id=$1", created.ID).Scan(&third); err != nil {
		t.Fatal(err)
	}
	if !third.After(first) {
		t.Fatal("idle key timestamp was not updated")
	}
	keys = nil
	used := request(t, a, "GET", "/api/keys", "", token, nil, 200)
	if err := json.Unmarshal(used.Body.Bytes(), &keys); err != nil || len(keys) != 1 || keys[0].LastUsed == nil {
		t.Fatalf("expected lastUsed in the list: %s", used.Body)
	}

	// https short links when the request is secure.
	a.secure = true
	secureLink := request(t, a, "POST", "/api/v1/links", `{"url":"https://example.org/"}`, created.Key, nil, 201)
	if err := json.Unmarshal(secureLink.Body.Bytes(), &link); err != nil {
		t.Fatal(err)
	}
	if link.ShortURL != "https://example.com/s/"+link.Code {
		t.Fatalf("unexpected secure shortUrl: %q", link.ShortURL)
	}
	a.secure = false

	// GET one and delete via v1.
	got := request(t, a, "GET", "/api/v1/links/"+code, "", created.Key, nil, 200)
	if err := json.Unmarshal(got.Body.Bytes(), &link); err != nil || link.Code != code || link.ShortURL == "" {
		t.Fatal("wrong link body")
	}
	request(t, a, "DELETE", "/api/v1/links/"+code, "", created.Key, nil, 204)
	request(t, a, "GET", "/api/v1/links/"+code, "", created.Key, nil, 404)

	// Delete the key; it stops working immediately.
	request(t, a, "DELETE", "/api/keys/0", "", token, nil, 404)
	request(t, a, "DELETE", "/api/keys/abc", "", token, nil, 404)
	request(t, a, "DELETE", "/api/keys/"+strconv.FormatInt(created.ID, 10), "", token, nil, 204)
	request(t, a, "DELETE", "/api/keys/"+strconv.FormatInt(created.ID, 10), "", token, nil, 404)
	request(t, a, "GET", "/api/v1/links", "", created.Key, nil, 401)
	empty := request(t, a, "GET", "/api/keys", "", token, nil, 200)
	if strings.TrimSpace(empty.Body.String()) != "[]" {
		t.Fatalf("expected empty key list, got %s", empty.Body)
	}
}

func TestAPIKeyAccess(t *testing.T) {
	a := testApp(t)
	_, owner := registerTestUser(t, a)
	ownerToken := access(t, owner)
	ownerKey := newKey(t, a, ownerToken, "owner")

	code := randomString(8)
	request(t, a, "POST", "/api/v1/links", `{"url":"https://example.org/","alias":"`+code+`"}`, ownerKey.Key, nil, 201)

	_, other := registerTestUser(t, a)
	otherToken := access(t, other)
	otherKey := newKey(t, a, otherToken, "other")

	// Another account's key cannot see, delete or analyze my link.
	list := request(t, a, "GET", "/api/v1/links", "", otherKey.Key, nil, 200)
	if strings.TrimSpace(list.Body.String()) != `{"links":[]}` {
		t.Fatalf("other account's list: %s", list.Body)
	}
	request(t, a, "GET", "/api/v1/links/"+code, "", otherKey.Key, nil, 404)
	request(t, a, "DELETE", "/api/v1/links/"+code, "", otherKey.Key, nil, 404)
	request(t, a, "GET", "/api/v1/analytics?code="+code, "", otherKey.Key, nil, 404)
	request(t, a, "DELETE", "/api/keys/"+strconv.FormatInt(ownerKey.ID, 10), "", otherToken, nil, 404)
	request(t, a, "GET", "/api/v1/links/"+code, "", ownerKey.Key, nil, 200)

	// API keys are not accepted on the dashboard API.
	for _, call := range []struct{ method, path, body string }{
		{"GET", "/api/links", ""},
		{"POST", "/api/links", `{"url":"https://example.org"}`},
		{"GET", "/api/analytics", ""},
		{"GET", "/api/keys", ""},
		{"POST", "/api/keys", `{"name":"x"}`},
		{"DELETE", "/api/keys/0", ""},
	} {
		request(t, a, call.method, call.path, call.body, ownerKey.Key, nil, 401)
	}

	// JWTs and missing keys are not accepted on v1.
	request(t, a, "GET", "/api/v1/links", "", ownerToken, nil, 401)
	request(t, a, "GET", "/api/v1/links", "", "", nil, 401)
	bad := request(t, a, "GET", "/api/v1/links", "", "snip_invalid", nil, 401)
	if errorText(t, bad) != "Use a valid API key." {
		t.Fatalf("unexpected v1 auth error: %s", bad.Body)
	}

	// Unknown v1 paths return JSON 404; known paths still return 405.
	missing := request(t, a, "GET", "/api/v1/nope", "", ownerKey.Key, nil, 404)
	if errorText(t, missing) != "Not found." {
		t.Fatalf("unexpected v1 404: %s", missing.Body)
	}
	request(t, a, "GET", "/api/v1", "", ownerKey.Key, nil, 404)
	request(t, a, "PUT", "/api/v1/links", "", ownerKey.Key, nil, 405)
	request(t, a, "POST", "/api/v1/analytics", "", ownerKey.Key, nil, 405)
	request(t, a, "PUT", "/api/links", "", ownerToken, nil, 405)
}

func TestAPIKeyValidationAndLimit(t *testing.T) {
	a := testApp(t)
	_, owner := registerTestUser(t, a)
	token := access(t, owner)

	for _, name := range []string{"", "   ", strings.Repeat("a", 61), strings.Repeat("é", 61)} {
		res := request(t, a, "POST", "/api/keys", keyBody(name), token, nil, 400)
		if errorText(t, res) != "Name the key with 1–60 characters." {
			t.Fatalf("unexpected name error for %q: %s", name, res.Body)
		}
	}
	longest := strings.Repeat("é", 60)
	created := newKey(t, a, token, longest)
	if created.Name != longest {
		t.Fatal("rune count rejected or trimmed a valid name")
	}
	for i := 1; i < 10; i++ {
		newKey(t, a, token, "key")
	}
	full := request(t, a, "POST", "/api/keys", keyBody("extra"), token, nil, 409)
	if errorText(t, full) != "You can have up to 10 keys. Delete one first." {
		t.Fatalf("unexpected limit error: %s", full.Body)
	}
	request(t, a, "DELETE", "/api/keys/"+strconv.FormatInt(created.ID, 10), "", token, nil, 204)
	newKey(t, a, token, "replacement")
}

func TestAPIKeyLimitConcurrent(t *testing.T) {
	a := testApp(t)
	body, owner := registerTestUser(t, a)
	token := access(t, owner)
	var creds credentials
	if err := json.Unmarshal([]byte(body), &creds); err != nil {
		t.Fatal(err)
	}
	for i := 0; i < 9; i++ {
		newKey(t, a, token, "key")
	}
	handler := a.Routes()
	const attempts = 5
	statuses := make(chan int, attempts)
	for i := 0; i < attempts; i++ {
		go func() {
			r := httptest.NewRequest("POST", "/api/keys", strings.NewReader(keyBody("race")))
			r.Header.Set("Content-Type", "application/json")
			r.Header.Set("Authorization", "Bearer "+token)
			w := httptest.NewRecorder()
			handler.ServeHTTP(w, r)
			statuses <- w.Code
		}()
	}
	created, limited := 0, 0
	for i := 0; i < attempts; i++ {
		switch code := <-statuses; code {
		case 201:
			created++
		case 409:
			limited++
		default:
			t.Fatalf("unexpected status %d", code)
		}
	}
	if created != 1 || limited != attempts-1 {
		t.Fatalf("created=%d limited=%d", created, limited)
	}
	var count int
	err := a.db.QueryRow(`SELECT count(*) FROM api_keys k JOIN users u ON u.id=k.user_id
 WHERE u.email=lower($1)`, creds.Email).Scan(&count)
	if err != nil || count != 10 {
		t.Fatalf("expected 10 keys, got %d: %v", count, err)
	}
}

func TestV1CreateValidation(t *testing.T) {
	a := testApp(t)
	_, owner := registerTestUser(t, a)
	token := access(t, owner)
	key := newKey(t, a, token, "dev")

	request(t, a, "POST", "/api/v1/links", `{"url":"javascript:alert(1)"}`, key.Key, nil, 400)
	request(t, a, "POST", "/api/v1/links", `{"url":"https://example.org","alias":"../"}`, key.Key, nil, 400)
	request(t, a, "POST", "/api/v1/links", `{not json`, key.Key, nil, 400)
	code := randomString(8)
	payload := `{"url":"https://example.org/","alias":"` + code + `"}`
	request(t, a, "POST", "/api/v1/links", payload, key.Key, nil, 201)
	conflict := request(t, a, "POST", "/api/v1/links", payload, key.Key, nil, 409)
	if errorText(t, conflict) != "That alias is taken. Try another one." {
		t.Fatalf("unexpected conflict: %s", conflict.Body)
	}
	request(t, a, "GET", "/api/v1/links/"+randomString(15), "", key.Key, nil, 404)
}

// A key works in one place only, so a leaked one opens less.
func TestKeyKinds(t *testing.T) {
	a := testApp(t)
	_, owner := registerTestUser(t, a)
	token := access(t, owner)
	api, assistant := newKeyFor(t, a, token, model.AccessFull), newMCPKey(t, a, token, model.AccessFull)
	if api.Kind != model.KeyAPI || assistant.Kind != model.KeyMCP || newKey(t, a, token, "old").Kind != model.KeyAPI {
		t.Fatal("wrong kind")
	}
	if !strings.HasPrefix(assistant.Key, assistant.Prefix) || !strings.HasPrefix(assistant.Prefix, "snip_mcp_") {
		t.Fatalf("unexpected prefix %q", assistant.Prefix)
	}
	request(t, a, "POST", "/api/keys", `{"name":"x","kind":"both"}`, token, nil, 400)

	request(t, a, "GET", "/api/v1/links", "", api.Key, nil, 200)
	refused := request(t, a, "GET", "/api/v1/links", "", assistant.Key, nil, 403)
	if !strings.Contains(errorText(t, refused), "Create an API key") {
		t.Fatalf("unhelpful answer: %s", refused.Body)
	}
	refused = request(t, a, "POST", "/mcp", `{"jsonrpc":"2.0","id":1,"method":"tools/list"}`, api.Key, nil, 403)
	if !strings.Contains(errorText(t, refused), "Create an MCP key") {
		t.Fatalf("unhelpful answer: %s", refused.Body)
	}

	// Each kind has its own limit of 10.
	for range 8 {
		newKey(t, a, token, "key")
	}
	request(t, a, "POST", "/api/keys", keyBody("extra"), token, nil, 409)
	newMCPKey(t, a, token, model.AccessRead)
}
