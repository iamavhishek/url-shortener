package repository

import (
	"context"
	"database/sql"
	"errors"

	"shortener/internal/model"
)

// LinkRepository reads and writes the links table.
type LinkRepository struct {
	db *sql.DB
}

// Create inserts a short link. A nil userID means a guest created it.
// It returns ErrConflict when the code is already taken.
func (r *LinkRepository) Create(ctx context.Context, code, destination string, userID *int64) (model.Link, error) {
	item := model.Link{Code: code, URL: destination}
	var owner sql.NullInt64
	if userID != nil {
		owner = sql.NullInt64{Int64: *userID, Valid: true}
	}
	err := r.db.QueryRowContext(ctx, `INSERT INTO links(code,destination,user_id)
 VALUES($1,$2,$3) ON CONFLICT DO NOTHING RETURNING created_at`, code, destination, owner).Scan(&item.Created)
	if errors.Is(err, sql.ErrNoRows) {
		return model.Link{}, ErrConflict
	}
	if err != nil {
		return model.Link{}, err
	}
	return item, nil
}

// One SQL statement keeps the lifetime counter and the event in sync.
// Guest links have no dashboard, so they get only a counter.
func (r *LinkRepository) Destination(ctx context.Context, code string, event *model.Click) (string, error) {
	var row *sql.Row
	if event == nil {
		row = r.db.QueryRowContext(ctx, "SELECT destination FROM links WHERE code=$1", code)
	} else {
		row = r.db.QueryRowContext(ctx, `
 WITH visited AS (
    UPDATE links SET clicks=clicks+1 WHERE code=$1
    RETURNING code, destination, user_id
 ), recorded AS (
    INSERT INTO click_events(code,referrer,source,campaign,device,browser,os,automated,country,region,city)
    SELECT code,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11 FROM visited WHERE user_id IS NOT NULL
 )
 SELECT destination FROM visited`, code, event.Referrer, event.Source, event.Campaign, event.Device, event.Browser, event.OS, event.Automated, event.Country, event.Region, event.City)
	}
	var destination string
	err := row.Scan(&destination)
	if errors.Is(err, sql.ErrNoRows) {
		return "", ErrNotFound
	}
	if err != nil {
		return "", err
	}
	return destination, nil
}

// ListByUser returns the signed-in user's links, newest first.
func (r *LinkRepository) ListByUser(ctx context.Context, userID int64) ([]model.Link, error) {
	rows, err := r.db.QueryContext(ctx, `SELECT code,destination,clicks,created_at
 FROM links WHERE user_id=$1 ORDER BY created_at DESC`, userID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	items := []model.Link{}
	for rows.Next() {
		var item model.Link
		if err := rows.Scan(&item.Code, &item.URL, &item.Clicks, &item.Created); err != nil {
			return nil, err
		}
		items = append(items, item)
	}
	if err := rows.Err(); err != nil {
		return nil, err
	}
	return items, nil
}

// Delete removes a link owned by the user. It returns ErrNotFound when no matching link exists.
func (r *LinkRepository) Delete(ctx context.Context, code string, userID int64) error {
	result, err := r.db.ExecContext(ctx, "DELETE FROM links WHERE code=$1 AND user_id=$2", code, userID)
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
