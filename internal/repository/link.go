package repository

import (
	"context"
	"database/sql"
	"errors"
	"time"

	"shortener/internal/model"
)

// dailyDays is the number of UTC days returned in each link's Daily series.
const dailyDays = 14

// LinkRepository reads and writes the links table.
type LinkRepository struct {
	db *sql.DB
}

// Create inserts a short link. A nil userID means a guest created it.
// It returns ErrConflict when the code is already taken.
func (r *LinkRepository) Create(ctx context.Context, code, destination string, userID *int64) (model.Link, error) {
	item := model.Link{Code: code, URL: destination, Daily: make([]int64, dailyDays)}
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
		row = r.db.QueryRowContext(ctx, `
 SELECT destination, blocked_at IS NOT NULL FROM links WHERE code=$1`, code)
	} else {
		// The block check and the click count share one statement, so a link
		// blocked at the same time never records a click.
		row = r.db.QueryRowContext(ctx, `
 WITH visited AS (
    UPDATE links SET clicks=clicks+1 WHERE code=$1 AND blocked_at IS NULL
    RETURNING code, destination, user_id
 ), recorded AS (
    INSERT INTO click_events(code,referrer,source,campaign,device,browser,os,automated,country,region,city,ai)
    SELECT code,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12 FROM visited WHERE user_id IS NOT NULL
 )
 SELECT destination, false AS blocked FROM visited
 UNION ALL
 SELECT destination, true FROM links WHERE code=$1 AND blocked_at IS NOT NULL`,
			code, event.Referrer, event.Source, event.Campaign, event.Device, event.Browser, event.OS, event.Automated, event.Country, event.Region, event.City, event.AI)
	}
	var destination string
	var blocked bool
	err := row.Scan(&destination, &blocked)
	if errors.Is(err, sql.ErrNoRows) {
		return "", ErrNotFound
	}
	if err != nil {
		return "", err
	}
	if blocked {
		return "", ErrBlocked
	}
	return destination, nil
}

// ListByUser returns the signed-in user's links, newest first.
// Daily holds per-day click counts for the last 14 UTC days including today,
// filled for all links with one grouped query.
func (r *LinkRepository) ListByUser(ctx context.Context, userID int64) ([]model.Link, error) {
	rows, err := r.db.QueryContext(ctx, `SELECT code,destination,clicks,blocked_at IS NOT NULL,created_at
 FROM links WHERE user_id=$1 ORDER BY created_at DESC`, userID)
	if err != nil {
		return nil, err
	}
	items := []model.Link{}
	for rows.Next() {
		var item model.Link
		if err := rows.Scan(&item.Code, &item.URL, &item.Clicks, &item.Blocked, &item.Created); err != nil {
			rows.Close()
			return nil, err
		}
		item.Daily = make([]int64, dailyDays)
		items = append(items, item)
	}
	if err := rows.Err(); err != nil {
		rows.Close()
		return nil, err
	}
	if err := rows.Close(); err != nil {
		return nil, err
	}

	daily, err := r.dailyCounts(ctx, userID, "")
	if err != nil {
		return nil, err
	}
	for i := range items {
		if counts := daily[items[i].Code]; counts != nil {
			items[i].Daily = counts
		}
	}
	return items, nil
}

// dailyCounts returns per-day click counts for the last 14 UTC days including today.
// An empty code selects all links owned by the user.
func (r *LinkRepository) dailyCounts(ctx context.Context, userID int64, code string) (map[string][]int64, error) {
	now := time.Now().UTC()
	start := now.Truncate(24*time.Hour).AddDate(0, 0, -(dailyDays - 1))
	daily := make(map[string][]int64)
	events, err := r.db.QueryContext(ctx, `
 SELECT e.code, to_char(e.clicked_at AT TIME ZONE 'UTC','YYYY-MM-DD'), count(*)
 FROM click_events e JOIN links l ON l.code=e.code
 WHERE l.user_id=$1 AND ($2='' OR e.code=$2) AND e.clicked_at >= $3 AND e.clicked_at < $4
 GROUP BY e.code, 2`, userID, code, start, now)
	if err != nil {
		return nil, err
	}
	defer events.Close()
	for events.Next() {
		var eventCode, day string
		var count int64
		if err := events.Scan(&eventCode, &day, &count); err != nil {
			return nil, err
		}
		date, err := time.Parse(time.DateOnly, day)
		if err != nil {
			return nil, err
		}
		index := int(date.Sub(start) / (24 * time.Hour))
		if index < 0 || index >= dailyDays {
			continue
		}
		if daily[eventCode] == nil {
			daily[eventCode] = make([]int64, dailyDays)
		}
		daily[eventCode][index] += count
	}
	if err := events.Err(); err != nil {
		return nil, err
	}
	return daily, nil
}

// Get returns one link owned by the user with its 14-day daily series.
func (r *LinkRepository) Get(ctx context.Context, code string, userID int64) (model.Link, error) {
	item := model.Link{Code: code, Daily: make([]int64, dailyDays)}
	err := r.db.QueryRowContext(ctx, `SELECT destination,clicks,blocked_at IS NOT NULL,created_at
 FROM links WHERE code=$1 AND user_id=$2`, code, userID).Scan(&item.URL, &item.Clicks, &item.Blocked, &item.Created)
	if errors.Is(err, sql.ErrNoRows) {
		return model.Link{}, ErrNotFound
	}
	if err != nil {
		return model.Link{}, err
	}
	daily, err := r.dailyCounts(ctx, userID, code)
	if err != nil {
		return model.Link{}, err
	}
	if counts := daily[code]; counts != nil {
		item.Daily = counts
	}
	return item, nil
}

// Delete removes a link owned by the user. It returns ErrNotFound when no
// matching link exists, and ErrBlocked when the link was blocked.
func (r *LinkRepository) Delete(ctx context.Context, code string, userID int64) error {
	var blocked bool
	err := r.db.QueryRowContext(ctx, `
 WITH target AS (
    SELECT blocked_at FROM links WHERE code=$1 AND user_id=$2
 ), removed AS (
    DELETE FROM links WHERE code=$1 AND user_id=$2 AND blocked_at IS NULL
 )
 SELECT blocked_at IS NOT NULL FROM target`, code, userID).Scan(&blocked)
	if errors.Is(err, sql.ErrNoRows) {
		return ErrNotFound
	}
	if err != nil {
		return err
	}
	if blocked {
		return ErrBlocked
	}
	return nil
}
