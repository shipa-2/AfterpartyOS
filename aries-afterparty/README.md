# AfterpartyOS / Kupfer port — Sony Xperia Z3 Compact (`aries`, MSM8974)

This directory is the workspace for an **ARMv7 / 32-bit** AfterpartyOS port to
the Sony Xperia Z3 Compact (`aries`, D5803 / D5833, Snapdragon 801 / MSM8974AC).

Status: **scaffold / hardware bring-up starting**. No hardware feature is
verified yet; all entries start `Unverified`.

## Target hardware

- Sony Xperia Z3 Compact `D5803` (single SIM) / `D5833` (dual SIM)
- Qualcomm MSM8974Pro (Snapdragon 801), 32-bit ARMv7-A
- Adreno 330 GPU, 2 GB RAM, 720p 4.6" panel, eMMC + microSD
- Upstream mainline DTS already exists as
  `arch/arm/boot/dts/qcom/qcom-msm8974pro-sony-xperia-shinano-aries.dts`
  (compatible `sony,xperia-aries`, `qcom,msm8974pro`, `qcom,msm8974`).
- Reference pmOS packages (to adapt, not blindly copy):
  `device-sony-leo`, `firmware-sony-leo-*`, `soc-qcom-msm8974`,
  `linux-postmarketos-qcom-msm8974` 6.16.12 (pinned in `reference/`).

## Feature table

| Feature | Status | Notes |
| --- | --- | --- |
| Boot to Linux / desktop | Unverified | ARMv7 target; no image built yet |
| Display / backlight | Unverified | 720p panel; mainline DTS exists |
| Touch | Unverified | Synaptics touchscreen |
| GPU acceleration | Unverified | Adreno 330 / freedreno |
| USB networking / SSH | Unverified | primary debug channel until UART is proven |
| UART console | Unverified | confirm test pads/access on the unit |
| Flashing | Unverified | verify bootloader unlock, slots/partitions, backups first |
| Wi-Fi / Bluetooth | Unverified | firmware from phone's own partitions |
| Modem / calls / SMS / data | Unverified | msm8974 uses a different modem path than lavender/markw |
| GPS | Unverified | test after boot |
| Audio | Unverified | test after boot |
| Cameras | Unverified | test after boot |
| Flashlight | Unverified | test after boot |
| Charging / battery | Unverified | discharge/charging safety check first |
| Suspend | Unverified | test after boot |

## Before the first flash

1. Confirm exact model (`D5803` vs `D5833`) and bootloader state
   (`fastboot getvar all`).
2. If still locked/stock, **back up the TA partition / DRM keys** and confirm
   whether unlocking has already wiped them; unlocking wipes userdata.
3. Keep the phone charged; old Z3 Compact batteries may be weak.
4. Back up any existing boot/recovery and record the partition table before
   writing anything.

## Build status

AfterpartyOS is currently built and CI-tested for **aarch64 only**. Adding
`aries` requires an **armv7h** toolchain/build profile and package arch support
in `afterparty/` in addition to the device packages here. No armv7 image has
been built yet.

## Layout

```text
aries-afterparty/
├── README.md
├── AGENTS.md
├── PLAN.md
├── docs/
│   ├── README.md
│   ├── HARDWARE.md
│   ├── FLASHING.md
│   ├── TESTING.md
│   └── ATTRIBUTION.md
├── fixes/
│   └── README.md
└── reference/
    └── README.md
```

## Related

- [`../afterparty/`](../afterparty/) — AfterpartyOS build stack
- [`../docs/DEVICE_FEATURES.md`](../docs/DEVICE_FEATURES.md) — all-device matrix
- [`../docs/SAFETY.md`](../docs/SAFETY.md) — shared flashing safety rules
