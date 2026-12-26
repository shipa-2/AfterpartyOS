# AfterpartyOS distro plan and status

Last updated: 2026-12-26.

Goal: maintain AfterpartyOS, a Kupfer-based mobile Linux distribution that
cross-compiles installable images in CI for a small set of phones, starting
with Xiaomi Redmi Note 7 (`lavender`, SDM660) and Xiaomi Redmi 4 Prime
(`markw`, MSM8953).

## Checkpoints

| Checkpoint | Status |
| --- | --- |
| CP1 — Fork Kupfer bootstrap + package snapshot under `afterparty/` | done |
| CP2 — AfterpartyOS release identity package + fork defaults | done (package built during image build) |
| CP3 — Profiles/config for lavender variants + markw | done |
| CP4 — No-sudo self-hosted CI workflow + artifact export | workflow + scripts added; builder image builds locally with Docker legacy builder; first runner build pending |
| CP5 — Lavender image built from AfterpartyOS tree in CI | pending CI run |
| CP6 — Markw image built from AfterpartyOS tree in CI | local host image built and hardware-booted 2026-12-26 (plain boot image, no lk2nd); repo now includes panel/touch/torch-label patches and `deviceinfo_lk2nd` removed; CI run + rebuild verification pending |
| CP7 — Modem/GPS and remaining lavender hardware checkpoints | tracked in [`../lavender-kupfer/PLAN.md`](../lavender-kupfer/PLAN.md) |

## Verified locally (2026-12-26 host x86_64)

- `afterparty-builder:local` built from `afterparty/kupferbootstrap/Dockerfile`
  with `DOCKER_BUILDKIT=0` (no buildx needed).
- `afterparty/scripts/validate.sh` passed inside `afterparty-builder:local` for
  all distro packages.
- Cross-compiled packages built with `_mode=cross` in the native x86_64 build
  chroot: `main/afterparty-release` (0.1-1), `firmware/msm8953-xiaomi-markw`
  (0.1-1), `linux/msm8953` (7.1.3-1, including
  `leds-qcom-pmi8950-torch.ko` and `msm8953-xiaomi-markw.dtb`),
  `device/device-msm8953-xiaomi-markw` (0.1-1) and `device/qcom-diag`
  (0_git20250324-2, cross-linked with `--sysroot=/chroots/build_aarch64`).
- `cross/qemu-user-static-bin` updated to Debian `10.0.13+ds-0+deb13u1`
  because the old pool file was removed (infrastructure for KBS foreign-chroot
  plumbing; target packages are cross-compiled, not emulated).
- Local markw image build verified on host x86_64:
  `msm8953-xiaomi-markw-plasma-mobile-full.img` (8,464,105,472 bytes).
- Markw hardware bring-up (2026-12-26/27): plain `aboot.img` booted from stock
  bootloader to Plasma Mobile lockscreen; display `mdss,r63350`, Adreno GPU
  with phone's own `a506_zap.*` copied from stock `cust`, RNDIS SSH
  (`172.16.42.1`), and EDT FT5336 touch (`edt_ft5x06`) verified/bound; torch
  sysfs toggle works (`white:torch` before patch `0005` renames to DT label
  `white:flash`). `lk2nd`/qhypstub removed from markw device package.

## Implemented in this tree

- `kupferbootstrap/`: vendored fork of Kupfer bootstrap with:
  - static package version and `afterparty-bootstrap` / `kupferbootstrap` console scripts
  - local builder image `afterparty-builder:local` (no registry pull required)
  - default hostname `afterparty`
  - `afterparty-release` added to base local packages
  - post-install step copying `/usr/lib/afterparty/os-release` to `/usr/lib/os-release`
- `pkgbuilds/`: snapshot of the Kupfer package recipes plus:
  - local lavender packages/patches already used by `../lavender-kupfer/`
  - `main/afterparty-release`
  - `linux/msm8953` updated to `msm8953-mainline` `v7.1.3-r0` with the
    markw kernel config, PMI8950 torch/flash LED driver/DTS patches,
    `mdss,r63350` panel patch, FT5336 touch patch, LED DT-label patch and
    `CONFIG_LEDS_QCOM_PMI8950_TORCH=m` (appended via `extra_config`)
  - `device/device-msm8953-xiaomi-markw` (plain boot, no lk2nd, adds
    `panel_mdss_r63350` early module) and placeholder
    `firmware/msm8953-xiaomi-markw`
- `scripts/ci-build.sh`: builds inside Docker/Podman with no host sudo, exports
  boot image (`aboot.img`), RAW-only sparse userdata (zstd, split <2 GB),
  root image, build info and SHA-256 sums.
- `.github/workflows/afterparty-build.yml`: self-hosted matrix for `lavender`
  and `markw`, artifact upload, and tag release publishing.

## Known limitations / next steps

- [ ] Run the first self-hosted CI workflow and verify `afterparty-builder:local`
  builds cleanly with only `docker`/`podman` access and no `sudo`.
- [ ] Validate lavender image from the AfterpartyOS tree on hardware (same
  flashing safety rules as `../lavender-kupfer/`).
- [ ] Rebuild markw image with committed patches `0002`–`0005` and validate
  out-of-the-box boot, touch gesture, `white:flash` LED/Plasma torch tile, then
  Wi-Fi/Bluetooth/audio/modem/GPS/cameras/charging/suspend. GPU zap blobs must
  still be copied from stock `cust` into the production image (not committed).
- [ ] Lavender modem/GPS checkpoint still open; see `../lavender-kupfer/PLAN.md`.
