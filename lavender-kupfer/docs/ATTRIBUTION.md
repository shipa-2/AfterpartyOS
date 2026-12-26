# Attribution and upstream sources

This repository collects porting work and local packaging changes. Each
package keeps its upstream license and metadata; do not strip license headers,
SPDX tags or attribution comments.

## Main projects

- **Kupfer packages** — `https://gitlab.com/kupfer/packages/pkgbuilds`
  (snapshot base commit `23dc12651400e95168802b6a6ae0d12a768781c0`,
  branch `lavender-sdm660`).
- **Kupfer bootstrap** — `https://gitlab.com/kupfer/kupferbootstrap`
  (tested with `dev` commit `6179395f88ad3d9a322bebe1c194db629f60caba`; not
  vendored in this repository).
- **postmarketOS / pmaports** — `https://gitlab.postmarketos.org/postMarketOS/pmaports`
  pinned at `011f6d547a463880d6c138a997e7f212350485fa`. Reference device,
  kernel config, firmware and UCM files are under `reference/pmaports/` and
  are used as inputs by the local packages.
- **sdm660-mainline kernel / UCM** — `https://github.com/sdm660-mainline/linux`
  (kernel tag `v7.2.15-sdm660`) and
  `https://github.com/sdm660-mainline/alsa-ucm-conf`
  (`99f1f6af11642c3305a4c2de7a21d9d0ae7b9197`).
- **lavender camera bring-up** — CAMSS and S5KGM1/OV13855/S5K5E8 patches and
  tuning YAMLs are adapted from the `cheip-os` lavender camera work, with
  subsequent local fixes (rotation, regulators, preview/full-resolution
  handling, DMA-heap access). Patch headers preserve the original context.

## Userspace and firmware

- **KDE Plasma Mobile / Plasma Camera** — `plasma-camera` source from
  `https://invent.kde.org/plasma-mobile/plasma-camera` pinned at
  `ae9690c5170c6118208dba5636b831755f49f0b2`; the local patch adds binned
  preview and full-resolution still capture.
- **libcamera** — 0.7.2 packages from the Kupfer/Arch repository; SoftISP
  tuning YAMLs are installed under `/usr/share/libcamera/ipa/{simple,softisp}/`.
- **Xiaomi lavender firmware** — proprietary vendor files referenced by
  `firmware-sdm660-xiaomi-lavender` from pinned vendor/Muppets repositories;
  redistributing firmware may be subject to vendor terms. The guest WLAN
  firmware is generated/taken from the pinned upstream sources and checksums
  listed in the package `PKGBUILD`.
- **Arch Linux ARM / Arch packages** — base package metadata and source
  recipes follow the upstream Arch/Linux ARM packaging conventions.

## Local project files

`README.md`, `AGENTS.md`, `PLAN.md`, `docs/`, `scripts/`, `kupferbootstrap.toml`
and the local package directories under `pkgbuilds/` are part of this porting
project. Reuse and adaptation are encouraged with attribution to the upstream
projects above and their respective licenses.
