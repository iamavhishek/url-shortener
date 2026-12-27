#!/bin/sh
# Download IPLocate's free ip-to-country database for local lookups.
set -eu
mkdir -p data
tmp=$(mktemp data/country.XXXXXX)
trap 'if [ -f "$tmp" ]; then unlink "$tmp"; fi' EXIT
curl -fsSL --retry 4 --retry-all-errors "https://github.com/iplocate/ip-address-databases/raw/refs/heads/main/ip-to-country/ip-to-country.mmdb" -o "$tmp"
if ! LC_ALL=C grep -aq 'MaxMind.com' "$tmp"; then
	echo "Downloaded file is not a valid MaxMind database" >&2
	exit 1
fi
mv "$tmp" data/country.mmdb
