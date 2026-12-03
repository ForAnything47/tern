#!/usr/bin/env bash
# Build and install the desktop client, its sibling proxy and the user's launcher.
set -euo pipefail
cd "$(dirname "$0")/.."
case "${1:-}" in
    '') profile=release; flags=(--release) ;;
    --debug) profile=debug; flags=() ;;
    *) echo 'usage: install-linux.sh [--debug]' >&2; exit 2 ;;
esac
cargo build --locked "${flags[@]}" -p tern -p tern-server
target=$(cargo metadata --locked --format-version 1 --no-deps | python3 -c 'import json,sys; print(json.load(sys.stdin)["target_directory"])')
bindir="$HOME/.local/bin"
data="${XDG_DATA_HOME:-}"
[[ $data = /* ]] || data="$HOME/.local/share"
install -d "$bindir" "$data/applications"
install -m 755 "$target/$profile/tern" "$target/$profile/tern-server" "$bindir/"
python3 - "$bindir/tern" "$data/applications/tern.desktop" <<'PY'
from pathlib import Path
import sys

# Exec has its own quoting rules, followed by desktop-entry string escaping.
exe = sys.argv[1].replace('%', '%%')
for char in ('\\', '"', '`', '$'):
    exe = exe.replace(char, '\\' + char)
exe = exe.replace('\\', '\\\\')
Path(sys.argv[2]).write_text(
    '[Desktop Entry]\nType=Application\nName=tern\n'
    f'Exec="{exe}"\nTerminal=false\nCategories=Development;\nStartupWMClass=tern\n',
    encoding='utf-8',
)
PY
echo "Installed $bindir/tern and $data/applications/tern.desktop"
