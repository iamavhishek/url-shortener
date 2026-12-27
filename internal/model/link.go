// Package model holds data types shared by the repository and handler layers.
package model

import "time"

// Link is a shortened URL stored in the links table.
type Link struct {
	Code    string    `json:"code"`
	URL     string    `json:"url"`
	Clicks  int64     `json:"clicks"`
	Blocked bool      `json:"blocked"`
	Created time.Time `json:"created"`
	// Daily holds clicks for the last 14 UTC days including today, oldest first.
	Daily []int64 `json:"daily"`
}
