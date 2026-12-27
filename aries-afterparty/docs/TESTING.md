# Testing `aries` (ARMv7)

## Before first boot

- Confirm model/bootloader via `fastboot devices -l` and `fastboot getvar all`.
- Record USB IDs and establish a debug path (USB networking/SSH and/or UART).
- Back up TA/DRM keys if needed and verify backups off-device.

## Build/validation (once ported)

The AfterpartyOS tree in [`../../afterparty/`](../../afterparty/) currently
builds aarch64 targets only. ARMv7 support (toolchain, profile, package
`arch=armv7h`, CI artifacts) must be added and validated before image testing.

## First-boot checks

Capture dmesg/UART/USB logs and update `PLAN.md` and `docs/HARDWARE.md` for:
display/backlight, touch, GPU, USB networking/SSH, Wi-Fi/BT, audio, modem, GPS,
cameras, flashlight, charging/battery, suspend.
