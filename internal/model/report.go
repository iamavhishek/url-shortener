package model

import "time"

// Report is one person's complaint about a link, with the link's state.
type Report struct {
	Code        string
	Destination string
	Reason      string
	Details     string
	Created     time.Time
	Open        int
	Blocked     bool
}
