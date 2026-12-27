package config

import "testing"

func TestEnv(t *testing.T) {
	t.Setenv("DATABASE_URL", "postgres://example")
	for _, c := range []struct {
		env     string
		dev, ok bool
	}{{"", false, true}, {"prod", false, true}, {"dev", true, true}, {"development", false, false}} {
		t.Setenv("ENV", c.env)
		cfg, err := Load()
		if cfg.Dev != c.dev || (err == nil) != c.ok {
			t.Errorf("ENV=%q gave dev=%v, error %v", c.env, cfg.Dev, err)
		}
	}
}
