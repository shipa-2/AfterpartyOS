# AfterpartyOS distro (Kupfer-based)

This directory is the **AfterpartyOS** distribution tree. It is a fork of
[Kupfer](https://gitlab.com/kupfer/)'s mobile Linux bootstrap/build stack, kept
here so AfterpartyOS can build updated cross-compiled images in CI for several
phones from one repository.

AfterpartyOS is based on Kupfer: it reuses Kupfer's `kupferbootstrap`, package
recipes, flavours and Arch Linux ARM userland, and adds AfterpartyOS release
identity, local port packages/patches and a reproducible CI pipeline.

## Targets

Per-device feature status (standalone evidence, not inherited from any other
distribution) is in [`../docs/DEVICE_FEATURES.md`](../docs/DEVICE_FEATURES.md).

| Profile | Device | SoC | Desktop | Status |
| --- | --- | --- | --- | --- |
| `lavender` (default) | Xiaomi Redmi Note 7 Shenchao (`sdm660-xiaomi-lavender-shenchao`) | SDM660 | Plasma Mobile | CI image build; hardware support tracked in [`../lavender-kupfer/`](../lavender-kupfer/) |
| `lavender-boe` / `lavender-tianma` | Other Redmi Note 7 panel variants | SDM660 | Plasma Mobile | CI image build; hardware-unverified variants |
| `markw` | Xiaomi Redmi 4 Prime (`msm8953-xiaomi-markw`) | MSM8953 | Plasma Mobile | Hardware boot/display/SSH/GPU verified on test unit (2026-12-26); touch driver binds; remaining hardware tests in [`../markw-kupfer/`](../markw-kupfer/) |

`markw` uses the `msm8953-mainline` Linux 7.1.3 kernel configuration with
PMI8950 torch/flash, `mdss,r63350` panel, FT5336 touchscreen and LED-label
patches. It boots a plain Android boot image directly from the stock
bootloader (no `lk2nd`/qhypstub). Vendor GPU zap firmware
(`a506_zap.mdt`, `.b00`, `.b01`, `.b02`) is not redistributed in this
repository; copy the phone's own files from the stock `cust`/vendor partition
when preparing a production image (`../markw-kupfer/docs/TESTING.md`).

## Layout

```text
afterparty/
├── README.md                         this file
├── AGENTS.md                         contributor/AI-agent rules
├── PLAN.md                           checkpoints and verification status
├── docs/CI.md                        runner troubleshooting and copy-paste diagnostics
├── config/kupferbootstrap.toml.in    profile + portable path template
├── kupferbootstrap/                  fork of Kupfer's bootstrap tool
├── pkgbuilds/                        AfterpartyOS package fork (Kupfer snapshot + local packages)
├── scripts/
│   ├── kbs.sh                        run forked kupferbootstrap with generated local config
│   ├── ci-build.sh                   no-sudo local/CI image build + artifact export
│   ├── validate.sh                   offline package/config checks
│   ├── make_sparse.py                RAW-only sparse userdata generator
│   └── check_sparse.py               sparse image SHA verification
└── .github/workflows/afterparty-build.yml (at repo root)
```

## Building locally or in CI

The CI workflow runs on a **self-hosted GitHub Actions runner** and assumes no
`sudo` is available. It needs either `docker` (preferred) or rootless `podman`
(the build script creates a `docker` shim automatically), Python 3 and Git.
Internet access is needed to download Arch/Kupfer packages and sources. The
builder image `afterparty-builder:local` is built automatically on first use and
cached on the runner.

```sh
# From the repository root; builds and exports one profile under dist/<profile>/
./afterparty/scripts/ci-build.sh lavender
./afterparty/scripts/ci-build.sh markw

# Offline validation only (inside a host/build container with makepkg)
./afterparty/scripts/validate.sh
```

Persistent caches default to `$HOME/.cache/afterparty/<profile>` and the Python
venv to `$HOME/.cache/afterparty/venv` so self-hosted runners do not redo all
cross-compilation work on every job. Override with `AFTERPARTY_CACHE_DIR` and
`AFTERPARTY_VENV`.

Troubleshooting the self-hosted runner/build is documented in [`docs/CI.md`](docs/CI.md).

For manual/developer use of the forked bootstrap directly:

```sh
export KUPFERBOOTSTRAP="$HOME/.cache/afterparty/venv/bin/kupferbootstrap"
./afterparty/scripts/kbs.sh packages build main/afterparty-release
./afterparty/scripts/kbs.sh image build
```

## Compilation model (cross, not target emulation)

AfterpartyOS uses Kupfer's **cross-compile** path (`crosscompile = true`,
`crossdirect = true`). Kernel, device, firmware, diagnostic and release/branding
packages are declared `_mode=cross` and are compiled in the native `x86_64`
build chroot with the `aarch64` cross toolchain; the kernel is built with
`LLVM=1` targeting `ARCH=arm64`.

Kupfer's `crossdirect` and `qemu-user-static-bin` packages are part of
Kupfer's foreign-chroot plumbing (running `pacman`/scriptlets and upstream
`_mode=host` packages inside the `aarch64` rootfs). They are not used to compile
AfterpartyOS's `_mode=cross` kernel/device packages.

## CI outputs and flashing

`ci-build.sh` exports to `dist/<profile>/`:

- `aboot.img` — Android boot image extracted from the Kupfer boot partition image;
  this is the file flashed to `boot` on Android-v0 devices like lavender
- `aboot.bin` — when present (lk2nd devices; `markw` no longer uses lk2nd),
  complete lk2nd+qhypstub+Android boot image from the boot filesystem
- `boot-partition.img` — full Kupfer boot partition image
- `root.img.zst` — compressed root filesystem image
- `userdata.rawsparse.img.zst` or `userdata.rawsparse.img.zst.part-XX` — RAW-only
  sparse userdata image (split below GitHub's 2 GB per-asset limit)
- `build-info.txt`, `SHA256SUMS`

For split userdata parts:

```sh
cat lavender-userdata.rawsparse.img.zst.part-* > userdata.rawsparse.img.zst
zstd -d userdata.rawsparse.img.zst -o userdata.rawsparse.img
sha256sum -c SHA256SUMS   # after retrieving matching checksums
```

Flashing is device-specific. Read [`../docs/SAFETY.md`](../docs/SAFETY.md) and
the port's `docs/FLASHING.md` first. For lavender see
[`../lavender-kupfer/docs/FLASHING.md`](../lavender-kupfer/docs/FLASHING.md).

## Attribution

AfterpartyOS is built on Kupfer (`kupferbootstrap`, package recipes and
flavours), upstream pmaports references, `sdm660-mainline/linux`,
`msm8953-mainline/linux`, Cheip OS patches, markw bring-up patches and
many upstream kernel/userspace projects. Preserve upstream headers, SPDX tags
and package licenses. See [`LICENSE`](kupferbootstrap/LICENSE) for the forked
bootstrap license and each package's `PKGBUILD`/license files for package terms.
