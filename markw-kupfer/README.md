# AfterpartyOS / Kupfer port — Xiaomi Redmi 4 Prime (`markw`, MSM8953)

This directory documents the **AfterpartyOS** (Kupfer-forked) port to the
Xiaomi Redmi 4 Prime (`markw`, Snapdragon 625 / MSM8953). The buildable port
lives in [`../afterparty/`](../afterparty/) under the `markw` profile.

> **Hardware constraint:** the test unit has **no UART RX/TX wired**, so
> bring-up uses fastboot, USB networking/SSH or on-device logs only.

> **Boot mode:** `markw` boots a plain Android boot image (`aboot.img`)
> directly from the stock bootloader. `lk2nd`/`qhypstub` are **not** required
> (and the combined `lk2nd+qhypstub+aboot.bin` layout did not boot on this
> unit). `deviceinfo_lk2nd` is therefore unset.

## Feature table

Statuses are standalone AfterpartyOS evidence: `Verified` = tested on
hardware, `Partial` = works with a named limitation/pending check, `Built` =
cross-compiled but not tested, `Unverified` = no on-device test yet. Full
cross-device matrix: [`../docs/DEVICE_FEATURES.md`](../docs/DEVICE_FEATURES.md).

| Feature | Status | Notes |
| --- | --- | --- |
| Boot to Plasma Mobile | **Verified** | Stock bootloader loads plain `aboot.img`; Plasma Mobile lockscreen reached (2026-12-26) |
| Display | **Verified** | `mdss,r63350` → `panel-mdss-r63350` (`panel-r63350`); `card0-DSI-1` connected/enabled 1080x1920, backlight on |
| Touch | **Partial** | EDT FT5336/FT5306 at i2c-2 `0x38` binds `edt-ft5x06`; input `generic ft5x06 (51)` on `event1`; physical gesture check pending |
| GPU acceleration | **Verified** | Adreno 506 initializes with phone's own `a506_zap.{mdt,b00,b01,b02}` copied from stock `cust`/vendor partition to `/lib/firmware/qcom/msm8953/xiaomi/markw/`; no zap-shader error, KWin selects DRM backend |
| USB networking / SSH | **Verified** | RNDIS gadget `1d6b:0104`, `usb0` = `172.16.42.1`, SSH used for bring-up |
| UART console | Unavailable | no RX/TX wired on this unit |
| Flashing | **Verified** | plain boot image to `boot` + RAW-only sparse `userdata`; device boots |
| Wi-Fi / Bluetooth | Unverified | kernel drivers built; test pending |
| Modem / calls / SMS / data | Unverified | test pending |
| GPS | Unverified | test pending |
| Audio | Unverified | AW8738/WCD codec drivers built; UCM/userspace test pending |
| Cameras | Unverified | S5K3L8 rear / OV5670 front drivers built; userspace test pending |
| Flashlight | **Partial** | `white:torch` LED present; driver loaded; brightness toggles 4→0. Patch `0005` makes the driver honor DT label `white:flash`; visual/Plasma tile check pending |
| Charging / battery | Unverified | power supply reports battery/charging; endurance test pending |
| Suspend | Unverified | test pending |

## What is in the port

- Kernel source: `msm8953-mainline/linux` tag `v7.1.3-r0` in
  `afterparty/pkgbuilds/linux/msm8953/`.
- Kernel config: `afterparty/pkgbuilds/linux/msm8953/config-msm8953.aarch64`
  plus `extra_config` (`CONFIG_LEDS_QCOM_PMI8950_TORCH=m`).
- Kernel patches:
  - `0001-leds-qcom-pmi8950-torch-and-dts.patch` — PMI8950 dual-channel torch
    driver (based on Kostiantyn Andriiuk's xiaomi-vince work; GPL/SPDX
    headers preserved)
  - `0002-arm64-dts-msm8953-xiaomi-markw-enable-pmi8950-flash-led.patch` —
    enables the PMI8950 flash/torch node with label `white:flash`
  - `0003-arm64-dts-msm8953-xiaomi-markw-use-mdss-r63350-panel.patch` —
    selects `mdss,r63350` panel driver instead of unmatched
    `xiaomi,markw-panel`
  - `0004-arm64-dts-msm8953-xiaomi-markw-enable-ft5336-touchscreen.patch` —
    enables the EDT FT5336/FT5306 touchscreen node
  - `0005-leds-qcom-pmi8950-torch-honor-devicetree-label.patch` — uses the DT
    `label` property so the LED appears as `white:flash`
- Device package: `device-msm8953-xiaomi-markw` (deviceinfo + machine-info);
  `deviceinfo_modules_initfs` includes `panel_mdss_r63350` and `edt_ft5x06`.
- Firmware package: `firmware-msm8953-xiaomi-markw` placeholder; vendor GPU
  zap firmware is intentionally not committed in git. Copy the phone's own
  `a506_zap.{mdt,b00,b01,b02}` from the stock `cust` partition (see
  [`docs/TESTING.md`](docs/TESTING.md) and
  [`fixes/display-touch-gpu/README.md`](fixes/display-touch-gpu/README.md)).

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
    ├── display-touch-gpu/README.md   panel/touch/GPU bring-up fixes
    └── flashlight-pmi8950/README.md  PMI8950 torch fix details
```

## Build

```sh
# From hub root; no sudo needed if docker/podman is accessible
./afterparty/scripts/ci-build.sh markw

# Outputs: dist/markw/ (aboot.img, boot-partition.img, root.img.zst,
#          userdata.rawsparse.img.zst[.part-*], build-info.txt, SHA256SUMS)
```

## Related

- [`../afterparty/`](../afterparty/) — AfterpartyOS distro build stack
- [`../docs/DEVICE_FEATURES.md`](../docs/DEVICE_FEATURES.md) — all-device feature matrix
- [`../lavender-kupfer/`](../lavender-kupfer/) — sibling SDM660/Kupfer port
