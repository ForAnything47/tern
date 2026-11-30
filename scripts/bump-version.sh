#!/usr/bin/env bash
# Sets the workspace version to 0.<YYYYMMDD>.<n> using today's local date.
# n starts at 0 each day and counts up for later releases on the same day.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
today="$(date +%Y%m%d)"
current="$(sed -n 's/^version = "\(.*\)"$/\1/p' "$root/Cargo.toml" | head -n 1)"
IFS=. read -r _ day n <<< "$current"

if [[ "$day" == "$today" ]]; then
	next="0.$today.$((n + 1))"
else
	next="0.$today.0"
fi

sed -i '' "s/^version = \"$current\"$/version = \"$next\"/" "$root/Cargo.toml"
cargo update --workspace --offline --manifest-path "$root/Cargo.toml" --quiet
echo "$next"
