package model

import "time"

type Count struct {
	Name  string `json:"name"`
	Count int64  `json:"count"`
}

type Visit struct {
	Click
	Code string    `json:"code"`
	Time time.Time `json:"time"`
}

type Analytics struct {
	Start     time.Time          `json:"start"`
	Daily     []int64            `json:"daily"`
	Total     int64              `json:"total"`
	Previous  int64              `json:"previous"`
	Breakdown map[string][]Count `json:"breakdown"`
	Recent    []Visit            `json:"recent"`
}
