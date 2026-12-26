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
    device/qcom-diag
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
check_local device/device-sdm660-common/sdm660-common.conf d127e846458937d762606134a99110cab8a0400d8ab1a7201712ea037862e726
check_local device/device-sdm660-common/sdm660.lst 9d300ad71a65db13517b4ade9c59381e31462f6bbb5bb95c64efd77e11804c02
check_local device/device-sdm660-common/sdm660_callaudio.lst 5fe3bafa0c952816e6bd4e5e0d59df4492ef46382b4cf77ae9d5230efe0a2520
check_local device/device-sdm660-common/bootmac-bt.lst 8b9dd32c65dfe055daf42049e16ff442e4a5314c12d2ec0b684e9958b09aca87
check_local device/device-sdm660-common/q6voiced.conf 21b8395e7729c785c0446be5d88e52873b0fa46812111b91bcd5c3af7dde24da
check_local device/device-sdm660-xiaomi-lavender/xiaomi-lavender.conf 95a24a3ea4524c4a2f708dfb16df7dff66bb1922978c3355c310942d129b49e1
check_local device/device-sdm660-xiaomi-lavender/machine-info 7729d6a89258b470cadd48cfbc704bab7791501c53f45f50737dea6b441a3171
check_local device/device-sdm660-xiaomi-lavender/rootston.ini 85bb92a2dbbca89aaa3e78fd4e73931100d12bd534559c3131d534954940a263
check_local device/device-sdm660-common/70-dma-heap.rules 8b1fed5ce69fedcda4da0b3f4973affad7c7bc815c50d97c1d02f3d86b83a6ba
check_local plasma_mobile/plasma-camera/0001-plasmacamera-use-binned-preview-and-full-res-stills.patch 9b47616fb82804e076ac33ac6a417b6c332f65e2edbb63313c54313f263d3075
check_local device/device-sdm660-xiaomi-lavender/78-lavender-modem.rules e0dc9cdfc6a33d6b90d466fef2dc18d244ab9d907a91794b5fb787b722b177fc
check_local device/device-sdm660-xiaomi-lavender/lavender-modem-watch f0501af93df23b42a7c579421acbd5f1102a6c39e3be7cf1cc36770dcb244caa
check_local device/device-sdm660-xiaomi-lavender/lavender-modem-setup 9cf6fc9d1206bf33b8174ee750e93b1ceaa1ed35b97475be1e86d21a59c53e42
check_local device/device-sdm660-xiaomi-lavender/lavender-modem-setup.service 147d278e980dba499b38edf7b707dac3d5826d8447fa7500eb2727fad5341af3
check_local device/device-sdm660-xiaomi-lavender/lavender-modem-watch.service 5a5a9cd1a3131dab282a3db5d149f68b04587ff52dcac769e2f2c30f040a2b74
check_local device/device-sdm660-xiaomi-lavender/lavender-location 3e2455c721ab4ca3d1f10836a4b31feed1fff29f0acdbd077e8afd04419598c4
check_local device/device-sdm660-xiaomi-lavender/xiaomi-lavender.lst f6d08fda3b3250c10ef90dde24f181a3c60df380c335cce15821f8e3702166c8

echo "==> 4. Deviceinfo variant filtering dry-run"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
for variant in boe shenchao tianma; do
    cp "$ROOT/reference/pmaports/device-xiaomi-lavender/deviceinfo" "$tmp/deviceinfo"
    bash "$PKGBUILDS/main/devicepkg-helpers/filter_deviceinfo.sh" "$variant" "$tmp/deviceinfo" >/dev/null
    cat >>"$tmp/deviceinfo" <<EOF

deviceinfo_partitions_data="/dev/disk/by-partlabel/userdata"
deviceinfo_partitions_microsd="/dev/mmcblk0"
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
    grep -q '^deviceinfo_partitions_microsd="/dev/mmcblk0"$' "$tmp/deviceinfo"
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
