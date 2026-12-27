package repository

import (
	"context"
	"database/sql"
	"errors"

	"shortener/internal/model"
)

// ReportRepository reads and writes the reports table.
type ReportRepository struct {
	db *sql.DB
}

// Add records a report for a link. It returns ErrNotFound when the link does not exist.
func (r *ReportRepository) Add(ctx context.Context, code, reason, details string) error {
	var id int64
	err := r.db.QueryRowContext(ctx, `
 INSERT INTO reports(code,reason,details)
 SELECT code,$2,$3 FROM links WHERE code=$1
 RETURNING id`, code, reason, details).Scan(&id)
	if errors.Is(err, sql.ErrNoRows) {
		return ErrNotFound
	}
	return err
}

// ListOpen returns open reports newest first with the link's destination and state.
func (r *ReportRepository) ListOpen(ctx context.Context) ([]model.Report, error) {
	rows, err := r.db.QueryContext(ctx, `
 SELECT r.code,l.destination,r.reason,r.details,r.created_at,
        count(*) OVER (PARTITION BY r.code),l.blocked_at IS NOT NULL
 FROM reports r JOIN links l ON l.code=r.code
 WHERE r.closed_at IS NULL
 ORDER BY r.created_at DESC, r.id DESC`)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	items := []model.Report{}
	for rows.Next() {
		var item model.Report
		if err := rows.Scan(&item.Code, &item.Destination, &item.Reason, &item.Details, &item.Created, &item.Open, &item.Blocked); err != nil {
			return nil, err
		}
		items = append(items, item)
	}
	return items, rows.Err()
}

// Block sets blocked_at on a link and closes its open reports.
func (r *ReportRepository) Block(ctx context.Context, code string) error {
	var found int
	err := r.db.QueryRowContext(ctx, `
 WITH target AS (
    SELECT code FROM links WHERE code=$1
 ), blocked AS (
    UPDATE links SET blocked_at=COALESCE(blocked_at,now())
    WHERE code IN (SELECT code FROM target)
 ), closed AS (
    UPDATE reports SET closed_at=now()
    WHERE code IN (SELECT code FROM target) AND closed_at IS NULL
 )
 SELECT count(*) FROM target`, code).Scan(&found)
	if err != nil {
		return err
	}
	if found == 0 {
		return ErrNotFound
	}
	return nil
}

// Unblock clears blocked_at on a link.
func (r *ReportRepository) Unblock(ctx context.Context, code string) error {
	result, err := r.db.ExecContext(ctx, "UPDATE links SET blocked_at=NULL WHERE code=$1", code)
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

// Dismiss closes a link's open reports without blocking it.
func (r *ReportRepository) Dismiss(ctx context.Context, code string) error {
	var found int
	err := r.db.QueryRowContext(ctx, `
 WITH target AS (
    SELECT code FROM links WHERE code=$1
 ), closed AS (
    UPDATE reports SET closed_at=now()
    WHERE code IN (SELECT code FROM target) AND closed_at IS NULL
 )
 SELECT count(*) FROM target`, code).Scan(&found)
	if err != nil {
		return err
	}
	if found == 0 {
		return ErrNotFound
	}
	return nil
}
