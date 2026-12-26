# Hardware status

Target: Xiaomi Redmi Note 7 (`lavender`, SDM660). This page distinguishes
evidence-backed functionality from open issues. Update it whenever hardware
behavior is verified on the phone.

## Verified

| Subsystem | Status / evidence |
| --- | --- |
| Boot | Kupfer boots into Plasma Mobile on the Shenchao panel through the Android v0 boot image + appended DTB. |
| Display (Shenchao) | Panel initializes and Plasma Mobile renders; default profile targets Shenchao. BOE/Tianma have DTB/initramfs variants but were not the tested panel on this unit. |
| Touch | Works in Plasma Mobile on the tested Shenchao unit. |
| GPU | Adreno acceleration works after `a512_zap.mbn` is present at `/lib/firmware/a512_zap.mbn` (early probe path) and included in initramfs. Without it, the system falls back to slow software rendering. |
| Flashing | `boot` + `vbmeta` + RAW-only sparse `userdata` works without ext4 corruption. The bootloader mishandles sparse `FILL`/`DONT_CARE` chunks; see `docs/FLASHING.md`. |
| UART debug | `/dev/ttyUSB0` at 115200 8N1, login `shipa` (default password in `kupferbootstrap.toml`). Used for all hardware probe/capture logs. |
| Camera probe | CAMSS registers `/dev/media0` and `/dev/video0`–`/dev/video5`; Venus exposes `/dev/video6`–`/dev/video7`. S5KGM1 (`0x8d1`) and OV13855 (`0xd855`) probe over I2C/CCI. |
| Camera capture | `cam -l` lists front OV13855 and back S5KGM1; `cam --capture` writes PPM frames via libcamera SoftISP with `/dev/dma_heap/system`. |
| Camera userspace | `libcamera` 0.7.2 + IPA/tools + GStreamer/PipeWire libcamera plugins installed; tuning YAMLs load; DMA-heap udev rule applied. Latest image has patched `plasma-camera 27.03.70-1` and `linux-sdm660 7.2.15-3`. |
| Camera rotation DTB | Flashed image reports main 270 / front 90; visual upright check in Plasma Camera pending user confirmation. |
| Camera preview patch | Binned preview + full-res still capture patch built/installed; UI framerate check pending user confirmation. |
| Wi-Fi | **Verified** — user-confirmed working. |
| Bluetooth | **Verified** — user-confirmed working. |
| Audio | **Verified** — user-confirmed working end-to-end. |
| Charging / battery | **Verified** — user-confirmed working. |
| Suspend | **Verified** — user-confirmed working. |
| GPS | **Broken** — user-reported broken; not working yet. |

## Local fixes that must stay in the packages

- `a512_zap.mbn` must be installed at `/lib/firmware/a512_zap.mbn` (not only
  under `/lib/firmware/kupfer/`) for the early GPU probe before the firmware
  search hook runs. `a530_pfp.fw`/`a530_pm4.fw` are in initramfs.
- Kernel cmdline includes `console=tty0 console=ttyMSM0,115200n8
  msm.prefer_mdp5=false`.
- Camera DTS keeps L11A always on and adds `vdd_sec-supply` to `&camss`.
- Camera rotation is 270° (main) / 90° (front) in DTS for Plasma Camera.
- `plasma-camera` uses binned preview resolution and switches to full resolution
  for stills (patched package `27.03.70-1`).
- `70-dma-heap.rules` exposes only `/dev/dma_heap/system` to the `video` group.

## Known open issues / needs follow-up

- **microSD device path:** `deviceinfo_partitions_microsd` currently points at
  `/dev/mmcblk1` in the device package, but on this platform the internal eMMC
  is `mmcblk1` and the microSD is `mmcblk0`. This can make initramfs
  rootfsdetect scan the whole eMMC as a loop device. Fix to `/dev/mmcblk0` and
  update `scripts/validate.sh` accordingly, then rebuild the device package and
  image.
- **libcamera sensor metadata:** warnings about missing static properties and
  camera sensor helpers for `s5kgm1`/`ov13855`. Capture works with defaults;
  add helpers/static properties for better exposure/AGC control.
- **Depth camera:** S5K5E8 driver exists but is not wired in the lavender DTS
  (CCI0 `0x18`, CSIPHY0, MCLK0/gpio32, reset gpio48). Optional.
- **Modem:** remoteproc probe reported missing `mba.mbn` / `dog_hb` task
  starvation. Cellular voice/data has not been verified.
- **Sensor registry:** `qcom_sns_reg` reports missing
  `qcom/sensors/sns.reg` firmware; sensors (accelerometer/orientation) may not
  work yet.
- **USB networking / host enumeration:** no host-side USB enumeration was
  verified in Linux mode; UART is the reliable debug channel. USB gadget/ADB
  behavior should be checked separately.
- **Telephony:** modem/calls/SMS/data still blocked by modem staying offline;
  audio/charging/Wi-Fi/Bluetooth/suspend are verified separately.
- **GPS:** user-reported broken; investigate QMI LOC/modem offline state.
- **`fastboot reboot`:** unreliable on this bootloader. Use power-cycle or retry.

## Hardware verification checklist for future changes

- [ ] Boot into Plasma Mobile with correct panel and touch.
- [ ] GPU rendering fast (no software fallback); check `dmesg` for zap shader.
- [ ] `cam -l` sees both main and front cameras.
- [ ] Rear/front capture writes non-black frames and preview is usable.
- [ ] Camera preview is upright in Plasma Camera.
- [ ] No ext4 errors after userdata flashing.
- [ ] UART login still works.
- [ ] Update `PLAN.md` and this page with exact results/log snippets.
