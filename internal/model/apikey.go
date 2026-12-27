package model

import "time"

// Access says what an API key may do.
type Access string

const (
	AccessRead       Access = "read"
	AccessCreate     Access = "create"
	AccessReadCreate Access = "read_create"
	AccessFull       Access = "full"
)

func (a Access) Valid() bool   { return a.CanRead() || a.CanCreate() }
func (a Access) CanRead() bool { return a == AccessRead || a == AccessReadCreate || a == AccessFull }
func (a Access) CanCreate() bool {
	return a == AccessCreate || a == AccessReadCreate || a == AccessFull
}
func (a Access) CanDelete() bool { return a == AccessFull }

// KeyKind says where an API key works.
type KeyKind string

const (
	KeyAPI KeyKind = "api" // the API at /api/v1
	KeyMCP KeyKind = "mcp" // AI assistants at /mcp
)

func (k KeyKind) Valid() bool { return k == KeyAPI || k == KeyMCP }

// APIKey is a public API credential belonging to a user. The key hash is never exposed.
type APIKey struct {
	ID       int64      `json:"id"`
	Name     string     `json:"name"`
	Kind     KeyKind    `json:"kind"`
	Prefix   string     `json:"prefix"`
	Access   Access     `json:"access"`
	Created  time.Time  `json:"created"`
	LastUsed *time.Time `json:"lastUsed"`
}

// KeyOwner is the account behind a key, and what the key may be used for.
type KeyOwner struct {
	UserID     int64
	Kind       KeyKind
	Access     Access
	APIEnabled bool
	MCPEnabled bool
}
