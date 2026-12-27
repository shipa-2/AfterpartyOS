# AfterpartyOS

**AfterpartyOS is a mobile Linux distribution forked from Kupfer**, with an
AI-friendly patch hub for phones. AI-assisted patches, ports, fixes and test
reports are welcome.

AfterpartyOS uses Kupfer's build stack and packaging base, adds its own distro
identity and shared device targets, and keeps per-device patch/plans beside the
distro tree. Hardware status is tracked per device from our own on-device
evidence, independent of any other distribution or port.

## Repository layout

```text
.
├── README.md                  this overview + device feature matrix
├── AGENTS.md                  rules for AI agents and human contributors
├── docs/                      shared hub docs
│   ├── README.md              index
│   ├── DEVICE_FEATURES.md     per-device feature table with evidence notes
│   ├── PROJECT_FORMAT.md      required layout for ports and distro tree
│   ├── ADDING_A_PROJECT.md    checklist for another phone
│   └── SAFETY.md              hardware/flashing and evidence rules
├── afterparty/                AfterpartyOS distro tree (Kupfer fork, CI stack)
├── lavender-kupfer/           Xiaomi Redmi Note 7 (SDM660) port workspace
├── markw-kupfer/              Xiaomi Redmi 4 Prime (MSM8953) port workspace
└── .github/workflows/         self-hosted image build + release workflow
```

## Projects

| Directory | Device | SoC | Status / docs |
| --- | --- | --- | --- |
| [`afterparty/`](afterparty/) | AfterpartyOS distro (Kupfer fork) | targets `lavender`, `markw` | [README](afterparty/README.md), [AGENTS](afterparty/AGENTS.md), [PLAN](afterparty/PLAN.md) |
| [`lavender-kupfer/`](lavender-kupfer/) | Xiaomi Redmi Note 7 (`lavender`) | SDM660 | [README](lavender-kupfer/README.md), [PLAN](lavender-kupfer/PLAN.md), [HARDWARE](lavender-kupfer/docs/HARDWARE.md) |
| [`markw-kupfer/`](markw-kupfer/) | Xiaomi Redmi 4 Prime (`markw`) | MSM8953 | [README](markw-kupfer/README.md), [PLAN](markw-kupfer/PLAN.md), [HARDWARE](markw-kupfer/docs/HARDWARE.md) |
| [`aries-afterparty/`](aries-afterparty/) | Sony Xperia Z3 Compact (`aries`) | MSM8974 (ARMv7) | [README](aries-afterparty/README.md), [PLAN](aries-afterparty/PLAN.md), [HARDWARE](aries-afterparty/docs/HARDWARE.md) — scaffold, hardware bring-up starting |

## Device feature matrix

Statuses below are **AfterpartyOS-only**: `Verified` means tested on that exact
device/panel under AfterpartyOS/Kupfer; `Partial` means verified with a named
limitation or pending confirmation; `Built` means code cross-built but not
tested on hardware; `Open` means investigated with a known blocker; `Unverified`
means no on-device test yet. Detailed evidence and next steps are in
[`docs/DEVICE_FEATURES.md`](docs/DEVICE_FEATURES.md).

| Feature | `lavender` — Shenchao | `lavender` — BOE/Tianma | `markw` |
| --- | --- | --- | --- |
| Boot to Plasma Mobile | **Verified** | Unverified (alternate DTBs built) | **Verified** (Plasma Mobile lockscreen) |
| Display | **Verified** | Unverified | **Verified** (`mdss,r63350`, 1080x1920) |
| Touch | **Verified** | Unverified | **Partial** (EDT FT5336 driver binds, `event1`; gesture check pending) |
| GPU acceleration | **Verified** (needs `a512_zap.mbn`) | Unverified | **Verified** (stock `a506_zap.*` from `cust` partition) |
| USB networking / SSH | **Verified** (`usb0`, `172.16.42.1`) | Unverified | **Verified** (`usb0`, `172.16.42.1`) |
| UART console | **Verified** (`/dev/ttyUSB0`) | Unverified | Unavailable on test unit |
| Flashing + sparse userdata | **Verified** (RAW-only sparse) | Unverified | **Verified** (plain boot image + RAW-only sparse) |
| Wi-Fi | **Verified** | Unverified | Unverified |
| Bluetooth | **Verified** | Unverified | Unverified |
| Modem / calls / SMS / data | **Open** (modem+SIM seen; stays offline, `DeviceNotReady`) | Unverified | Unverified |
| GPS | **Broken** | Unverified | Unverified |
| Audio | **Verified** | Unverified | Unverified |
| Cameras | **Verified** (rear S5KGM1 + front OV13855, preview/stills) | Unverified | Unverified |
| Flashlight | **Verified** (`white:flash`) | Unverified | **Partial** (PMI8950 sysfs on/off works; label patch/visual confirmation pending) |
| Charging / battery | **Verified** | Unverified | Unverified |
| Suspend | **Verified** | Unverified | Unverified |

## Build and CI

```sh
# Build one AfterpartyOS profile (no sudo; needs docker or rootless podman)
./afterparty/scripts/ci-build.sh lavender
./afterparty/scripts/ci-build.sh markw

# Offline validation for distro packages
./afterparty/scripts/validate.sh
```

Artifacts are written to `dist/<profile>/` (`aboot.img`,
`boot-partition.img`, `root.img.zst`, RAW-only sparse
`userdata.rawsparse.img.zst` maybe split in `.part-*`, `build-info.txt`,
`SHA256SUMS`). The self-hosted GitHub Actions workflow
`.github/workflows/afterparty-build.yml` builds the matrix and publishes tag
releases. Runner setup and troubleshooting: [`afterparty/docs/CI.md`](afterparty/docs/CI.md).

## AI-assisted contributions

AI-assisted patches are welcome here. Keep contributions checkable:

- preserve upstream headers, SPDX tags and licenses; credit sources in
  [`docs/ATTRIBUTION.md`](lavender-kupfer/docs/ATTRIBUTION.md) or the port's
  docs / package metadata;
- keep hardware claims evidence-backed; leave untested items marked unverified;
- do not commit caches, build outputs, downloaded tarballs or vendor firmware;
- document copy-pasteable build, flash and test commands in the port's docs;
- follow [`AGENTS.md`](AGENTS.md) and [`docs/SAFETY.md`](docs/SAFETY.md).

## Safety

Flashing phones can erase data or brick devices. Read
[`docs/SAFETY.md`](docs/SAFETY.md) and the port's `docs/FLASHING.md` first, verify
image checksums and never flash an unverified image or partition.

## Attribution

AfterpartyOS is built on Kupfer and uses upstream kernel, userland and firmware
references credited in package metadata and port docs. See
[`docs/DEVICE_FEATURES.md`](docs/DEVICE_FEATURES.md),
[`afterparty/README.md`](afterparty/README.md) and
[`lavender-kupfer/docs/ATTRIBUTION.md`](lavender-kupfer/docs/ATTRIBUTION.md).
