// Package config reads settings shared by the API and migration commands.
package config

import (
	"errors"
	"net"
	netmail "net/mail"
	"net/netip"
	"net/url"
	"os"
	"strconv"
	"strings"

	"github.com/joho/godotenv"
)

const defaultListenAddr = "127.0.0.1:8080"

type Config struct {
	Dev            bool
	TrustProxy     bool
	TrustedProxies []netip.Prefix
	ListenAddr     string
	PublicURL      string
	DatabaseURL    string
	JWTSecret      string
	SecureCookies  bool
	SMTPHost       string
	SMTPPort       int
	SMTPUser       string
	SMTPPassword   string
	MailFrom       string
}

func Load() (Config, error) {
	// Local development uses .env. Environment variables also work on their own.
	if err := godotenv.Load(); err != nil && !os.IsNotExist(err) {
		return Config{}, err
	}
	// A missing ENV means prod, so forgetting it never turns protection off.
	env := os.Getenv("ENV")
	if env != "" && env != "prod" && env != "dev" {
		return Config{}, errors.New("set ENV to prod or dev")
	}
	cfg := Config{
		Dev:           env == "dev",
		TrustProxy:    os.Getenv("TRUST_LOCAL_PROXY") == "true",
		DatabaseURL:   os.Getenv("DATABASE_URL"),
		JWTSecret:     os.Getenv("JWT_SECRET"),
		SecureCookies: os.Getenv("COOKIE_SECURE") != "false",
	}
	if cfg.DatabaseURL == "" {
		return Config{}, errors.New("set DATABASE_URL in .env or the environment")
	}
	cfg.ListenAddr = strings.TrimSpace(os.Getenv("LISTEN_ADDR"))
	if cfg.ListenAddr == "" {
		cfg.ListenAddr = defaultListenAddr
	}
	if err := checkListenAddr(cfg.ListenAddr); err != nil {
		return Config{}, err
	}
	publicURL, err := parsePublicURL(os.Getenv("PUBLIC_URL"), cfg.Dev)
	if err != nil {
		return Config{}, err
	}
	cfg.PublicURL = publicURL
	trusted, err := parseProxies(os.Getenv("TRUSTED_PROXIES"))
	if err != nil {
		return Config{}, err
	}
	if cfg.TrustProxy {
		trusted = addProxy(trusted, "127.0.0.0/8")
		trusted = addProxy(trusted, "::1/128")
	}
	cfg.TrustedProxies = trusted
	cfg.SMTPHost = strings.TrimSpace(os.Getenv("SMTP_HOST"))
	cfg.SMTPPort = 587
	if raw := strings.TrimSpace(os.Getenv("SMTP_PORT")); raw != "" {
		port, err := strconv.Atoi(raw)
		if err != nil || port < 1 || port > 65535 {
			return Config{}, errors.New("SMTP_PORT must be a port number from 1 to 65535")
		}
		cfg.SMTPPort = port
	}
	cfg.SMTPUser = os.Getenv("SMTP_USER")
	cfg.SMTPPassword = os.Getenv("SMTP_PASSWORD")
	if raw := strings.TrimSpace(os.Getenv("MAIL_FROM")); raw != "" {
		addr, err := netmail.ParseAddress(raw)
		if err != nil {
			return Config{}, errors.New("MAIL_FROM must be a valid email address")
		}
		cfg.MailFrom = addr.String()
	}
	if cfg.SMTPHost != "" && !cfg.Dev && cfg.PublicURL == "" {
		return Config{}, errors.New("set PUBLIC_URL, so links in emails open your site")
	}
	if cfg.SMTPHost != "" && cfg.MailFrom == "" {
		return Config{}, errors.New("set MAIL_FROM, the email address Snip sends from")
	}
	return cfg, nil
}

// checkListenAddr rejects addresses the server could not bind to a port.
func checkListenAddr(addr string) error {
	_, port, err := net.SplitHostPort(addr)
	if err != nil {
		return errors.New("LISTEN_ADDR must be a host and port such as 127.0.0.1:8080")
	}
	n, err := strconv.Atoi(port)
	if err != nil || n < 1 || n > 65535 {
		return errors.New("LISTEN_ADDR must use a port from 1 to 65535")
	}
	return nil
}

// parsePublicURL keeps only a bare base address, because links are joined to it.
func parsePublicURL(raw string, dev bool) (string, error) {
	raw = strings.TrimSpace(raw)
	if raw == "" {
		return "", nil
	}
	raw = strings.TrimSuffix(raw, "/")
	u, err := url.Parse(raw)
	if err != nil {
		return "", errors.New("PUBLIC_URL must be an http(s) address with a host and no path, query or fragment")
	}
	scheme := strings.ToLower(u.Scheme)
	if (scheme != "http" && scheme != "https") || u.Host == "" || u.Hostname() == "" ||
		u.Path != "" || u.RawQuery != "" || u.ForceQuery || u.Fragment != "" || u.User != nil ||
		strings.ContainsAny(raw, "?#") {
		return "", errors.New("PUBLIC_URL must be an http(s) address with a host and no path, query or fragment")
	}
	if scheme != "https" && !dev {
		return "", errors.New("PUBLIC_URL must use https")
	}
	return raw, nil
}

// parseProxies reads a comma-separated list of addresses and networks.
func parseProxies(raw string) ([]netip.Prefix, error) {
	var prefixes []netip.Prefix
	for _, item := range strings.Split(raw, ",") {
		item = strings.TrimSpace(item)
		if item == "" {
			continue
		}
		var prefix netip.Prefix
		if strings.Contains(item, "/") {
			parsed, err := netip.ParsePrefix(item)
			if err != nil {
				return nil, errors.New("TRUSTED_PROXIES must list IP addresses or networks, such as 172.30.0.0/16")
			}
			prefix = parsed.Masked()
		} else {
			addr, err := netip.ParseAddr(item)
			if err != nil {
				return nil, errors.New("TRUSTED_PROXIES must list IP addresses or networks, such as 172.30.0.0/16")
			}
			addr = addr.Unmap()
			prefix = netip.PrefixFrom(addr, addr.BitLen())
		}
		// Everyone else would be able to fake their address through a proxy.
		if prefix.Bits() == 0 {
			return nil, errors.New("TRUSTED_PROXIES must not trust every address (0.0.0.0/0 or ::/0)")
		}
		prefixes = append(prefixes, prefix)
	}
	return prefixes, nil
}

func addProxy(prefixes []netip.Prefix, raw string) []netip.Prefix {
	prefix := netip.MustParsePrefix(raw)
	for _, have := range prefixes {
		if have == prefix {
			return prefixes
		}
	}
	return append(prefixes, prefix)
}
