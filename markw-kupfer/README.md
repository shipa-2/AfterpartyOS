# AfterpartyOS / Kupfer port — Xiaomi Redmi 4 Prime (`markw`, MSM8953)

This directory documents the **AfterpartyOS** (Kupfer-forked) port to the
Xiaomi Redmi 4 Prime (`markw`, Snapdragon 625 / MSM8953). The buildable port
lives in [`../afterparty/`](../afterparty/) under the `markw` profile.

> **Hardware constraint:** the test unit has **no UART RX/TX wired**, so
> bring-up uses fastboot, USB networking/SSH or on-device logs only.

## Feature table

Statuses are standalone AfterpartyOS evidence: `Built` = cross-compiled but not
tested on hardware, `Unverified` = no on-device test yet. Full cross-device
matrix: [`../docs/DEVICE_FEATURES.md`](../docs/DEVICE_FEATURES.md).

| Feature | Status | Notes |
| --- | --- | --- |
| Boot to Plasma Mobile | Built, Unverified | `linux-msm8953 7.1.3-1` + `msm8953-xiaomi-markw.dtb` cross-built; local full image + lk2nd `aboot.bin` built; hardware test pending |
| Display | Unverified | markw DTB built; check panel/simpledrm logs on device |
| Touch | Unverified | touch nodes need on-device validation |
| GPU acceleration | Unverified | vendor `a506_zap.mdt` / `a506_zap.b02` not redistributed in placeholder firmware package |
| USB networking / SSH | Unverified | no UART; USB is the planned debug path |
| UART console | Unavailable | no RX/TX wired on this unit |
| Flashing | Unverified | validate image and checksums before fastboot |
| Wi-Fi / Bluetooth | Unverified | kernel config includes combo drivers; test pending |
| Modem / calls / SMS / data | Unverified | test after boot |
| GPS | Unverified | test after boot |
| Audio | Unverified | AW8738/WCD codec drivers in config; UCM/userspace not ported yet |
| Cameras | Unverified | S5K3L8 rear / OV5670 front drivers enabled in config; userspace test pending |
| Flashlight | Built, Unverified | PMI8950 dual-channel torch driver + `white:flash` DTB node cross-built; hardware test pending |
| Charging / battery | Unverified | PMI8950 SMBCHG/fuel gauge drivers in config |
| Suspend | Unverified | test after boot |

## What is in the port

- Kernel source: `msm8953-mainline/linux` tag `v7.1.3-r0` in
  `afterparty/pkgbuilds/linux/msm8953/`.
- Kernel config: `afterparty/pkgbuilds/linux/msm8953/config-msm8953.aarch64`.
- PMI8950 torch driver + DTS patches:
  - `0001-leds-qcom-pmi8950-torch-and-dts.patch` (Kostiantyn Andriiuk /
    xiaomi-vince work, GPL/SPDX preserved)
  - `0002-arm64-dts-msm8953-xiaomi-markw-enable-pmi8950-flash-led.patch`
  - `CONFIG_LEDS_QCOM_PMI8950_TORCH=m` in `extra_config`
- Device package: `device-msm8953-xiaomi-markw` (deviceinfo + machine-info).
- Firmware package: `firmware-msm8953-xiaomi-markw` placeholder; vendor GPU
  zap firmware is intentionally not committed.

## Layout

```text
markw-kupfer/
├── README.md                         this file
├── AGENTS.md                         AI/contributor rules for this port
├── PLAN.md                           checkpoints and open hardware tests
├── docs/
│   ├── HARDWARE.md                   device feature table with evidence notes
│   └── TESTING.md                    build + no-UART test workflow
└── fixes/
    └── flashlight-pmi8950/README.md  PMI8950 torch fix details
```

## Build

```sh
# From hub root; no sudo needed if docker/podman is accessible
./afterparty/scripts/ci-build.sh markw

# Outputs: dist/markw/ (aboot.bin for lk2nd, aboot.img, boot-partition.img,
#          root.img.zst, userdata.rawsparse.img.zst[.part-*], build-info.txt, SHA256SUMS)
```

## Related

- [`../afterparty/`](../afterparty/) — AfterpartyOS distro build stack
- [`../docs/DEVICE_FEATURES.md`](../docs/DEVICE_FEATURES.md) — all-device feature matrix
- [`../lavender-kupfer/`](../lavender-kupfer/) — sibling SDM660/Kupfer port
