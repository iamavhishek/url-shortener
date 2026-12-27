package config

import (
	"net/netip"
	"strings"
	"testing"
)

func load(t *testing.T, env map[string]string) (Config, error) {
	t.Helper()
	base := map[string]string{
		"DATABASE_URL":      "postgres://example",
		"ENV":               "",
		"LISTEN_ADDR":       "",
		"PUBLIC_URL":        "",
		"TRUSTED_PROXIES":   "",
		"TRUST_LOCAL_PROXY": "",
		"SMTP_HOST":         "",
		"SMTP_PORT":         "",
		"SMTP_USER":         "",
		"SMTP_PASSWORD":     "",
		"MAIL_FROM":         "",
	}
	for k, v := range base {
		t.Setenv(k, v)
	}
	for k, v := range env {
		t.Setenv(k, v)
	}
	return Load()
}

func TestEnv(t *testing.T) {
	for _, c := range []struct {
		env     string
		dev, ok bool
	}{{"", false, true}, {"prod", false, true}, {"dev", true, true}, {"development", false, false}} {
		cfg, err := load(t, map[string]string{"ENV": c.env})
		if cfg.Dev != c.dev || (err == nil) != c.ok {
			t.Errorf("ENV=%q gave dev=%v, error %v", c.env, cfg.Dev, err)
		}
	}
}

func TestListenAddr(t *testing.T) {
	cfg, err := load(t, nil)
	if err != nil || cfg.ListenAddr != "127.0.0.1:8080" {
		t.Fatalf("default listen address: %q, %v", cfg.ListenAddr, err)
	}
	cfg, err = load(t, map[string]string{"LISTEN_ADDR": "0.0.0.0:9090"})
	if err != nil || cfg.ListenAddr != "0.0.0.0:9090" {
		t.Fatalf("custom listen address: %q, %v", cfg.ListenAddr, err)
	}
	for _, bad := range []string{"localhost", "127.0.0.1", "127.0.0.1:", "127.0.0.1:0", "127.0.0.1:99999", "127.0.0.1:abc"} {
		if _, err := load(t, map[string]string{"LISTEN_ADDR": bad}); err == nil {
			t.Errorf("accepted LISTEN_ADDR=%q", bad)
		}
	}
}

func TestPublicURL(t *testing.T) {
	for _, c := range []struct {
		name string
		env  map[string]string
		want string
	}{
		{"https", map[string]string{"PUBLIC_URL": "https://snp.example"}, "https://snp.example"},
		{"one trailing slash", map[string]string{"PUBLIC_URL": "https://snp.example/"}, "https://snp.example"},
		{"dev http", map[string]string{"ENV": "dev", "PUBLIC_URL": "http://snp.example/"}, "http://snp.example"},
		{"prod empty", map[string]string{}, ""},
		{"dev empty", map[string]string{"ENV": "dev"}, ""},
		{"dev empty with smtp", map[string]string{"ENV": "dev", "SMTP_HOST": "smtp.example", "MAIL_FROM": "hi@snp.example"}, ""},
	} {
		cfg, err := load(t, c.env)
		if err != nil || cfg.PublicURL != c.want {
			t.Errorf("%s: PUBLIC_URL=%q, error %v", c.name, cfg.PublicURL, err)
		}
	}
	for _, bad := range []string{
		"http://snp.example", "https://snp.example/path", "https://snp.example//",
		"https://snp.example?x=1", "https://snp.example?", "https://snp.example#top",
		"https://user@snp.example", "ftp://snp.example", "https://", "snp.example",
	} {
		if _, err := load(t, map[string]string{"PUBLIC_URL": bad}); err == nil {
			t.Errorf("accepted PUBLIC_URL=%q", bad)
		}
	}
	if _, err := load(t, map[string]string{"SMTP_HOST": "smtp.example", "MAIL_FROM": "hi@snp.example"}); err == nil ||
		err.Error() != "set PUBLIC_URL, so links in emails open your site" {
		t.Fatalf("missing PUBLIC_URL error = %v", err)
	}
}

func hasPrefix(prefixes []netip.Prefix, want string) bool {
	for _, p := range prefixes {
		if p.String() == want {
			return true
		}
	}
	return false
}

func TestTrustedProxies(t *testing.T) {
	cfg, err := load(t, map[string]string{"TRUSTED_PROXIES": "172.30.0.0/16, 127.0.0.1, ::1"})
	if err != nil || len(cfg.TrustedProxies) != 3 ||
		!hasPrefix(cfg.TrustedProxies, "172.30.0.0/16") ||
		!hasPrefix(cfg.TrustedProxies, "127.0.0.1/32") ||
		!hasPrefix(cfg.TrustedProxies, "::1/128") {
		t.Fatalf("trusted proxies = %v, %v", cfg.TrustedProxies, err)
	}
	cfg, err = load(t, map[string]string{"TRUSTED_PROXIES": "172.30.0.0/16", "TRUST_LOCAL_PROXY": "true"})
	if err != nil || !hasPrefix(cfg.TrustedProxies, "172.30.0.0/16") ||
		!hasPrefix(cfg.TrustedProxies, "127.0.0.0/8") || !hasPrefix(cfg.TrustedProxies, "::1/128") {
		t.Fatalf("local proxy prefixes = %v, %v", cfg.TrustedProxies, err)
	}
	for _, bad := range []string{"nope", "172.30.0.0/33", "172.30.0.0/16, bad", "0.0.0.0/0", "::/0", " 0.0.0.0/0 "} {
		if _, err := load(t, map[string]string{"TRUSTED_PROXIES": bad}); err == nil {
			t.Errorf("accepted TRUSTED_PROXIES=%q", bad)
		}
	}
}

func TestSMTP(t *testing.T) {
	cfg, err := load(t, nil)
	if err != nil || cfg.SMTPPort != 587 || cfg.MailFrom != "" || cfg.SMTPHost != "" {
		t.Fatalf("smtp defaults: %+v, %v", cfg, err)
	}
	cfg, err = load(t, map[string]string{"SMTP_PORT": "465", "MAIL_FROM": "Snip <hi@snp.example>"})
	if err != nil || cfg.SMTPPort != 465 || cfg.MailFrom != `"Snip" <hi@snp.example>` {
		t.Fatalf("smtp settings: %+v, %v", cfg, err)
	}
	cfg, err = load(t, map[string]string{
		"PUBLIC_URL": "https://snp.example", "SMTP_HOST": "smtp.example",
		"SMTP_USER": "mailer", "SMTP_PASSWORD": "secret", "MAIL_FROM": "hi@snp.example",
	})
	if err != nil || cfg.SMTPHost != "smtp.example" || cfg.SMTPUser != "mailer" {
		t.Fatalf("full smtp settings: %+v, %v", cfg, err)
	}
	if _, err := load(t, map[string]string{"SMTP_HOST": "smtp.example", "PUBLIC_URL": "https://snp.example"}); err == nil {
		t.Fatal("accepted missing MAIL_FROM")
	}
	for _, bad := range []string{"0", "70000", "abc"} {
		if _, err := load(t, map[string]string{"SMTP_PORT": bad}); err == nil {
			t.Errorf("accepted SMTP_PORT=%q", bad)
		}
	}
	if _, err := load(t, map[string]string{"MAIL_FROM": "not-an-address"}); err == nil {
		t.Fatal("accepted invalid MAIL_FROM")
	}
	// Errors must not echo secret settings.
	_, err = load(t, map[string]string{"SMTP_PASSWORD": "very-secret-password", "SMTP_PORT": "bad"})
	if err == nil || strings.Contains(err.Error(), "very-secret-password") {
		t.Fatalf("secret leaked in error: %v", err)
	}
}
