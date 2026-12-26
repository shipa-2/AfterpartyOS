#!/bin/bash
# Build an AfterpartyOS image on a self-hosted runner without sudo.
# Use the legacy builder by default; some self-hosted runners have docker but no buildx.
export DOCKER_BUILDKIT=0
# Usage: ci-build.sh [profile]   (profiles: lavender, lavender-boe, lavender-tianma, markw)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO_ROOT="$(cd "$ROOT/.." && pwd)"
PROFILE="${1:-lavender}"
CACHE_BASE="${AFTERPARTY_CACHE_DIR:-$HOME/.cache/afterparty}"
export AFTERPARTY_CACHE_DIR="$CACHE_BASE/$PROFILE"
CACHE_DIR="$AFTERPARTY_CACHE_DIR"
VENV="${AFTERPARTY_VENV:-$CACHE_BASE/venv}"
DIST="${AFTERPARTY_DIST:-$REPO_ROOT/dist/$PROFILE}"

echo "==> AfterpartyOS CI build: profile=$PROFILE cache=$CACHE_DIR"
mkdir -p "$CACHE_DIR" "$DIST"

# Prefer docker; allow a podman-only runner by providing a docker shim.
if ! command -v docker >/dev/null 2>&1; then
    if command -v podman >/dev/null 2>&1; then
        mkdir -p "$CACHE_BASE/bin"
        ln -sf "$(command -v podman)" "$CACHE_BASE/bin/docker"
        export PATH="$CACHE_BASE/bin:$PATH"
        echo "Using podman via docker shim"
    else
        echo "ERROR: neither docker nor podman is available to the runner" >&2
        exit 1
    fi
fi

if [ "${AFTERPARTY_SKIP_BUILD:-0}" != "1" ]; then
    if [ ! -x "$VENV/bin/kupferbootstrap" ]; then
        python3 -m venv "$VENV"
    fi
    "$VENV/bin/pip" install -q -e "$ROOT/kupferbootstrap"
    export KUPFERBOOTSTRAP="$VENV/bin/kupferbootstrap"
    export KUPFERBOOTSTRAP_WRAPPED=

    # Refresh the local AfterpartyOS builder image from this checkout.
    # Docker layer caching makes this quick when the fork source is unchanged.
    echo "==> Building/refreshing afterparty-builder:local"
    docker build -t afterparty-builder:local "$ROOT/kupferbootstrap"

    echo "==> Running offline validation inside the builder image"
    # The runner has no guaranteed pacman/makepkg; validate in the image.
    # Run as container root (workspace files are chowned back afterwards).
    HOST_UID="$(id -u)"
    HOST_GID="$(id -g)"
    docker run --rm \
        -v "$ROOT:/afterparty:rw" \
        -w /afterparty \
        -e HOME=/tmp \
        -e GIT_CONFIG_COUNT=1 \
        -e GIT_CONFIG_KEY_0=safe.directory \
        -e GIT_CONFIG_VALUE_0='*' \
        -e KUPFERBOOTSTRAP=/app/bin/kupferbootstrap \
        -e AFTERPARTY_CACHE_DIR=/tmp/afterparty-validate-cache \
        afterparty-builder:local \
        sh -c "./scripts/validate.sh; rc=\$?; chown -R $HOST_UID:$HOST_GID /afterparty/pkgbuilds 2>/dev/null || true; exit \$rc"

    echo "==> Building image (Kupfer-derived cross-compile inside Docker)"
    (cd "$ROOT" && ./scripts/kbs.sh image build)
else
    echo "AFTERPARTY_SKIP_BUILD=1: reusing existing image artifacts in $CACHE_DIR/images"
fi

# Resolve the device/flavour of the profile from the generated config.
read -r DEVICE FLAVOUR < <(python3 - "$ROOT/config/kupferbootstrap.toml.in" "$ROOT/pkgbuilds" "$CACHE_DIR" "$PROFILE" <<'PYEOF'
import sys
from pathlib import Path
src, pkgbuilds, cache_dir, profile = sys.argv[1:5]
try:
    import tomllib
except ImportError:
    import tomli as tomllib
s = Path(src).read_text().replace('@CACHE_DIR@', cache_dir).replace('@PKGBUILDS@', pkgbuilds)
c = tomllib.loads(s)
profiles = c['profiles']
def resolve(name, seen=None):
    d = dict(profiles.get(name, {}))
    parent = d.get('parent')
    if parent:
        base = resolve(parent)
        base.update({k: v for k, v in d.items() if v is not None})
        d = base
    return d
p = resolve(profile)
print(p['device'], p['flavour'])
PYEOF
)
echo "==> Device=$DEVICE flavour=$FLAVOUR"
IMG_BOOT="$CACHE_DIR/images/${DEVICE}-${FLAVOUR}-boot.img"
IMG_FULL="$CACHE_DIR/images/${DEVICE}-${FLAVOUR}-full.img"
IMG_ROOT="$CACHE_DIR/images/${DEVICE}-${FLAVOUR}-root.img"
for f in "$IMG_BOOT" "$IMG_FULL"; do
    [ -f "$f" ] || { echo "ERROR: missing built image $f" >&2; exit 1; }
done

rm -rf "$DIST"
mkdir -p "$DIST"

# Extract the Android boot image (/aboot.img) from the 500M ext2 boot partition image.
if command -v debugfs >/dev/null 2>&1; then
    debugfs -R "dump /aboot.img $DIST/aboot.img" "$IMG_BOOT" >/dev/null 2>&1
else
    docker run --rm -v "$IMG_BOOT:/in/boot.img:ro" -v "$DIST:/dist" \
        afterparty-builder:local debugfs -R "dump /aboot.img /dist/aboot.img" /in/boot.img >/dev/null 2>&1
fi
[ -s "$DIST/aboot.img" ] || { echo "ERROR: failed to extract aboot.img" >&2; exit 1; }
# lk2nd devices (e.g. markw) also carry a complete lk2nd+qhypstub+Android
# image as /aboot.bin in the boot filesystem; export it when present.
if command -v debugfs >/dev/null 2>&1; then
    debugfs -R "dump /aboot.bin $DIST/aboot.bin" "$IMG_BOOT" >/dev/null 2>&1 || true
else
    docker run --rm -v "$IMG_BOOT:/in/boot.img:ro" -v "$DIST:/dist" \
        afterparty-builder:local sh -c 'debugfs -R "dump /aboot.bin /dist/aboot.bin" /in/boot.img' >/dev/null 2>&1 || true
fi
if [ ! -s "$DIST/aboot.bin" ]; then rm -f "$DIST/aboot.bin"; fi
cp "$IMG_BOOT" "$DIST/boot-partition.img"

# Generate the RAW-only sparse userdata image and verify it against full.img.
TMP_SPARSE="$CACHE_DIR/last-rawsparse.img"
rm -f "$TMP_SPARSE"
python3 "$ROOT/scripts/make_sparse.py" "$IMG_FULL" "$TMP_SPARSE"
python3 "$ROOT/scripts/check_sparse.py" "$IMG_FULL" "$TMP_SPARSE"

# Compress userdata; split into <2GB chunks so GitHub Releases accepts them.
if command -v zstd >/dev/null 2>&1; then
    zstd -q -T0 -10 -f "$TMP_SPARSE" -o "$DIST/userdata.rawsparse.img.zst"
else
    docker run --rm -v "$TMP_SPARSE:/in/sparse.img:ro" -v "$DIST:/dist" \
        afterparty-builder:local zstd -q -T0 -10 -f /in/sparse.img -o /dist/userdata.rawsparse.img.zst
fi
rm -f "$TMP_SPARSE"
if [ "$(stat -c%s "$DIST/userdata.rawsparse.img.zst")" -gt 1900000000 ]; then
    (cd "$DIST" && split -b 1900M -d -a 2 userdata.rawsparse.img.zst userdata.rawsparse.img.zst.part- && rm userdata.rawsparse.img.zst)
fi

# Also keep the root image compressed for debugging/advanced flashing.
if command -v zstd >/dev/null 2>&1; then
    zstd -q -T0 -10 -f "$IMG_ROOT" -o "$DIST/root.img.zst"
else
    docker run --rm -v "$IMG_ROOT:/in/root.img:ro" -v "$DIST:/dist" \
        afterparty-builder:local zstd -q -T0 -10 -f /in/root.img -o /dist/root.img.zst
fi

cat > "$DIST/build-info.txt" <<INFO
distribution=AfterpartyOS
base=Kupfer
profile=$PROFILE
device=$DEVICE
flavour=$FLAVOUR
commit=${GITHUB_SHA:-local}
built_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)
builder_image=afterparty-builder:local
INFO

(cd "$DIST" && sha256sum * > SHA256SUMS)
ls -lh "$DIST"
echo "==> Artifacts in $DIST"
