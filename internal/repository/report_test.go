package repository

import (
	"context"
	"crypto/rand"
	"database/sql"
	"errors"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"sync"
	"testing"

	"shortener/internal/db"
	"shortener/internal/model"
)

var repositoryMigrate sync.Once
var repositoryMigrateErr error

func testPool(t *testing.T) *sql.DB {
	t.Helper()
	dsn := os.Getenv("TEST_DATABASE_URL")
	if dsn == "" {
		t.Skip("set TEST_DATABASE_URL to a dedicated test database")
	}
	repositoryMigrate.Do(func() {
		_, file, _, _ := runtime.Caller(0)
		cmd := exec.Command("go", "run", "./cmd/migrator")
		cmd.Dir = filepath.Join(filepath.Dir(file), "..", "..")
		cmd.Env = append(os.Environ(), "DATABASE_URL="+dsn)
		if out, err := cmd.CombinedOutput(); err != nil {
			repositoryMigrateErr = fmt.Errorf("migrator: %w: %s", err, out)
		}
	})
	if repositoryMigrateErr != nil {
		t.Fatal(repositoryMigrateErr)
	}
	pool, err := db.Open(dsn)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { pool.Close() })
	return pool
}

func testReportCode(t *testing.T) string {
	t.Helper()
	var b [5]byte
	if _, err := rand.Read(b[:]); err != nil {
		t.Fatal(err)
	}
	return fmt.Sprintf("rep%x", b)
}

func TestReportRepository(t *testing.T) {
	pool := testPool(t)
	ctx := context.Background()
	reports := New(pool).Reports
	code := testReportCode(t)
	if _, err := pool.Exec("INSERT INTO links(code,destination) VALUES($1,'https://example.org/')", code); err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { pool.Exec("DELETE FROM links WHERE code=$1", code) })

	if err := reports.Add(ctx, code, "phishing", "first"); err != nil {
		t.Fatal(err)
	}
	if err := reports.Add(ctx, code, "spam", "second"); err != nil {
		t.Fatal(err)
	}
	if err := reports.Add(ctx, testReportCode(t), "spam", ""); !errors.Is(err, ErrNotFound) {
		t.Fatalf("missing link: %v", err)
	}
	openFor := func() []model.Report {
		t.Helper()
		items, err := reports.ListOpen(ctx)
		if err != nil {
			t.Fatal(err)
		}
		var mine []model.Report
		for _, item := range items {
			if item.Code == code {
				mine = append(mine, item)
			}
		}
		return mine
	}
	mine := openFor()
	if len(mine) != 2 || mine[0].Open != 2 || mine[0].Destination != "https://example.org/" ||
		mine[0].Blocked || mine[0].Details != "second" || mine[1].Details != "first" {
		t.Fatalf("open reports: %+v", mine)
	}

	if err := reports.Block(ctx, code); err != nil {
		t.Fatal(err)
	}
	var blocked bool
	if err := pool.QueryRow("SELECT blocked_at IS NOT NULL FROM links WHERE code=$1", code).Scan(&blocked); err != nil || !blocked {
		t.Fatalf("not blocked: %v", err)
	}
	if mine = openFor(); len(mine) != 0 {
		t.Fatalf("block left open reports: %+v", mine)
	}
	if err := reports.Block(ctx, code); err != nil {
		t.Fatal(err)
	}
	if err := reports.Unblock(ctx, code); err != nil {
		t.Fatal(err)
	}
	if err := pool.QueryRow("SELECT blocked_at IS NOT NULL FROM links WHERE code=$1", code).Scan(&blocked); err != nil || blocked {
		t.Fatalf("still blocked: %v", err)
	}

	if err := reports.Add(ctx, code, "other", "third"); err != nil {
		t.Fatal(err)
	}
	if err := reports.Dismiss(ctx, code); err != nil {
		t.Fatal(err)
	}
	if mine = openFor(); len(mine) != 0 {
		t.Fatalf("dismiss left open reports: %+v", mine)
	}
	if err := pool.QueryRow("SELECT blocked_at IS NOT NULL FROM links WHERE code=$1", code).Scan(&blocked); err != nil || blocked {
		t.Fatalf("dismiss blocked the link: %v", err)
	}

	missing := testReportCode(t)
	for name, err := range map[string]error{
		"block":   reports.Block(ctx, missing),
		"unblock": reports.Unblock(ctx, missing),
		"dismiss": reports.Dismiss(ctx, missing),
	} {
		if !errors.Is(err, ErrNotFound) {
			t.Fatalf("%s missing link: %v", name, err)
		}
	}
}
