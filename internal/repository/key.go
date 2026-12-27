package repository

import (
	"context"
	"database/sql"
	"errors"

	"shortener/internal/model"
)

// maxKeys is the number of active keys a user may keep of each kind.
const maxKeys = 10

// KeyRepository reads and writes the api_keys table.
type KeyRepository struct {
	db *sql.DB
}

// Create stores a new API key hash. Locking the user row keeps parallel
// requests from exceeding the per-user limit. It returns ErrLimit when full.
func (r *KeyRepository) Create(ctx context.Context, userID int64, kind model.KeyKind, name, prefix string, access model.Access, hash []byte) (model.APIKey, error) {
	tx, err := r.db.BeginTx(ctx, nil)
	if err != nil {
		return model.APIKey{}, err
	}
	defer tx.Rollback()

	var locked int64
	err = tx.QueryRowContext(ctx, "SELECT id FROM users WHERE id=$1 FOR UPDATE", userID).Scan(&locked)
	if errors.Is(err, sql.ErrNoRows) {
		return model.APIKey{}, ErrNotFound
	}
	if err != nil {
		return model.APIKey{}, err
	}
	var count int
	if err := tx.QueryRowContext(ctx, "SELECT count(*) FROM api_keys WHERE user_id=$1 AND kind=$2", userID, kind).Scan(&count); err != nil {
		return model.APIKey{}, err
	}
	if count >= maxKeys {
		return model.APIKey{}, ErrLimit
	}
	item := model.APIKey{Name: name, Kind: kind, Prefix: prefix, Access: access}
	err = tx.QueryRowContext(ctx, `INSERT INTO api_keys(user_id,kind,name,prefix,access,key_hash)
 VALUES($1,$2,$3,$4,$5,$6) RETURNING id,created_at`, userID, kind, name, prefix, access, hash).Scan(&item.ID, &item.Created)
	if err != nil {
		return model.APIKey{}, err
	}
	if err := tx.Commit(); err != nil {
		return model.APIKey{}, err
	}
	return item, nil
}

// ListByUser returns the user's API keys, newest first, without their hashes.
func (r *KeyRepository) ListByUser(ctx context.Context, userID int64) ([]model.APIKey, error) {
	rows, err := r.db.QueryContext(ctx, `SELECT id,kind,name,prefix,access,created_at,last_used_at
 FROM api_keys WHERE user_id=$1 ORDER BY created_at DESC,id DESC`, userID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	items := []model.APIKey{}
	for rows.Next() {
		var item model.APIKey
		var lastUsed sql.NullTime
		if err := rows.Scan(&item.ID, &item.Kind, &item.Name, &item.Prefix, &item.Access, &item.Created, &lastUsed); err != nil {
			return nil, err
		}
		if lastUsed.Valid {
			used := lastUsed.Time
			item.LastUsed = &used
		}
		items = append(items, item)
	}
	return items, rows.Err()
}

// Delete removes a key owned by the user. It returns ErrNotFound when no matching key exists.
func (r *KeyRepository) Delete(ctx context.Context, id, userID int64) error {
	result, err := r.db.ExecContext(ctx, "DELETE FROM api_keys WHERE id=$1 AND user_id=$2", id, userID)
	if err != nil {
		return err
	}
	count, err := result.RowsAffected()
	if err != nil {
		return err
	}
	if count == 0 {
		return ErrNotFound
	}
	return nil
}

// Owner returns who a key hash belongs to and what it may do, and records the use at most once a minute.
// The lookup still succeeds when the timestamp update is skipped.
func (r *KeyRepository) Owner(ctx context.Context, hash []byte) (model.KeyOwner, error) {
	var owner model.KeyOwner
	err := r.db.QueryRowContext(ctx, `
 WITH matched AS (
    SELECT id,user_id,kind,access,last_used_at FROM api_keys WHERE key_hash=$1
 ), touched AS (
    UPDATE api_keys SET last_used_at=now()
    WHERE id IN (SELECT id FROM matched WHERE last_used_at IS NULL OR last_used_at < now()-interval '1 minute')
    RETURNING id
 )
 SELECT user_id,kind,access,api_enabled,mcp_enabled FROM matched JOIN users ON users.id=user_id`, hash).
		Scan(&owner.UserID, &owner.Kind, &owner.Access, &owner.APIEnabled, &owner.MCPEnabled)
	if errors.Is(err, sql.ErrNoRows) {
		return model.KeyOwner{}, ErrNotFound
	}
	if err != nil {
		return model.KeyOwner{}, err
	}
	return owner, nil
}
