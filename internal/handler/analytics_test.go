package handler

import (
	"encoding/json"
	"shortener/internal/model"
	"testing"
)

func TestAnalytics(t *testing.T) {
	a := testApp(t)
	_, owner := registerTestUser(t, a)
	token := access(t, owner)
	code := ownedLink(t, a, token)
	second := ownedLink(t, a, token)
	_, other := registerTestUser(t, a)
	otherToken := access(t, other)
	const path = "/api/analytics?days=7"
	read := func(auth, extra string) model.Analytics {
		t.Helper()
		res := request(t, a, "GET", path+extra, "", auth, nil, 200)
		var data model.Analytics
		if err := json.Unmarshal(res.Body.Bytes(), &data); err != nil {
			t.Fatal(err)
		}
		return data
	}
	request(t, a, "GET", path, "", "", nil, 401)
	request(t, a, "GET", "/api/analytics?days=45", "", token, nil, 400)
	request(t, a, "GET", path+"&code="+code, "", otherToken, nil, 404)
	request(t, a, "GET", "/s/"+code+"?utm_source=launch", "", "", nil, 302)
	request(t, a, "GET", "/s/"+second, "", "", nil, 302)
	_, err := a.db.Exec(`INSERT INTO click_events(code,clicked_at,referrer,source,campaign,device,browser,os,automated)
 VALUES ($1,now()-interval '8 days','','','','Desktop','Firefox','Linux',false),($1,now(),'','','','Unknown','Unknown','Unknown',true)`, code)
	if err != nil {
		t.Fatal(err)
	}
	all := read(token, "")
	if all.Total != 3 || all.Previous != 1 || len(all.Daily) != 7 || all.Daily[6] != 3 || len(all.Recent) != 3 {
		t.Fatalf("%+v", all)
	}
	one := read(token, "&code="+code+"&excludeBots=true")
	if len(one.Recent) != 1 || one.Recent[0].Time.Location().String() != "UTC" {
		t.Fatal("expected UTC click timestamps")
	}
	if one.Total != 1 || len(one.Recent) != 1 || one.Recent[0].Source != "launch" || one.Breakdown["sources"][0].Name != "launch" {
		t.Fatalf("%+v", one)
	}
	empty := read(otherToken, "")
	if empty.Total != 0 || empty.Previous != 0 || len(empty.Recent) != 0 {
		t.Fatal("analytics leaked across accounts")
	}
}
