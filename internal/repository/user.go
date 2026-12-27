package repository

import (
	"context"
	"database/sql"
	"errors"

	"shortener/internal/model"

	"github.com/jackc/pgx/v5/pgconn"
)

const (
	userColumns     = "id,email,first_name,last_name,phone,api_enabled,mcp_enabled"
	uniqueViolation = "23505"
)

// UserRepository reads and writes the users table.
type UserRepository struct {
	db *sql.DB
}

// scanUser reads userColumns, followed by any extra columns.
func scanUser(row *sql.Row, extra ...any) (model.User, error) {
	var user model.User
	err := row.Scan(append([]any{&user.ID, &user.Email, &user.FirstName, &user.LastName, &user.Phone,
		&user.APIEnabled, &user.MCPEnabled}, extra...)...)
	if errors.Is(err, sql.ErrNoRows) {
		return model.User{}, ErrNotFound
	}
	if err != nil {
		return model.User{}, err
	}
	return user, nil
}

// Create inserts a user and returns the stored one. It returns ErrConflict when the email exists.
func (r *UserRepository) Create(ctx context.Context, user model.User, passwordHash string) (model.User, error) {
	created, err := scanUser(r.db.QueryRowContext(ctx, `INSERT INTO users(email,password_hash,first_name,last_name,phone)
 VALUES($1,$2,$3,$4,$5) ON CONFLICT DO NOTHING RETURNING `+userColumns,
		user.Email, passwordHash, user.FirstName, user.LastName, user.Phone))
	if errors.Is(err, ErrNotFound) {
		return model.User{}, ErrConflict
	}
	return created, err
}

// ForLogin returns the user and stored password hash. It returns ErrNotFound for an unknown email.
func (r *UserRepository) ForLogin(ctx context.Context, email string) (model.User, string, error) {
	var hash string
	user, err := scanUser(r.db.QueryRowContext(ctx,
		"SELECT "+userColumns+",password_hash FROM users WHERE email=$1", email), &hash)
	return user, hash, err
}

// ByID returns the user and stored password hash.
func (r *UserRepository) ByID(ctx context.Context, id int64) (model.User, string, error) {
	var hash string
	user, err := scanUser(r.db.QueryRowContext(ctx,
		"SELECT "+userColumns+",password_hash FROM users WHERE id=$1", id), &hash)
	return user, hash, err
}

// ByEmail returns the user with that email, or ErrNotFound.
func (r *UserRepository) ByEmail(ctx context.Context, email string) (model.User, error) {
	return scanUser(r.db.QueryRowContext(ctx,
		"SELECT "+userColumns+" FROM users WHERE email=$1", email))
}

// UpdateProfile stores the name, email and phone. It returns ErrConflict when
// another account has the email.
func (r *UserRepository) UpdateProfile(ctx context.Context, user model.User) (model.User, error) {
	tx, err := r.db.BeginTx(ctx, nil)
	if err != nil {
		return model.User{}, err
	}
	defer tx.Rollback()
	var oldEmail string
	err = tx.QueryRowContext(ctx, "SELECT email FROM users WHERE id=$1 FOR UPDATE", user.ID).Scan(&oldEmail)
	if errors.Is(err, sql.ErrNoRows) {
		return model.User{}, ErrNotFound
	}
	if err != nil {
		return model.User{}, err
	}
	updated, err := scanUser(tx.QueryRowContext(ctx,
		"UPDATE users SET email=$2,first_name=$3,last_name=$4,phone=$5 WHERE id=$1 RETURNING "+userColumns,
		user.ID, user.Email, user.FirstName, user.LastName, user.Phone))
	if err != nil {
		var pg *pgconn.PgError
		if errors.As(err, &pg) && pg.Code == uniqueViolation {
			return model.User{}, ErrConflict
		}
		return model.User{}, err
	}
	// A link sent to the old mailbox must not reset the new account.
	if oldEmail != user.Email {
		if _, err := tx.ExecContext(ctx, "DELETE FROM password_resets WHERE user_id=$1", user.ID); err != nil {
			return model.User{}, err
		}
	}
	if err := tx.Commit(); err != nil {
		return model.User{}, err
	}
	return updated, nil
}

// SetEnabled turns the API and the MCP server on or off. A nil value stays as it is.
func (r *UserRepository) SetEnabled(ctx context.Context, id int64, api, mcp *bool) (model.User, error) {
	return scanUser(r.db.QueryRowContext(ctx, `UPDATE users
 SET api_enabled=coalesce($2,api_enabled),mcp_enabled=coalesce($3,mcp_enabled)
 WHERE id=$1 RETURNING `+userColumns, id, api, mcp))
}

// ChangePassword stores a new hash, ends every session except the one kept and
// clears reset links.
func (r *UserRepository) ChangePassword(ctx context.Context, id int64, hash string, keep []byte) error {
	tx, err := r.db.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer tx.Rollback()
	if _, err := tx.ExecContext(ctx, "UPDATE users SET password_hash=$2 WHERE id=$1", id, hash); err != nil {
		return err
	}
	if _, err := tx.ExecContext(ctx, "DELETE FROM sessions WHERE user_id=$1 AND token_hash<>$2", id, keep); err != nil {
		return err
	}
	if _, err := tx.ExecContext(ctx, "DELETE FROM password_resets WHERE user_id=$1", id); err != nil {
		return err
	}
	return tx.Commit()
}

// ReplaceHash stores a new password hash if the old one is still current.
func (r *UserRepository) ReplaceHash(ctx context.Context, id int64, old, new string) error {
	_, err := r.db.ExecContext(ctx, "UPDATE users SET password_hash=$1 WHERE id=$2 AND password_hash=$3", new, id, old)
	return err
}
