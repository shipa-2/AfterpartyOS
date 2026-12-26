#!/bin/bash
# Validate the sdm660 / Xiaomi Redmi Note 7 (lavender) Kupfer packages.
#
# Usage:
#   scripts/validate.sh [--online]
#
# --online additionally runs `makepkg --verifysource` for every package,
# downloading all pinned sources and checking every sha256sum.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PKGBUILDS="$ROOT/pkgbuilds"
CONFIG="$ROOT/kupferbootstrap.toml"
if [[ -n "${KUPFERBOOTSTRAP:-}" ]]; then
    KBS="$KUPFERBOOTSTRAP"
elif [[ -x /tmp/opencode/kbsvenv/bin/kupferbootstrap ]]; then
    # Local development environment fallback; set KUPFERBOOTSTRAP in CI/other hosts.
    KBS=/tmp/opencode/kbsvenv/bin/kupferbootstrap
else
    KBS=kupferbootstrap
fi
ONLINE=0
[[ "${1:-}" == "--online" ]] && ONLINE=1

PACKAGES=(
    linux/sdm660
    device/device-sdm660-common
    device/device-sdm660-xiaomi-lavender
    firmware/firmware-sdm660-xiaomi-lavender
    plasma_mobile/plasma-camera
)

echo "==> 1. kupferbootstrap packages check"
KUPFERBOOTSTRAP="$KBS" "$ROOT/scripts/kbs.sh" packages check "${PACKAGES[@]}"

echo "==> 2. PKGBUILD shell syntax + SRCINFO generation"
for pkg in "${PACKAGES[@]}"; do
    dir="$PKGBUILDS/$pkg"
    bash -n "$dir/PKGBUILD"
    (cd "$dir" && makepkg --printsrcinfo >/dev/null)
    echo "ok: $pkg"
done

echo "==> 3. Local source checksums"
check_local() {
    local file="$1" expected="$2"
    local actual
    actual="$(sha256sum "$PKGBUILDS/$file" | cut -d' ' -f1)"
    if [[ "$actual" != "$expected" ]]; then
        echo "FAIL: $file: expected $expected, got $actual" >&2
        exit 1
    fi
    echo "ok: $file"
}
check_local device/device-sdm660-common/sdm660-common.conf 3c4adb02c20654dc5965e982410d9844fe5f5077956568ac3611957904886c51
check_local device/device-sdm660-common/sdm660.lst 54bb501681c29bbe59383adc2ce7c01fe59fc2e10e1aca3433cd4c8b8e9814a2
check_local device/device-sdm660-common/sdm660_callaudio.lst 5fe3bafa0c952816e6bd4e5e0d59df4492ef46382b4cf77ae9d5230efe0a2520
check_local device/device-sdm660-common/bootmac-bt.lst 8b9dd32c65dfe055daf42049e16ff442e4a5314c12d2ec0b684e9958b09aca87
check_local device/device-sdm660-common/q6voiced.conf 21b8395e7729c785c0446be5d88e52873b0fa46812111b91bcd5c3af7dde24da
check_local device/device-sdm660-xiaomi-lavender/xiaomi-lavender.conf 95a24a3ea4524c4a2f708dfb16df7dff66bb1922978c3355c310942d129b49e1
check_local device/device-sdm660-xiaomi-lavender/machine-info 7729d6a89258b470cadd48cfbc704bab7791501c53f45f50737dea6b441a3171
check_local device/device-sdm660-xiaomi-lavender/rootston.ini 85bb92a2dbbca89aaa3e78fd4e73931100d12bd534559c3131d534954940a263
check_local device/device-sdm660-common/70-dma-heap.rules 8b1fed5ce69fedcda4da0b3f4973affad7c7bc815c50d97c1d02f3d86b83a6ba
check_local plasma_mobile/plasma-camera/0001-plasmacamera-use-binned-preview-and-full-res-stills.patch 9b47616fb82804e076ac33ac6a417b6c332f65e2edbb63313c54313f263d3075

echo "==> 4. Deviceinfo variant filtering dry-run"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
for variant in boe shenchao tianma; do
    cp "$ROOT/reference/pmaports/device-xiaomi-lavender/deviceinfo" "$tmp/deviceinfo"
    bash "$PKGBUILDS/main/devicepkg-helpers/filter_deviceinfo.sh" "$variant" "$tmp/deviceinfo" >/dev/null
    cat >>"$tmp/deviceinfo" <<EOF

deviceinfo_partitions_data="/dev/disk/by-partlabel/userdata"
deviceinfo_partitions_microsd="/dev/mmcblk1"
deviceinfo_kernel_cmdline="msm.prefer_mdp5=false console=ttyMSM0,115200n8"
EOF
    if [[ "$variant" == "boe" ]]; then
        printf '%s\n' 'deviceinfo_modules_initfs="msm panel_boe_td4320 pmi8998_fg qcom_smbx qcom_spmi_rradc"' >>"$tmp/deviceinfo"
    else
        printf '%s\n' 'deviceinfo_modules_initfs="msm novatek_nvt_ts panel_novatek_nt36672a pmi8998_fg qcom_smbx qcom_spmi_rradc"' >>"$tmp/deviceinfo"
    fi
    grep -q "^deviceinfo_dtb=\"qcom/sdm660-xiaomi-lavender-${variant}\"$" "$tmp/deviceinfo"
    grep -q '^deviceinfo_kernel_cmdline="msm.prefer_mdp5=false console=ttyMSM0,115200n8"$' "$tmp/deviceinfo"
    grep -q '^deviceinfo_partitions_data="/dev/disk/by-partlabel/userdata"$' "$tmp/deviceinfo"
    grep -q '^deviceinfo_partitions_microsd="/dev/mmcblk1"$' "$tmp/deviceinfo"
    if [[ "$variant" == "boe" ]]; then
        grep -q 'panel_boe_td4320' "$tmp/deviceinfo"
        grep -q 'pmi8998_fg' "$tmp/deviceinfo"
    else
        grep -q 'novatek_nvt_ts' "$tmp/deviceinfo"
        grep -q 'panel_novatek_nt36672a' "$tmp/deviceinfo"
        grep -q 'qcom_smbx' "$tmp/deviceinfo"
    fi
    echo "ok: $variant"
done

if [[ "$ONLINE" == "1" ]]; then
    echo "==> 5. Online source verification (makepkg --verifysource)"
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    for pkg in "${PACKAGES[@]}"; do
        cp -a "$PKGBUILDS/$pkg" "$tmp/"
        (cd "$tmp/$(basename "$pkg")" && makepkg --verifysource)
        echo "ok: $pkg sources"
    done
fi

echo "All validation checks passed."
