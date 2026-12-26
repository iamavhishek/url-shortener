package repository

import (
	"context"
	"database/sql"
	"errors"
)

// SessionRepository reads and writes the sessions table.
type SessionRepository struct {
	db *sql.DB
}

// Create stores a new refresh token hash for the user. Sessions last 30 days.
func (r *SessionRepository) Create(ctx context.Context, tokenHash []byte, userID int64) error {
	_, err := r.db.ExecContext(ctx, `INSERT INTO sessions(token_hash,user_id,expires_at)
 VALUES($1,$2,now()+interval '30 days')`, tokenHash, userID)
	return err
}

// Rotate replaces the old token hash with a new one and returns the session owner.
// A single UPDATE makes each token usable once. It returns ErrNotFound when the old token is unknown or expired.
func (r *SessionRepository) Rotate(ctx context.Context, oldHash, newHash []byte) (int64, string, error) {
	var id int64
	var email string
	err := r.db.QueryRowContext(ctx, `UPDATE sessions AS s
 SET token_hash=$1,expires_at=now()+interval '30 days'
 FROM users AS u WHERE s.user_id=u.id AND s.token_hash=$2 AND s.expires_at>now()
 RETURNING u.id,u.email`, newHash, oldHash).Scan(&id, &email)
	if errors.Is(err, sql.ErrNoRows) {
		return 0, "", ErrNotFound
	}
	if err != nil {
		return 0, "", err
	}
	return id, email, nil
}

// Delete removes the session for the token hash. Unknown tokens are ignored.
func (r *SessionRepository) Delete(ctx context.Context, tokenHash []byte) error {
	_, err := r.db.ExecContext(ctx, "DELETE FROM sessions WHERE token_hash=$1", tokenHash)
	return err
}
