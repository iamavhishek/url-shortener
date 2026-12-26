#!/bin/sh
# Start the project database on macOS using Apple's container CLI.
set -eu
container system status >/dev/null 2>&1 || container system start
if ! container list -aq | grep -qx snip-db; then
  if ! container volume list -q | grep -qx snip-data; then
    container volume create snip-data
  fi
  container run -d --name snip-db -p 127.0.0.1:55432:5432 \
    -v snip-data:/var/lib/postgresql/data \
    -e PGDATA=/var/lib/postgresql/data/pgdata -e POSTGRES_USER=snip -e POSTGRES_PASSWORD=snip -e POSTGRES_DB=snip \
    postgres:17-alpine
elif ! container list -q | grep -qx snip-db; then
  container start snip-db
fi

# Wait for the final PostgreSQL process to accept TCP connections.
tries=0
until container exec snip-db pg_isready -h 127.0.0.1 -U snip -d snip >/dev/null; do
  tries=$((tries + 1))
  if [ "$tries" -ge 45 ]; then
    echo 'PostgreSQL startup timed out. Check container logs snip-db.' >&2
    exit 1
  fi
  sleep 1
done

exists=$(container exec snip-db psql -U snip -d snip -Atc "SELECT 1 FROM pg_database WHERE datname='snip_test'")
if [ "$exists" != 1 ]; then
  container exec snip-db createdb -U snip snip_test
fi
container exec snip-db psql -U snip -d snip_test -c 'SELECT current_database(), 1 AS ready'
