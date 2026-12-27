#!/bin/sh
# Dump the Snip database at startup, then once a day, keeping 14 days.
set -eu
umask 077

dir=${BACKUP_DIR:-/backups}
mkdir -p "$dir"

backup() {
	stamp=$(date -u +%Y-%m-%dT%H%M%SZ)
	tmp="$dir/.snip-$stamp.dump.tmp"
	if ! pg_dump -Fc -f "$tmp"; then
		rm -f "$tmp"
		return 1
	fi
	if ! pg_restore --list "$tmp" >/dev/null 2>&1; then
		rm -f "$tmp"
		return 1
	fi
	# Old backups go only once the new one is in place.
	mv "$tmp" "$dir/snip-$stamp.dump" || return 1
	rotate
}

# Runs once a day, so removing files older than 13 days keeps none past 14.
rotate() {
	find "$dir" -maxdepth 1 -type f -name 'snip-*.dump' -mmin +18720 -delete
}

# Left behind when the last run was cut off.
rm -f "$dir"/.snip-*.dump.tmp

while :; do
	if backup; then
		sleep 86400
	else
		echo "backup failed; retrying in 1 hour" >&2
		sleep 3600
	fi
done
