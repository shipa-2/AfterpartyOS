# Camera kernel bring-up (CAMSS + S5KGM1/OV13855)

## Problem

The mainline SDM660 kernel/lavender DTS did not have working camera support:
CAMSS clock/mux/power fixes and sensor drivers/wiring were missing.

## Fix

Kernel patches in `pkgbuilds/linux/sdm660/`:

- `0001-camss-sdm660-ispif-mux-and-csiphy-clock.patch`
- `0002-camss-vfe-refcount-power-domain-link.patch`
- `0003-dts-sdm630-camss-top-power-domain.patch`
- `0004-media-i2c-s5kgm1-ov13855-s5k5e8.patch` — S5KGM1, OV13855, S5K5E8
  drivers and DW9800 focus support
- `0005-dts-lavender-cameras.patch` — lavender regulators, CCI/CSIPHY wiring,
  sensor nodes, rotation, L11A always-on, CAMSS `vdda`/`vdd_sec` supplies
- `camera.config` — kernel options enabled

Initramfs loads camera modules via
`pkgbuilds/device/device-sdm660-common/sdm660-common.conf`:
`i2c-qcom-cci qcom-camss s5kgm1 ov13855 s5k5e8 dw9719`.

Wiring summary:

- Rear S5KGM1: CCI1 `0x10`, CSIPHY1, MCLK3/gpio35, reset gpio52, DW9800 VCM at
  CCI1 `0x0c`.
- Front OV13855: CCI1 `0x36`, CSIPHY2, MCLK1/gpio33, reset gpio47, pwdn gpio45.
- Depth S5K5E8: CCI0 `0x18`, CSIPHY0, MCLK0/gpio32, reset gpio48 (driver built,
  not wired in DTS yet).

## Verification

Hardware probe over UART:

```text
s5kgm1 2-0010: chip id 0x8d1
ov13855 2-0036: chip id 0xd855
```

Verified nodes: `/dev/media0`, `/dev/video0`–`5` (CAMSS), `/dev/video6`/`7`
(Venus). `cam -l` lists both cameras. Capture works via libcamera SoftISP (see
`../camera-userspace-libcamera/README.md` and `../camera-dma-heap/README.md`).

## Caveats

- Depth S5K5E8 DTS node/port is optional follow-up work.
- `vdd_sec-supply` was missing initially (dummy regulator warning); the current
  patch adds `vdd_sec-supply = <&vreg_l1b_0p925>` for `&camss`.
- Sensor mounting rotation is documented separately in
  `../camera-rotation/README.md`.
