package repository

import (
	"context"
	"database/sql"
	"errors"
)

// PasswordResetRepository reads and writes password reset tokens.
type PasswordResetRepository struct {
	db *sql.DB
}

// Create stores a token valid for one hour and drops the user's old and expired tokens.
func (r *PasswordResetRepository) Create(ctx context.Context, userID int64, tokenHash []byte) error {
	tx, err := r.db.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer tx.Rollback()
	if _, err := tx.ExecContext(ctx,
		"DELETE FROM password_resets WHERE user_id=$1 OR expires_at<=now()", userID); err != nil {
		return err
	}
	if _, err := tx.ExecContext(ctx, `INSERT INTO password_resets(token_hash,user_id,expires_at)
 VALUES($1,$2,now()+interval '1 hour')`, tokenHash, userID); err != nil {
		return err
	}
	return tx.Commit()
}

// Consume uses a reset token once, changes the password, and ends every session.
// It returns ErrNotFound when the token is unknown, used or expired.
func (r *PasswordResetRepository) Consume(ctx context.Context, tokenHash []byte, passwordHash string) error {
	tx, err := r.db.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer tx.Rollback()
	var userID int64
	err = tx.QueryRowContext(ctx,
		"DELETE FROM password_resets WHERE token_hash=$1 AND expires_at>now() RETURNING user_id",
		tokenHash).Scan(&userID)
	if errors.Is(err, sql.ErrNoRows) {
		return ErrNotFound
	}
	if err != nil {
		return err
	}
	if _, err := tx.ExecContext(ctx, "UPDATE users SET password_hash=$2 WHERE id=$1", userID, passwordHash); err != nil {
		return err
	}
	if _, err := tx.ExecContext(ctx, "DELETE FROM sessions WHERE user_id=$1", userID); err != nil {
		return err
	}
	if _, err := tx.ExecContext(ctx, "DELETE FROM password_resets WHERE user_id=$1", userID); err != nil {
		return err
	}
	return tx.Commit()
}
