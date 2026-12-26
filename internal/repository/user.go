package repository

import (
	"context"
	"database/sql"
	"errors"
)

// UserRepository reads and writes the users table.
type UserRepository struct {
	db *sql.DB
}

// Create inserts a user and returns the new id. It returns ErrConflict when the email exists.
func (r *UserRepository) Create(ctx context.Context, email, passwordHash string) (int64, error) {
	var id int64
	err := r.db.QueryRowContext(ctx, `INSERT INTO users(email,password_hash)
 VALUES($1,$2) ON CONFLICT DO NOTHING RETURNING id`, email, passwordHash).Scan(&id)
	if errors.Is(err, sql.ErrNoRows) {
		return 0, ErrConflict
	}
	if err != nil {
		return 0, err
	}
	return id, nil
}

// PasswordHash returns the user's id and stored hash. It returns ErrNotFound for an unknown email.
func (r *UserRepository) PasswordHash(ctx context.Context, email string) (int64, string, error) {
	var id int64
	var hash string
	err := r.db.QueryRowContext(ctx, "SELECT id,password_hash FROM users WHERE email=$1", email).Scan(&id, &hash)
	if errors.Is(err, sql.ErrNoRows) {
		return 0, "", ErrNotFound
	}
	if err != nil {
		return 0, "", err
	}
	return id, hash, nil
}
