# Agent Guide

This directory is the `lavender-kupfer/` port inside the AfterpartyOS hub
repository. It is a hardware-porting workspace for running Kupfer (Arch Linux
for mobile) on Qualcomm phones, starting with the Xiaomi Redmi Note 7
(`lavender`, SDM660). The goal is to make Linux ports reproducible, testable and
easy for both humans and AI agents to extend to other phones.

Read this file before changing code. Then read `README.md`, `PLAN.md` and the
relevant document in this directory's `docs/`. The hub-level rules in the
repository root `AGENTS.md` also apply.

## Golden rules

1. **Never claim hardware support without evidence.** A package building or a
   driver probing is not the same as the feature working on the phone. Record
   logs, commands and results. Keep unverified items explicitly marked.
2. **Keep changes minimal and reversible.** Do not rewrite unrelated packages or
   delete user work. Preserve upstream comments and licenses.
3. **Treat the phone's bootloader as dangerous.** Flashing the wrong partition,
   a partial sparse image or an unverified boot image can brick or erase data.
   Follow `docs/FLASHING.md` exactly. Never invent partition names.
4. **Use the RAW-only sparse image for `userdata`.** This phone's bootloader
   corrupts ext4 with `FILL`/`DONT_CARE` sparse chunks. Always generate with
   `scripts/make_sparse.py` and verify the reconstructed SHA-256 matches
   `full.img` before flashing.
5. **Do not commit build artifacts or caches.** `.cache/`, `pkgbuilds/**/src/`,
   `pkgbuilds/**/pkg/`, downloaded kernel/firmware tarballs and generated
   packages are ignored. Commit source, patches, configs, scripts and docs.
6. **Update the docs with the code.** If you change a package, patch, hardware
   status, flash step or known limitation, update `README.md`, `PLAN.md` and
   the relevant `docs/` page in the same change.
7. **Prefer reusable solutions over lavender-only hacks.** A fix that belongs in
   `device-sdm660-common`, `linux/sdm660` or a helper script should be placed
   there so other SDM660 phones can reuse it. Device-specific wiring belongs in
   the device package.

## Repository map

| Path | Purpose |
| --- | --- |
| `README.md` | Project overview, status, quick start, repository map |
| `PLAN.md` | Checkpointed port plan and hardware verification status |
| `AGENTS.md` | Instructions for AI agents working in this repo |
| `docs/` | General port docs (overview, flashing, camera stack, hardware, testing, porting, attribution) |
| `fixes/<fix-slug>/README.md` | Per-fix docs: problem, implementing files, verification, caveats |
| `fixes/README.md` | Index/status of fixes |
| `scripts/` | Validation, build wrapper, UART and sparse image helpers |
| `pkgbuilds/` | Kupfer package snapshot with local port packages and patches |
| `reference/pmaports/` | Pinned postmarketOS reference files used for the port |
| `scripts/` | Validation, sparse image generation, UART and build helpers |
| `kupferbootstrap.toml` | Portable Kupfer build configuration (default Shenchao/Plasma) |

## Build and validation workflow

Run commands from the repository root. The helper `scripts/kbs.sh` changes to
the repo root and invokes `kupferbootstrap` with the local config; set
`KUPFERBOOTSTRAP=/path/to/kupferbootstrap` if it is not on `PATH`.

```sh
# Fast offline checks (package format, local hashes, variant filtering)
./scripts/validate.sh

# Build changed packages
./scripts/kbs.sh packages build linux/sdm660 \
    device/device-sdm660-common \
    device/device-sdm660-xiaomi-lavender \
    plasma_mobile/plasma-camera

# Build the default image (Shenchao panel, Plasma Mobile)
./scripts/kbs.sh image build
```

Before rebuilding the kernel, remove stale `pkgbuilds/linux/sdm660/src` and
`pkgbuilds/linux/sdm660/pkg` so patches are applied to a clean tree. When
changing a package, bump `pkgrel`, update any affected `sha256sums`, and run
`scripts/validate.sh` (add `--online` to verify remote sources).

## Hardware testing workflow

- UART is the reliable debug channel: `/dev/ttyUSB0`, 115200 8N1, user `shipa`
  (config default password `1`). Use `scripts/uart_login.py` to run commands and
  capture logs. Avoid interactive-only steps when a shell command can prove the
  result.
- Camera validation: list cameras with `cam -l`, capture stills with `cam`, and
  inspect `/dev/media*`, `/dev/video*`, `/dev/dma_heap/*` and kernel logs.
- The known-working camera DMA-buf path uses `/dev/dma_heap/system` only;
  `70-dma-heap.rules` keeps CMA heaps root-only. Do not broaden `video` group
  access to CMA heaps to work around fragmentation.
- Avoid `fastboot reboot` on this bootloader; power-cycle the phone or retry if
  it stays in fastboot. See `docs/FLASHING.md`.
- Repeated failed logins trip `pam_faillock` and temporarily lock `shipa` (even
  with the correct password). If login/sudo returns authentication failures,
  run `truncate -s 0 /run/faillock/shipa` as `shipa` (the file is user-owned),
  wait for the lock timeout or reboot; avoid retrying the password in a loop.
- Hardware-only steps need human confirmation (touch, display orientation,
  preview smoothness, camera angle). Ask the user or document the remaining
  manual check instead of guessing.

## When adding another phone

Use `docs/ADDING_DEVICES.md` as the checklist. Keep common SoC support shared,
put board wiring and firmware in device-specific packages, pin upstream commits
and checksums, and add a profile plus docs for each panel/hardware variant.
Never copy an unverified DTS or firmware blindly: verify pin/regulator/panel
values against vendor sources and hardware logs.

## Known pitfalls

- The image build's `*-boot.img` is a 500 MB ext2 boot partition containing
  `/aboot.img`; extract `aboot.img` with `debugfs` and flash that to `boot`
  (flashing the ext2 partition image fails with Volume Full).
- Missing `a512_zap.mbn` at the default firmware path breaks early GPU bring-up.
- Missing camera `vdd_sec-supply` causes dummy-regulator warnings; verify DTS
  supplies against the board schematic/vendor DTS.
- Sensor drivers expose multiple resolutions; libcamera's simple pipeline and
  Plasma Camera need an explicit lower-resolution preview request on software
  ISP devices. See `docs/CAMERA.md`.
- Some unrelated issues are still open (microSD device path, modem remoteproc
  firmware, Wi-Fi stability, sensor registry firmware). Check `PLAN.md` before
  assuming a subsystem is complete.
- `pkgbuilds/repos.yml` may contain a temporary mirror workaround in local
  builds; keep upstream defaults in committed project files unless a change is
  intentional and documented.

## AI-friendly change checklist

- [ ] Read the relevant docs and existing package files first.
- [ ] Make the smallest coherent change; prefer shared helpers.
- [ ] Validate with `scripts/validate.sh` and build affected packages.
- [ ] Test on hardware where possible and save command evidence.
- [ ] Update the general docs in `docs/` and status in `PLAN.md`.
- [ ] Add/update a per-fix page in `fixes/<fix-slug>/README.md` and the
      `fixes/README.md` table for any new fix or workaround.
- [ ] Check `git status` / `git diff` for generated files or accidental edits.
- [ ] Write a clear commit message describing verified behavior and remaining
      caveats.
