// Package migrations bundles the SQL files with both Go commands.
package migrations

import "embed"

//go:embed *.sql
var Files embed.FS
