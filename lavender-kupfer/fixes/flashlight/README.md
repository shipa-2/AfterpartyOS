# Flashlight / rear LED torch

## Problem

No flashlight LED appeared under `/sys/class/leds` and the Plasma Quick
Settings flashlight toggle had no hardware to control.

## Hardware

The Redmi Note 7 (`lavender`) uses the PM660L flash LED controller (SPMI USID
3, register base `0xd300`). Vendor DT uses one physical rear white LED driven
by channels 0 and 1 (mainline LED sources 1 and 2) as a ganged pair; channel 2
and the second flash group are unused on this device.

## Fix

- `pkgbuilds/linux/sdm660/0006-arm64-dts-qcom-sdm660-xiaomi-lavender-enable-flash-led.patch`
  enables `&pm660l_flash` with one `led-0` child:
  - `function = LED_FUNCTION_FLASH`, `color = <LED_COLOR_ID_WHITE>`
  - `led-sources = <1>, <2>` (ganged channels)
  - `led-max-microamp = <500000>` (torch)
  - `flash-max-microamp = <1500000>`, `flash-max-timeout-us = <1280000>`
  Values follow the vendor DT defaults (1500 mA / 1280 ms flash, 500 mA torch).
- `pkgbuilds/device/device-sdm660-common/sdm660-common.conf` adds
  `leds_qcom_flash` to the initramfs modules so the LED appears early; the
  kernel already has `CONFIG_LEDS_QCOM_FLASH=m`.
- Plasma Mobile's existing `99-flashlight.rules` (from
  `plasma-mobile-settings`) makes `*:flash`/`*:torch` brightness world-writable;
  the expected LED name is `white:flash`.

## Verification

Rebuilt `linux-sdm660 7.2.15-4` + `device-sdm660-common 0.1-5`, rebuilt the
image, extracted `aboot.img` and flashed the new boot image on 2026-12-26.

Verified on hardware via SSH/sysfs:

- `/sys/class/leds/white:flash` exists and is backed by
  `.../pmic@3:led-controller@d300/leds/white:flash`.
- `max_brightness` is `255`; the udev rule makes `brightness` `0666`
  (`-rw-rw-rw-`).
- Writing `255` returns success and `brightness` reads `255`; writing `0`
  returns success and `brightness` reads `0`.

```sh
ls -l /sys/class/leds/
cat /sys/class/leds/white:flash/max_brightness
echo 255 > /sys/class/leds/white:flash/brightness   # torch on
echo 0   > /sys/class/leds/white:flash/brightness   # torch off
```

Physical illumination and the Plasma Quick Settings flashlight tile should be
visually confirmed by the user (sysfs driver control is verified).

## Caveats

- If the LED name differs (for example `white:flash_0`), check the derived
  `function`/`color` properties and update the documentation/udev expectations.
- Photo flash (strobe/V4L2) is not wired into the camera pipeline yet; this fix
  targets continuous torch/flashlight control first.
