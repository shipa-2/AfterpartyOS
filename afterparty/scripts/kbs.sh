#!/bin/sh
# Run the AfterpartyOS fork of kupferbootstrap with a generated local config.
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
REPO_ROOT="$(CDPATH= cd -- "$ROOT/.." && pwd)"
CACHE_DIR="${AFTERPARTY_CACHE_DIR:-$ROOT/.cache}"
KBS="${KUPFERBOOTSTRAP:-afterparty-bootstrap}"

mkdir -p "$CACHE_DIR"

# kupferbootstrap expects pkgbuilds to be a git checkout. The repository ships
# the package recipes as plain files, so create a local snapshot repo if needed.
if [ ! -d "$ROOT/pkgbuilds/.git" ]; then
    echo "Initialising local pkgbuilds snapshot git repo..." >&2
    git -C "$ROOT/pkgbuilds" init -q -b main
    git -C "$ROOT/pkgbuilds" add -A
    GIT_AUTHOR_NAME="AfterpartyOS" GIT_AUTHOR_EMAIL="afterparty@localhost" \
    GIT_COMMITTER_NAME="AfterpartyOS" GIT_COMMITTER_EMAIL="afterparty@localhost" \
        git -C "$ROOT/pkgbuilds" commit -q -m "AfterpartyOS pkgbuilds snapshot"
fi

LOCAL_CONFIG="$CACHE_DIR/kupferbootstrap.local.toml"
python3 - "$ROOT/config/kupferbootstrap.toml.in" "$LOCAL_CONFIG" "$ROOT/pkgbuilds" "$CACHE_DIR" <<'PYEOF'
import sys
from pathlib import Path
src, dst, pkgbuilds, cache_dir = sys.argv[1:5]
s = Path(src).read_text()
def esc(p): return p.replace('\\', '\\\\').replace('"', '\\"')
s = s.replace('@CACHE_DIR@', esc(cache_dir))
s = s.replace('@PKGBUILDS@', esc(pkgbuilds))
Path(dst).parent.mkdir(parents=True, exist_ok=True)
Path(dst).write_text(s)
PYEOF

exec "$KBS" -C "$LOCAL_CONFIG" "$@"
