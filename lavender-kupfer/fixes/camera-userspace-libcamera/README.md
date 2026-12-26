# Camera userspace (libcamera + tuning YAMLs)

## Problem

The kernel could probe the sensors, but userspace needed libcamera, plugins,
tuning profiles and camera tools for the software ISP path.

## Fix

Added to `device-sdm660-common` dependencies/image:

- `libcamera` 0.7.2, `libcamera-ipa`, `libcamera-tools`
- `gst-plugin-libcamera`, `pipewire-libcamera`
- `plasma-camera` (via flavour/local patched package)

Added camera tuning YAMLs in `device-sdm660-xiaomi-lavender`:

- `s5kgm1.yaml`, `ov13855.yaml` installed under
  `/usr/share/libcamera/ipa/simple/` and `/usr/share/libcamera/ipa/softisp/`.

## Verification

Verified on the phone over UART:

- `cam -l` finds front OV13855 (`.../i2c-bus@1/camera@36`) and rear S5KGM1
  (`.../i2c-bus@1/camera@10`).
- Tuning YAMLs load from `/usr/share/libcamera/ipa/simple/`.
- `cam --capture` writes real PPM frames (front 4216×3136, rear 3992×3000 in
  the tested full-resolution mode). Rear frame was dark while the phone lay on
  its back; front frame contained scene content.

## Caveats

- libcamera warns about missing static sensor properties and sensor helpers for
  `s5kgm1`/`ov13855`. Capture works with defaults, but exposure/AGC control
  could benefit from adding helper/static property entries in a future
  libcamera patch.
- DMA-buf allocation is handled separately in `../camera-dma-heap/README.md`.
