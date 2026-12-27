package repository

import (
	"context"
	"database/sql"
	"time"

	"shortener/internal/model"
)

// Both queries use the same owner and filters. An empty code selects all owned links.
const eventFilter = `
 FROM click_events e JOIN links l ON l.code=e.code
 WHERE l.user_id=$1 AND ($2='' OR e.code=$2)
 AND e.clicked_at >= $3 AND e.clicked_at < $4
 AND (NOT $5 OR NOT e.automated)`

// Group in PostgreSQL so the API never has to load an account's full event history.
// Previous-period events contribute only to the comparison total.
const breakdownSQL = `
WITH events AS (
 SELECT e.* ` + eventFilter + `
), counts AS (
 SELECT metric, label, count(*) AS n
 FROM events
 CROSS JOIN LATERAL (VALUES
   ('day', to_char(clicked_at AT TIME ZONE 'UTC','YYYY-MM-DD')),
   ('links',code), ('referrers',referrer), ('sources',source), ('campaigns',campaign),
   ('devices',device), ('browsers',browser), ('systems',os),
   ('countries',country), ('regions',region), ('cities',city),
   ('traffic', CASE WHEN automated THEN 'Likely bot' ELSE 'Other traffic' END),
   ('assistants', CASE WHEN ai<>'' AND NOT automated THEN ai END),
   ('aiBots', CASE WHEN ai<>'' AND automated THEN ai END)
 ) AS dimensions(metric,label)
 WHERE clicked_at >= $6 AND label IS NOT NULL
 GROUP BY metric,label
 UNION ALL
 SELECT 'previous','',count(*) FROM events WHERE clicked_at < $6
), ranked AS (
 SELECT *,row_number() OVER(PARTITION BY metric ORDER BY n DESC,label) AS rank
 FROM counts
)
SELECT metric,label,n FROM ranked WHERE metric='day' OR rank<=10 ORDER BY metric,rank`

// AllTime asks for a report from the first recorded click until today.
const AllTime = 0

// firstDays counts the UTC days since the first recorded click, including today.
// It returns at least a week, so a new link still gets a readable chart.
func (r *LinkRepository) firstDays(ctx context.Context, userID int64, code string, today time.Time) (int, error) {
	var first sql.NullTime
	err := r.db.QueryRowContext(ctx, `SELECT min(e.clicked_at)
 FROM click_events e JOIN links l ON l.code=e.code
 WHERE l.user_id=$1 AND ($2='' OR e.code=$2)`, userID, code).Scan(&first)
	if err != nil || !first.Valid {
		return 7, err
	}
	days := int(today.Sub(first.Time.UTC().Truncate(24*time.Hour))/(24*time.Hour)) + 1
	return max(days, 7), nil
}

func (r *LinkRepository) Analytics(ctx context.Context, userID int64, code string, days int, excludeBots bool) (model.Analytics, error) {
	now := time.Now().UTC()
	today := now.Truncate(24 * time.Hour)
	if days == AllTime {
		var err error
		if days, err = r.firstDays(ctx, userID, code, today); err != nil {
			return model.Analytics{}, err
		}
	}
	start := today.AddDate(0, 0, 1-days)
	report := model.Analytics{
		Start: start, Daily: make([]int64, days),
		Breakdown: make(map[string][]model.Count), Recent: []model.Visit{},
	}
	if code != "" {
		var owned bool
		err := r.db.QueryRowContext(ctx, "SELECT EXISTS(SELECT 1 FROM links WHERE user_id=$1 AND code=$2)", userID, code).Scan(&owned)
		if err != nil {
			return report, err
		}
		if !owned {
			return report, ErrNotFound
		}
	}
	rows, err := r.db.QueryContext(ctx, breakdownSQL, userID, code, start.AddDate(0, 0, -days), now, excludeBots, start)
	if err != nil {
		return report, err
	}
	defer rows.Close()
	for rows.Next() {
		var metric string
		var item model.Count
		if err := rows.Scan(&metric, &item.Name, &item.Count); err != nil {
			return report, err
		}
		switch metric {
		case "day":
			date, err := time.Parse(time.DateOnly, item.Name)
			if err != nil {
				return report, err
			}
			index := int(date.Sub(start) / (24 * time.Hour))
			report.Daily[index] = item.Count
			report.Total += item.Count
		case "previous":
			report.Previous = item.Count
		default:
			report.Breakdown[metric] = append(report.Breakdown[metric], item)
		}
	}
	if err := rows.Err(); err != nil {
		return report, err
	}

	recent, err := r.db.QueryContext(ctx, `
 SELECT e.code,clicked_at,referrer,source,campaign,device,browser,os,automated,country,region,city,ai
 `+eventFilter+` ORDER BY clicked_at DESC,e.id DESC LIMIT 25`, userID, code, start, now, excludeBots)
	if err != nil {
		return report, err
	}
	defer recent.Close()
	for recent.Next() {
		var v model.Visit
		if err := recent.Scan(&v.Code, &v.Time, &v.Referrer, &v.Source, &v.Campaign, &v.Device, &v.Browser, &v.OS, &v.Automated, &v.Country, &v.Region, &v.City, &v.AI); err != nil {
			return report, err
		}
		v.Time = v.Time.UTC()
		report.Recent = append(report.Recent, v)
	}
	return report, recent.Err()
}
