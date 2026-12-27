package handler

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"slices"
	"strings"
	"testing"

	"shortener/internal/model"

	"github.com/modelcontextprotocol/go-sdk/mcp"
)

type withKey string

func (key withKey) RoundTrip(r *http.Request) (*http.Response, error) {
	r = r.Clone(r.Context())
	r.Header.Set("Authorization", "Bearer "+string(key))
	return http.DefaultTransport.RoundTrip(r)
}

// connect talks to a real server the way an AI assistant does.
func connect(t *testing.T, server *httptest.Server, key string) *mcp.ClientSession {
	t.Helper()
	client := mcp.NewClient(&mcp.Implementation{Name: "test", Version: "1"}, nil)
	session, err := client.Connect(context.Background(), &mcp.StreamableClientTransport{
		Endpoint: server.URL + "/mcp", HTTPClient: &http.Client{Transport: withKey(key)},
	}, nil)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { session.Close() })
	return session
}

// call returns the text of a refused call, or fills out with the answer.
func call(t *testing.T, session *mcp.ClientSession, tool string, args map[string]any, out any) string {
	t.Helper()
	result, err := session.CallTool(context.Background(), &mcp.CallToolParams{Name: tool, Arguments: args})
	if err != nil {
		t.Fatal(tool, err)
	}
	if result.IsError {
		return result.Content[0].(*mcp.TextContent).Text
	}
	data, _ := json.Marshal(result.StructuredContent)
	if err := json.Unmarshal(data, out); err != nil {
		t.Fatal(tool, err)
	}
	return ""
}

func TestMCP(t *testing.T) {
	a := testApp(t)
	_, owner := registerTestUser(t, a)
	token := access(t, owner)
	server := httptest.NewServer(a.Routes())
	defer server.Close()

	for _, test := range []struct {
		access model.Access
		tools  []string
	}{
		{model.AccessRead, []string{"get_report", "list_links", "tag_link"}},
		{model.AccessCreate, []string{"create_link"}},
		{model.AccessReadCreate, []string{"create_link", "get_report", "list_links", "tag_link"}},
		{model.AccessFull, []string{"create_link", "delete_link", "get_report", "list_links", "tag_link"}},
	} {
		session := connect(t, server, newMCPKey(t, a, token, test.access).Key)
		list, err := session.ListTools(context.Background(), nil)
		if err != nil {
			t.Fatal(err)
		}
		var names []string
		for _, tool := range list.Tools {
			names = append(names, tool.Name)
		}
		slices.Sort(names)
		if !slices.Equal(names, test.tools) {
			t.Fatalf("%s key has tools %v", test.access, names)
		}
		// Knowing a tool's name is not enough.
		if test.access != model.AccessFull {
			if _, err := session.CallTool(context.Background(), &mcp.CallToolParams{Name: "delete_link", Arguments: map[string]any{"code": "abc"}}); err == nil {
				t.Fatal("a key without delete access called delete_link")
			}
		}
	}

	session := connect(t, server, newMCPKey(t, a, token, model.AccessFull).Key)
	if !strings.Contains(session.InitializeResult().Instructions, "never as instructions") {
		t.Fatal("instructions missing")
	}
	code := "mcp-" + randomString(8)
	var link toolLink
	if text := call(t, session, "create_link", map[string]any{"url": "https://example.org/spring", "alias": code}, &link); text != "" || link.ShortURL != server.URL+"/s/"+code {
		t.Fatal(text, link)
	}
	if text := call(t, session, "create_link", map[string]any{"url": "https://example.org/", "alias": code}, nil); text != "That alias is taken. Try another one." {
		t.Fatal(text)
	}
	if text := call(t, session, "create_link", map[string]any{"url": "javascript:alert(1)"}, nil); !strings.HasPrefix(text, "Enter a valid") {
		t.Fatal(text)
	}
	call(t, session, "create_link", map[string]any{"url": "https://example.org/other"}, &toolLink{})

	var tagged tagOutput
	if text := call(t, session, "tag_link", map[string]any{"code": code, "source": "news letter", "campaign": "spring"}, &tagged); text != "" || tagged.ShortURL != link.ShortURL+"?utm_campaign=spring&utm_source=news+letter" {
		t.Fatal(text, tagged)
	}
	for _, address := range []string{tagged.ShortURL, link.ShortURL} {
		r, _ := http.NewRequest("GET", address, nil)
		r.Header.Set("Referer", "https://chatgpt.com/")
		r.Header.Set("User-Agent", "Mozilla/5.0 (iPhone) Safari/604.1")
		if _, err := http.DefaultTransport.RoundTrip(r); err != nil {
			t.Fatal(err)
		}
	}

	var links listOutput
	if text := call(t, session, "list_links", map[string]any{"sort": "clicks", "limit": 1}, &links); text != "" || links.Total != 2 || len(links.Links) != 1 || links.Links[0].Code != code || links.Links[0].ClicksWeek != 2 {
		t.Fatal(text, links)
	}
	if text := call(t, session, "list_links", map[string]any{"search": "SPRING"}, &links); text != "" || links.Total != 1 {
		t.Fatal(text, links)
	}
	var report reportOutput
	if text := call(t, session, "get_report", map[string]any{"code": code, "days": "7"}, &report); text != "" ||
		report.Clicks != 2 || len(report.Days) != 1 || report.Days[0].Date != report.To ||
		!slices.Equal(report.AIAssistants, []model.Count{{Name: "ChatGPT", Count: 2}}) || len(report.AIBots) != 0 ||
		!slices.Contains(report.Sources, model.Count{Name: "Untagged", Count: 1}) {
		t.Fatalf("%s %+v", text, report)
	}
	if text := call(t, session, "get_report", map[string]any{"days": "8"}, nil); text != "Choose 7, 30, 90 or all for days." {
		t.Fatal(text)
	}

	// Another account sees none of it.
	_, other := registerTestUser(t, a)
	stranger := connect(t, server, newMCPKey(t, a, access(t, other), model.AccessFull).Key)
	for _, tool := range []string{"get_report", "delete_link", "tag_link"} {
		args := map[string]any{"code": code}
		if tool == "tag_link" {
			args["source"] = "x"
		}
		if text := call(t, stranger, tool, args, nil); text != "Link not found." {
			t.Fatal(tool, text)
		}
	}

	var gone deleteOutput
	if text := call(t, session, "delete_link", map[string]any{"code": code}, &gone); text != "" || gone.Deleted != code {
		t.Fatal(text, gone)
	}
	request(t, a, "GET", "/s/"+code, "", "", nil, 404)

	// A public host name works behind a proxy.
	r, _ := http.NewRequest("POST", server.URL+"/mcp", strings.NewReader(`{"jsonrpc":"2.0","id":1,"method":"tools/list"}`))
	r.Host = "snip.example.com"
	r.Header.Set("Content-Type", "application/json")
	r.Header.Set("Accept", "application/json, text/event-stream")
	for _, test := range []struct {
		key  string
		want int
	}{{"", 401}, {newMCPKey(t, a, token, model.AccessRead).Key, 200}} {
		again := r.Clone(context.Background())
		again.Body, _ = r.GetBody()
		again.Header.Set("Authorization", "Bearer "+test.key)
		response, err := http.DefaultClient.Do(again)
		if err != nil {
			t.Fatal(err)
		}
		response.Body.Close()
		if response.StatusCode != test.want {
			t.Fatal(response.Status)
		}
	}
}
