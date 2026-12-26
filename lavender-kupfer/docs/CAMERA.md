# Camera bring-up (lavender / SDM660)

> Per-fix details live in `../fixes/`: [`camera-kernel-bringup`](../fixes/camera-kernel-bringup/README.md),
> [`camera-rotation`](../fixes/camera-rotation/README.md),
> [`camera-userspace-libcamera`](../fixes/camera-userspace-libcamera/README.md),
> [`camera-dma-heap`](../fixes/camera-dma-heap/README.md) and
> [`camera-preview-binned`](../fixes/camera-preview-binned/README.md).
> This page is the general camera overview.

Both main and front cameras are verified on hardware at the probe and capture
level through libcamera's simple pipeline and software ISP. The depth sensor
(S5K5E8) driver is included but its DTS node/port is not enabled yet.

## Hardware wiring

| Camera | Sensor | CCI/I2C | CSIPHY | MCLK | Control GPIOs | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| Rear main | Samsung S5KGM1 | CCI1 `0x10` | CSIPHY1 | MCLK3 (gpio35) | reset gpio52 | DW9800K VCM actuator at CCI1 `0x0c` |
| Front | OmniVision OV13855 | CCI1 `0x36` | CSIPHY2 | MCLK1 (gpio33) | reset gpio47, powerdown gpio45 | |
| Depth (optional) | Samsung S5K5E8 | CCI0 `0x18` | CSIPHY0 | MCLK0 (gpio32) | reset gpio48 | Driver built; not wired in DTS yet |

Regulators (fixed GPIO regulators in the lavender DTS):

- Main AVDD 2.8 V: tlmm gpio62; aux AVDD 2.8 V: tlmm gpio46
- Main DVDD 1.2 V: pm660l gpio4; aux DVDD 1.2 V: pm660l gpio3
- VAF 2.8 V: tlmm gpio50
- L11A 1.8 V is kept `regulator-always-on` because it also supplies CCI
  pull-ups; without it the focus actuator times out when all sensors are off.
- CAMSS supplies: `vdda-supply = <&vreg_l1a_1p225>` and
  `vdd_sec-supply = <&vreg_l1b_0p925>` (the latter fixes the dummy-regulator
  warning).

Sensor mounting rotation in the DTS is `rotation = <270>` for the main camera
and `rotation = <90>` for the front camera. Plasma Camera converts libcamera's
`Rotation` property to its software rotation; using the opposite values showed
the preview 180° rotated on hardware.

## Kernel patches

All patches live in `pkgbuilds/linux/sdm660/` and are applied in order by its
`PKGBUILD`:

1. `0001-camss-sdm660-ispif-mux-and-csiphy-clock.patch` — SDM660 CAMSS ISPIF mux
   and CSIPHY clock fixes
2. `0002-camss-vfe-refcount-power-domain-link.patch` — VFE refcount/power-domain
   link fix
3. `0003-dts-sdm630-camss-top-power-domain.patch` — CAMSS top power domain DTS
4. `0004-media-i2c-s5kgm1-ov13855-s5k5e8.patch` — S5KGM1, OV13855 and S5K5E8
   sensor drivers (plus DW9800 focus support)
5. `0005-dts-lavender-cameras.patch` — lavender regulators, CCI/CSIPHY wiring,
   sensor nodes and rotation

`camera.config` enables the required kernel options. Camera modules are loaded
in the initramfs via `device-sdm660-common/sdm660-common.conf`
(`i2c-qcom-cci`, `qcom-camss`, `s5kgm1`, `ov13855`, `s5k5e8`, `dw9719`).

Hardware probe evidence over UART:

```text
s5kgm1 2-0010: chip id 0x8d1
ov13855 2-0036: chip id 0xd855
```

## Userspace stack

Packages installed by `device-sdm660-common`/image:

- `libcamera` 0.7.2, `libcamera-ipa`, `libcamera-tools`
- `gst-plugin-libcamera`, `pipewire-libcamera`
- `plasma-camera` (local patched package)
- Tuning YAMLs: `s5kgm1.yaml`, `ov13855.yaml` installed under
  `/usr/share/libcamera/ipa/{simple,softisp}/`
- `70-dma-heap.rules`: `/dev/dma_heap/system` is `root:video 0660`, while the
  CMA heaps stay root-only. On lavenders's fragmented CMA the reserved heap
  fails at capture start; the system heap works. Do not expose the CMA heaps to
  the `video` group as a workaround.

Verification commands on the phone:

```sh
cam -l
# expect front camera at .../i2c-bus@1/camera@36 and rear at .../camera@10

timeout 15 cam -c 1 --capture=1 --file=/tmp/front#.ppm
timeout 15 cam -c 2 --capture=1 --file=/tmp/back#.ppm

ls -l /dev/media0 /dev/video0 /dev/video1 /dev/video2 /dev/video3 \
      /dev/video4 /dev/video5 /dev/video6 /dev/video7
ls -l /dev/dma_heap/
```

`cam -l` (and capture startup) still warns that libcamera lacks static
properties and camera sensor helpers for `ov13855` and `s5kgm1`. Capture works
with the defaults, but exposure/AGC behavior may need sensor helper entries in
a future libcamera patch.

## Preview performance and still capture patch

Plasma Camera 26.12.0 and current upstream call
`generateConfiguration({StreamRole::Viewfinder})` and use the largest sensor
mode (rear 4000×3000, front 4224×3136). The libcamera software ISP must debayer
those 12–13 MP frames on the GPU, giving roughly 8 fps in testing.

The local `pkgbuilds/plasma_mobile/plasma-camera` package pins upstream commit
`ae9690c5170c6118208dba5636b831755f49f0b2` and applies
`0001-plasmacamera-use-binned-preview-and-full-res-stills.patch`:

- preview requests half of the default size when the default is larger than
  1080p, so libcamera selects the sensor's 2×2 binned mode (rear 2000×1500,
  front 2112×1568, about 3 MP) for much smoother preview;
- taking a photo temporarily reconfigures the camera to full resolution,
  captures the still image, and returns to the binned preview;
- stale queued frame callbacks from the previous configuration are ignored via
  `processRequestData()` returning whether a frame was actually processed.

This is a reusable approach for other software-ISP devices, not a lavender-only
sensor quirk.

## Remaining camera work

- [ ] Confirm final preview smoothness and upright orientation in Plasma Camera
      on the phone after flashing the latest image.
- [ ] Add libcamera static sensor properties/helpers for S5KGM1 and OV13855.
- [ ] Verify focus behavior with the DW9800 actuator (subject to hardware UI
      confirmation).
- [ ] Optionally wire the depth S5K5E8 node (`CCI0 0x18` / CSIPHY0) and test it.
- [ ] Improve tuning if colors/exposure need further calibration.
