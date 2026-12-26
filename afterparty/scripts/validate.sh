#!/bin/bash
# Offline validation for the AfterpartyOS fork and its packages.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PKGBUILDS="$ROOT/pkgbuilds"
KBS="${KUPFERBOOTSTRAP:-kupferbootstrap}"
PACKAGES=(
    main/afterparty-release
    linux/sdm660
    device/device-sdm660-common
    device/device-sdm660-xiaomi-lavender
    firmware/firmware-sdm660-xiaomi-lavender
    plasma_mobile/plasma-camera
    device/qcom-diag
    linux/msm8953
    device/device-msm8953-xiaomi-markw
    firmware/msm8953-xiaomi-markw
)
echo "==> 1. kupferbootstrap packages check"
KUPFERBOOTSTRAP="$KBS" "$ROOT/scripts/kbs.sh" packages check "${PACKAGES[@]}"
echo "==> 2. PKGBUILD syntax + SRCINFO"
for pkg in "${PACKAGES[@]}"; do
    dir="$PKGBUILDS/$pkg"
    bash -n "$dir/PKGBUILD"
    (cd "$dir" && makepkg --printsrcinfo >/dev/null)
    echo "ok: $pkg"
done
echo "==> 3. Local file hashes"
python3 - "$PKGBUILDS" <<'PY'
import hashlib, pathlib, sys
root=pathlib.Path(sys.argv[1])
def h(rel): return hashlib.sha512((root/rel).read_bytes()).hexdigest()
# files that are referenced from local source arrays; verify they exist and are non-empty
for rel in [
    'main/afterparty-release/os-release','main/afterparty-release/afterparty-release.install',
    'device/device-msm8953-xiaomi-markw/deviceinfo','device/device-msm8953-xiaomi-markw/machine-info',
    'firmware/msm8953-xiaomi-markw/README','linux/msm8953/config-msm8953.aarch64',
    'linux/msm8953/0001-leds-qcom-pmi8950-torch-and-dts.patch',
    'linux/msm8953/0002-arm64-dts-msm8953-xiaomi-markw-enable-pmi8950-flash-led.patch',
    'device/device-sdm660-xiaomi-lavender/lavender-modem-watch',
    'device/device-sdm660-xiaomi-lavender/lavender-location',
    'device/qcom-diag/PKGBUILD',
]:
    p=root/rel
    if not p.exists() or p.stat().st_size==0:
        raise SystemExit(f'missing/empty: {rel}')
print('local package files present')
PY
echo "All AfterpartyOS validation checks passed."
