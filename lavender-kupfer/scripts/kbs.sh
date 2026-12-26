#!/bin/sh
# Run kupferbootstrap from the repository root with the local config, so the
# relative paths in kupferbootstrap.toml resolve regardless of the caller's cwd.
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$ROOT"

KBS="${KUPFERBOOTSTRAP:-kupferbootstrap}"

# kupferbootstrap expects its pkgbuilds directory to be a git checkout. The hub
# ships the pkgbuilds snapshot as plain files, so initialise a local snapshot
# repository on first use (generated files are ignored by pkgbuilds/.gitignore).
if [ ! -d "$ROOT/pkgbuilds/.git" ]; then
    echo "Initialising local pkgbuilds snapshot git repo..." >&2
    git -C "$ROOT/pkgbuilds" init -q -b lavender-sdm660
    git -C "$ROOT/pkgbuilds" add -A
    GIT_AUTHOR_NAME="AfterpartyOS" GIT_AUTHOR_EMAIL="afterparty@localhost" \
    GIT_COMMITTER_NAME="AfterpartyOS" GIT_COMMITTER_EMAIL="afterparty@localhost" \
        git -C "$ROOT/pkgbuilds" commit -q -m "Local pkgbuilds snapshot"
fi

# Resolve the relative paths from the committed config to absolute paths for
# kupferbootstrap (losetup/image operations require absolute paths, while the
# repo keeps portable relative defaults). Generated config lives in .cache/.
LOCAL_CONFIG="$ROOT/.cache/kupferbootstrap.local.toml"
mkdir -p "$ROOT/.cache"
python3 - "$ROOT/kupferbootstrap.toml" "$LOCAL_CONFIG" "$ROOT" <<'PYEOF'
import sys
from pathlib import Path
src, dst, root = sys.argv[1], sys.argv[2], sys.argv[3]
s = Path(src).read_text()
s = s.replace('cache_dir = ".cache"', f'cache_dir = "{root}/.cache"')
s = s.replace('pkgbuilds = "pkgbuilds"', f'pkgbuilds = "{root}/pkgbuilds"')
Path(dst).write_text(s)
PYEOF

exec "$KBS" -C "$LOCAL_CONFIG" "$@"
