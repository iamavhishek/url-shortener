package handler

import (
	"encoding/json"
	"strings"
	"testing"
)

func TestSignupValidation(t *testing.T) {
	a := &Handler{}
	valid := map[string]string{
		"firstName": "Asha", "lastName": "Rai", "email": "asha@example.org",
		"phone": "", "password": "test-password",
	}
	for _, c := range []struct{ field, value, want string }{
		{"firstName", "  ", "first name"},
		{"lastName", "\n", "last name"},
		{"firstName", strings.Repeat("न", maxName+1), "60 characters"},
		{"phone", "12345", "phone number"},
		{"phone", "call me maybe", "phone number"},
		{"phone", "+1234567890123456", "phone number"},
		{"email", "asha", "email address"},
		{"password", "short", "password"},
	} {
		form := map[string]string{}
		for key, value := range valid {
			form[key] = value
		}
		form[c.field] = c.value
		body, _ := json.Marshal(form)
		w := request(t, a, "POST", "/api/register", string(body), "", nil, 400)
		if !strings.Contains(w.Body.String(), c.want) {
			t.Errorf("%s %q answered %s", c.field, c.value, w.Body)
		}
	}
}

func TestSignupStoresPerson(t *testing.T) {
	a := testApp(t)
	email := "person" + strings.ToLower(randomString(8)) + "@example.org"
	t.Cleanup(func() { a.db.Exec("DELETE FROM users WHERE email=$1", email) })
	body := `{"firstName":" Mary  Ann ","lastName":"O'Neil","phone":"+977 (981) 234-5678","email":"` + email + `","password":"test-password"}`
	w := request(t, a, "POST", "/api/register", body, "", nil, 200)

	type person struct{ FirstName, LastName, Email string }
	want := person{"Mary Ann", "O'Neil", email}
	check := func(raw []byte) {
		t.Helper()
		var got person
		if err := json.Unmarshal(raw, &got); err != nil || got != want {
			t.Fatalf("got %+v, want %+v", got, want)
		}
	}
	check(w.Body.Bytes())
	check(request(t, a, "POST", "/api/refresh", "", "", w.Result().Cookies()[0], 200).Body.Bytes())
	login := `{"email":"` + email + `","password":"test-password"}`
	check(request(t, a, "POST", "/api/login", login, "", nil, 200).Body.Bytes())

	var phone string
	if err := a.db.QueryRow("SELECT phone FROM users WHERE email=$1", email).Scan(&phone); err != nil || phone != "+9779812345678" {
		t.Fatalf("stored phone %q, %v", phone, err)
	}

	// An account from before names were asked for.
	if _, err := a.db.Exec("UPDATE users SET first_name=DEFAULT,last_name=DEFAULT,phone=DEFAULT WHERE email=$1", email); err != nil {
		t.Fatal(err)
	}
	want = person{Email: email}
	check(request(t, a, "POST", "/api/login", login, "", nil, 200).Body.Bytes())
}
