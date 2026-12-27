// Package repository contains the database queries for users, sessions and links.
package repository

import (
	"database/sql"
	"errors"
)

var (
	// ErrNotFound means the requested row does not exist.
	ErrNotFound = errors.New("not found")
	// ErrConflict means a unique value, such as an email or alias, is already taken.
	ErrConflict = errors.New("conflict")
	// ErrLimit means the user has reached the maximum number of items.
	ErrLimit = errors.New("limit")
)

// Repositories groups the database access used by the HTTP handlers.
type Repositories struct {
	Users    *UserRepository
	Sessions *SessionRepository
	Links    *LinkRepository
	Keys     *KeyRepository
}

// New builds the repositories around a shared connection pool.
func New(db *sql.DB) Repositories {
	return Repositories{
		Users:    &UserRepository{db: db},
		Sessions: &SessionRepository{db: db},
		Links:    &LinkRepository{db: db},
		Keys:     &KeyRepository{db: db},
	}
}
