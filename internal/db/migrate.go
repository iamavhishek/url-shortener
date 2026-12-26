package db

import (
	"errors"

	"shortener/migrations"

	"github.com/golang-migrate/migrate/v4"
	"github.com/golang-migrate/migrate/v4/database/pgx/v5"
	"github.com/golang-migrate/migrate/v4/source/iofs"
)

// Migrate applies pending SQL files in version order. Repeated runs are safe.
func Migrate(databaseURL string) error {
	files, err := iofs.New(migrations.Files, ".")
	if err != nil {
		return err
	}

	// The migration driver closes its pool, so keep it separate from the API pool.
	pool, err := Open(databaseURL)
	if err != nil {
		return err
	}
	driver, err := pgx.WithInstance(pool, &pgx.Config{})
	if err != nil {
		pool.Close()
		return err
	}
	m, err := migrate.NewWithInstance("iofs", files, "pgx5", driver)
	if err != nil {
		driver.Close()
		return err
	}
	defer m.Close()
	err = m.Up()
	if errors.Is(err, migrate.ErrNoChange) {
		return nil
	}
	return err
}
