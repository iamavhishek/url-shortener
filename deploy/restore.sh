#!/bin/sh
# Restore a Snip dump into the running database. Run this on the host.
set -eu

if [ "$#" -ne 1 ]; then
	echo "usage: $0 FILE" >&2
	exit 2
fi

file=$1
if [ ! -f "$file" ]; then
	echo "no such file: $file" >&2
	exit 1
fi

here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
compose() {
	docker compose -f "$here/compose.yml" "$@"
}

if ! compose exec -T db pg_restore --list < "$file" >/dev/null; then
	echo "not a valid dump: $file" >&2
	exit 1
fi

printf 'This replaces all data in the database. Type restore to continue: '
read -r answer
if [ "$answer" != "restore" ]; then
	echo "Aborted." >&2
	exit 1
fi

compose stop api

# Everything happens in one transaction, so a failure leaves the data as it was.
# Dropping the schema first also removes tables that are newer than the backup.
status=0
if ! compose exec -T db sh -c '
	set -eu
	umask 077
	work=$(mktemp -d)
	trap "rm -rf \"$work\"" EXIT
	cat > "$work/dump"
	pg_restore --no-owner -f "$work/sql" "$work/dump"
	psql -q -U snip -d snip --single-transaction -v ON_ERROR_STOP=1 \
		-c "DROP SCHEMA public CASCADE" -c "CREATE SCHEMA public" -f "$work/sql"
' < "$file" >/dev/null; then
	echo "Restore failed. The data is unchanged." >&2
	status=1
fi

# Also runs the migrations, which an older backup needs.
if ! compose up -d api; then
	echo "could not start api" >&2
	status=1
fi

if [ "$status" -eq 0 ]; then
	echo "Restored $file"
fi
exit "$status"
