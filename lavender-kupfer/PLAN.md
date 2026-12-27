# Kupfer on Xiaomi Redmi Note 7 (`lavender`, SDM660) — Plan & Status

Last updated: 2026-12-26.

Goal: boot Kupfer (Arch Linux for mobile) with Plasma Mobile on the Xiaomi Redmi
Note 7 (`lavender`, SDM660), based on postmarketOS `sdm660-mainline` sources,
with working GPU, UART debug, safe flashing and camera support. Keep
hardware-only checks explicit and evidence-backed.

References:

- postmarketOS pmaports commit `011f6d547a463880d6c138a997e7f212350485fa`
  (pinned files under `reference/pmaports/`)
- `sdm660-mainline/linux` tag `v7.2.15-sdm660`
- Kupfer `pkgbuilds` base `23dc12651400e95168802b6a6ae0d12a768781c0`, branch
  `lavender-sdm660`
- Per-fix details: [`fixes/README.md`](fixes/README.md)

## Status overview

| Checkpoint | Status |
| --- | --- |
| CP0 — Reference audit & project setup | done |
| CP1 — Package skeleton & pinned inputs | done |
| CP2 — Schema/format checks | done |
| CP3 — Kernel source/config verification & build | done |
| CP4 — Device/common/firmware packages | done |
| CP5 — Static validation & checksum verification | done |
| CP6 — Image build (Plasma Mobile) | done (latest camera preview/rotation image built) |
| CP7 — Hardware flash & boot (Shenchao) | done (latest boot + RAW-only sparse userdata flashed 2026-12-26) |
| CP8 — Camera bring-up (rear S5KGM1, front OV13855) | kernel/userspace capture done; preview/rotation UI check pending |
| CP9 — Optional depth camera S5K5E8 | not started |
| CP10 — Flashlight/torch LED (PM660L) | done (flashed; `white:flash` sysfs on/off verified, visual check pending) |
| CP11 — Other subsystems (WiFi/modem/sensors/audio/USB/GPS) | open / partially verified |

## What is verified on hardware

- Boots Plasma Mobile on the Shenchao panel via Android v0 boot image with
  appended DTB; touch works.
- GPU acceleration works after installing `a512_zap.mbn` at
  `/lib/firmware/a512_zap.mbn` and adding it to initramfs; Adreno quirks and
  `a530_pfp.fw`/`a530_pm4.fw` are included. See
  [`fixes/gpu-zap-firmware/`](fixes/gpu-zap-firmware/README.md).
- UART console works: `/dev/ttyUSB0`, 115200 8N1, user `shipa` / password `1`
  (default profile). Helpers in `scripts/uart_login.py` / `uart_cmd.py`. See
  [`fixes/uart-console/`](fixes/uart-console/README.md).
- Userdata flashing works with the RAW-only sparse image from
  `scripts/make_sparse.py`, verified by `scripts/check_sparse.py`; no ext4
  corruption after flash. See
  [`fixes/raw-only-sparse-userdata/`](fixes/raw-only-sparse-userdata/README.md).
- Camera probe: S5KGM1 (`chip id 0x8d1`) and OV13855 (`chip id 0xd855`) probe;
  `/dev/media0`, `/dev/video0`–`/dev/video5` (CAMSS), `/dev/video6`/`7`
  (Venus) exist; `cam -l` lists both cameras. See
  [`fixes/camera-kernel-bringup/`](fixes/camera-kernel-bringup/README.md).
- Camera capture via libcamera SoftISP works for front and rear using the
  system DMA heap; tuning YAMLs load from `/usr/share/libcamera/ipa/simple/`.
  See [`fixes/camera-userspace-libcamera/`](fixes/camera-userspace-libcamera/README.md)
  and [`fixes/camera-dma-heap/`](fixes/camera-dma-heap/README.md).
- Package/tooling fixes for Plasma Mobile: local flavour (`dolphin` replaces
  unavailable `index-fm`, adds `plasma-camera`) and `qt5-feedback` for
  `hfd-service`. See
  [`fixes/plasma-mobile-packages/`](fixes/plasma-mobile-packages/README.md).

## Flashlight (2026-12-26)

- Added `0006-arm64-dts-qcom-sdm660-xiaomi-lavender-enable-flash-led.patch`:
  `&pm660l_flash` enabled with one white flash LED using ganged channels 1+2
  (torch 500 mA, flash 1500 mA / 1280 ms).
- Added `leds_qcom_flash` to `device-sdm660-common` initramfs modules
  (`device-sdm660-common 0.1-5`, kernel `linux-sdm660 7.2.15-4`).
- Flashed the rebuilt boot image; `/sys/class/leds/white:flash` appears and is
  world-writable via `99-flashlight.rules`. Writing `255`/`0` to `brightness`
  succeeds and reads back `255`/`0`. See `fixes/flashlight/README.md`.
- User confirmed 2026-12-27 that the port works fully except modem and GPS;
  flashlight visual/Plasma tile checks are considered confirmed.

## Latest camera fixes (verify after flash)

- [`fixes/camera-rotation/`](fixes/camera-rotation/README.md): swapped DTS
  rotation values (main 270°, front 90°) to correct 180° rotated image in the
  camera app.
- [`fixes/camera-preview-binned/`](fixes/camera-preview-binned/README.md): local
  `plasma-camera` patch uses 2×2 binned ~3 MP preview for smooth framerate and
  switches to full resolution for still capture.
- `&camss` now has `vdd_sec-supply = <&vreg_l1b_0p925>` (removes dummy-regulator
  warning).

Latest flash verification (2026-12-26):

- Boot image extracted from the rebuilt ext2 boot partition (`aboot.img`,
  29,233,152 bytes) flashed to `boot`; RAW-only sparse userdata image
  (SHA-256 `e5dfb4fbcf51d6c2ddac94e50101a7d90faf0d702f094dd9daf6a84e04f2c39b`)
  verified and flashed to `userdata`; phone booted Plasma Mobile.
- On-device: `uname -r` = `7.2.15-sdm660`, `plasma-mobile` active,
  `plasma-camera 27.03.70-1`, `linux-sdm660 7.2.15-3`, `libcamera 0.7.2-4`.
- `cam -l` lists both cameras; `/dev/dma_heap/system` is `root:video 0660`,
  CMA heaps root-only.
- Live DTB rotation values confirmed:
  `/proc/device-tree/soc@0/cci@ca0c000/i2c-bus@1/camera@10/rotation` = `270`
  (rear), `.../camera@36/rotation` = `90` (front).

Pending visual confirmation in Plasma Camera (human check):

- [x] Confirm preview framerate is acceptable in Plasma Camera (both cameras).
      User confirmed 2026-12-27 that the port works fully except modem and GPS.
- [x] Confirm preview and saved photos are upright (both cameras).
- [x] Confirm still capture is full resolution and preview returns normally after
      taking a photo.
- [x] Confirm `journalctl --user` shows reduced preview configuration sizes and
      no camera errors.

## Known open issues / next steps

- [ ] **microSD device path:** `deviceinfo_partitions_microsd` in
      `device-sdm660-xiaomi-lavender/PKGBUILD` is `/dev/mmcblk1`, but internal
      eMMC is `mmcblk1` and microSD is `mmcblk0`. Fix to `/dev/mmcblk0`,
      update `scripts/validate.sh`, rebuild device package/image and test.
- [ ] **libcamera sensor metadata:** add static sensor properties and camera
      sensor helpers for `s5kgm1`/`ov13855` to remove warnings and improve
      exposure/AGC behavior (capture currently works with defaults).
- [ ] **Depth camera:** optionally enable S5K5E8 in DTS (CCI0 `0x18`,
      CSIPHY0, MCLK0/gpio32, reset gpio48) and test.
- [ ] **Modem:** DMS stays `offline` (`DeviceNotReady` on `--dms-set-operating-mode=online`,
      band capabilities `none`) even with QRTR services, SIM/IMEI, USIM provisioning and IPA
      loaded. See `docs/HARDWARE.md` / diagnostics below.
- [ ] Re-test modem after stock EFS/PDC persistence question is resolved; current live unit
      was restored to its pre-test EFS backup and read-only rmtfs / blacklisted IPA state.
- [ ] **Wi-Fi (WCN3990/ath10k):** investigate crashes/log spam and test scan /
      association.
- [ ] **Sensor registry:** `qcom_sns_reg` missing `qcom/sensors/sns.reg`;
      test/provide firmware for accelerometer/orientation.
- [ ] **USB gadget/host:** verify USB networking/ADB behavior in Linux mode
      (UART remains primary debug path).
- [ ] **Audio/charging/telephony:** validate end-to-end on hardware (UCM and
      services are packaged; voice-call routing still needs confirmation).
- [ ] Test BOE and Tianma panel DTBs/variants on real hardware if available.


## Modem diagnostics (2026-12-27)

- Baseline: `qmicli --dms-get-operating-mode` reports `offline`, `--dms-get-band-capabilities`
  reports `Bands: none / LTE bands: none`, and `--dms-set-operating-mode=online` fails with
  QMI error 52 `DeviceNotReady`. SIM is in physical slot 2 (USIM ready after slot provisioning);
  `mmcli` sees IMEI `860941046842765`, QRTR and IPA (when manually loaded) are up.
- PDC baseline had 0 platform configs and 25 software configs with `Megafon_RU_Commercial`
  pending. The stock `modem_pr/mcfg/configs/mcfg_hw/oem_hw.txt` is an empty 0-byte file, so the
  modem fetched only software configs from `tqftpserv`.
- Temporarily replacing the target `modem_pr` with a writable copy, populating `oem_hw.txt` with
  the three SDM660 `mcfg_hw` entries, and changing `mbn_hw.dig`/`mbn_sw.dig` forced a full MCFG
  sync. The modem requested all three hardware MCFG files and PDC then listed
  `cmcc_subsidized-SDM660`, `SS-LA-SDM660` and `SR_DSDS-LA-7+7_mode-SDM660` plus software configs.
- `--pdc-load-config` with `ROW_Commercial` succeeds (qmicli 1.38.0 segfaults on the mmap
  `g_free` bug; workaround `LD_PRELOAD` no-op `g_free`). `--pdc-activate-config` for platform
  or software reports success and resets the modem, but platform configs do not persist/list
  after the reset (software returns to existing Megafon state); `rmtfs` logs a 2 MiB write to
  `modem_fs1` during activation.
- Adding the `fsg_oem_1/2 -> fsg` entries to `rmtfs` and running it read-write did not resolve
  `DeviceNotReady`; `fsc` is all-zero and `modemst1/2`/`fsg` are non-empty stock EFS images.
  Test state was reverted to the original EFS backup (`fsg fb93eb81…`, `modemst1 223e5a77…`,
  `modemst2 d9f25678…`, `fsc 9f1dcbc3…`), original read-only `rmtfs -r -P -s`, original
  `msm-firmware-loader.sh`, blacklisted ipa/rmnet, and disabled test services.
- Compare against Cheip OS lavender port (verified LTE registration on same SoC/base kernel):
  missing differences include newer `msm-firmware-loader` 1.10 (`/run/msm-firmware-loader`),
  newer `tqftpserv` path handling, and kernel patches `0010/0012/0013/0014`; next step is to
  test the stock platform MCFG persistence/firmware route before changing EFS again.

## Build/flash workflow recap

```sh
cd lavender-kupfer
./scripts/validate.sh
KUPFERBOOTSTRAP=/path/to/kupferbootstrap ./scripts/kbs.sh packages build \
    linux/sdm660 device/device-sdm660-common \
    device/device-sdm660-xiaomi-lavender plasma_mobile/plasma-camera
KUPFERBOOTSTRAP=/path/to/kupferbootstrap ./scripts/kbs.sh image build
```

Flashing: see [`docs/FLASHING.md`](docs/FLASHING.md). Always regenerate and
verify the RAW-only sparse image for the current `full.img`; do not flash a
stale sparse image.
