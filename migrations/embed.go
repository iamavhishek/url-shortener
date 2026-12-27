// Package migrations bundles the SQL files with the migrator command.
package migrations

import "embed"

//go:embed *.sql
var Files embed.FS
