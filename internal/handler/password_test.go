package handler

import (
	"encoding/json"
	"strings"
	"testing"

	"golang.org/x/crypto/bcrypt"
)

func TestPasswordHash(t *testing.T) {
	hash := hashPassword("test-password")
	if !strings.HasPrefix(hash, "$argon2id$v=19$m=19456,t=2,p=1$") {
		t.Fatal("unexpected hash format", hash)
	}
	if hash == hashPassword("test-password") {
		t.Error("salt reused")
	}
	if !checkPassword(hash, "test-password") {
		t.Error("correct password rejected")
	}
	if checkPassword(hash, "wrong-password") {
		t.Error("wrong password accepted")
	}
	for _, bad := range []string{"", "text", "$argon2id$v=19$m=19456,t=2,p=1$c2FsdA$",
		"$argon2id$v=19$m=19456,t=0,p=1$c2FsdA$a2V5", "$argon2id$v=19$m=19456,t=2,p=0$c2FsdA$a2V5",
		"$argon2id$v=19$m=x$c2FsdA$a2V5", "$argon2id$v=19$m=19456,t=2,p=1$!$a2V5"} {
		if checkPassword(bad, "test-password") {
			t.Errorf("accepted damaged hash %q", bad)
		}
	}
}

// Accounts made before Argon2id keep their password and get a new hash at login.
func TestBcryptUpgrade(t *testing.T) {
	a := testApp(t)
	body, _ := registerTestUser(t, a)
	var c credentials
	json.Unmarshal([]byte(body), &c)
	old, err := bcrypt.GenerateFromPassword([]byte(c.Password), bcrypt.MinCost)
	if err != nil {
		t.Fatal(err)
	}
	if _, err := a.db.Exec("UPDATE users SET password_hash=$1 WHERE email=lower($2)", string(old), c.Email); err != nil {
		t.Fatal(err)
	}
	stored := func() (hash string) {
		t.Helper()
		if err := a.db.QueryRow("SELECT password_hash FROM users WHERE email=lower($1)", c.Email).Scan(&hash); err != nil {
			t.Fatal(err)
		}
		return hash
	}
	request(t, a, "POST", "/api/login", strings.Replace(body, "test-password", "wrong-password", 1), "", nil, 401)
	if stored() != string(old) {
		t.Fatal("a failed login changed the hash")
	}
	request(t, a, "POST", "/api/login", body, "", nil, 200)
	if !strings.HasPrefix(stored(), "$argon2id$") {
		t.Fatal("hash not upgraded")
	}
	request(t, a, "POST", "/api/login", body, "", nil, 200)
	request(t, a, "POST", "/api/login", strings.Replace(body, "test-password", "wrong-password", 1), "", nil, 401)
}
