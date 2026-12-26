#!/bin/sh
# Download the current DB-IP City Lite edition for local lookups.
set -eu
mkdir -p data
month=${1:-$(date +%Y-%m)}
tmp=$(mktemp data/city.XXXXXX)
trap 'for file in "$tmp" "$tmp.gz"; do if [ -f "$file" ]; then unlink "$file"; fi; done' EXIT
curl -fsSL --retry 2 "https://download.db-ip.com/free/dbip-city-lite-$month.mmdb.gz" -o "$tmp.gz"
gzip -dc "$tmp.gz" > "$tmp"
mv "$tmp" data/city.mmdb
