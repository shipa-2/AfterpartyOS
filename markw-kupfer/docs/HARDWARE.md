# markw hardware status (AfterpartyOS / Kupfer)

Standalone AfterpartyOS feature table for the Xiaomi Redmi 4 Prime (`markw`,
MSM8953). No UART RX/TX is wired on the test unit, so every entry requires
fastboot/USB/SSH or on-device evidence.

Last hardware run: 2026-12-26/27 on the test unit (serial `e2d5c4b27d93`).

| Feature | Status | Evidence / notes |
| --- | --- | --- |
| Boot to Plasma Mobile | **Verified** | Plain boot image (`mdss,r63350` + FT5336 DTB patches) boots from the stock bootloader; Plasma Mobile lockscreen starts. No `lk2nd` node in `/proc/device-tree`. |
| Display | **Verified** | `1a94000.dsi.0` bound to `panel-r63350` (`panel-mdss-r63350`); `/sys/class/drm/card0-DSI-1` status `connected`, enabled, mode `1080x1920`; backlight max 4095, brightness 2048. |
| Touch | **Partial** | `edt-ft5336` at i2c-2 `0x38` binds `edt_ft5x06`; input device `generic ft5x06 (51)`, handler `event1`. Physical gesture confirmation pending. |
| GPU acceleration | **Verified** | Adreno 506 (`1c00000.gpu`) initializes and binds `msm`; `a506_zap.mdt/b00/b01/b02` copied from the phone's stock `cust`/vendor partition to `/lib/firmware/qcom/msm8953/xiaomi/markw/`. No zap-shader load error; `/dev/dri/renderD128` present; KWin selects DRM backend. Firmware is not stored in git. |
| USB networking / SSH | **Verified** | RNDIS gadget `1d6b:0104` (`Arch Linux ARM`), host `172.16.42.2`, device `usb0` `172.16.42.1/24`; SSH used for bring-up. |
| UART console | Unavailable | no RX/TX wired |
| Flashing | **Verified** | Flashed plain boot image to `boot` and RAW-only sparse `userdata`; device boots the new image. Raw `dd` to `/dev/mmcblk1p21` was also used for the local DTB test. |
| Wi-Fi / Bluetooth | Unverified | combo drivers enabled in kernel config; test pending |
| Modem / calls / SMS / data | Unverified | test pending |
| GPS | Unverified | test pending |
| Audio | Unverified | AW8738 speaker amp + WCD codec in config; userspace UCM test pending |
| Cameras | Unverified | S5K3L8 rear / OV5670 front drivers in config; userspace test pending |
| Flashlight | **Partial** | PMI8950 driver loaded; LED currently registers as `white:torch`; `multi_intensity` `4 4` and `brightness` 4→0 toggle successfully. Patch `0005` makes the driver use DT label `white:flash`; rebuild/visual check pending. Battery was heavily discharged (3.49 V / 1% charging during test); lockscreen bootloop may be a low-battery brownout. |
| Charging / battery | Unverified | power supply reports `Battery` / `USB` and `Charging`; endurance test pending. Keep charger connected while testing. |
| Suspend | Unverified | test pending |

## Boot path notes

- Stock bootloader boots the plain Android boot image directly; `lk2nd` is not
  needed. The combined `aboot.bin` (`lk2nd + qhypstub + aboot.img`) did not
  boot on this unit, and `fastboot flash boot` inside lk2nd has a 512 KiB
  offset behavior that caused confusion earlier. `deviceinfo_lk2nd` is unset.
- The kernel command line from the stock bootloader includes
  `androidboot.mode=charger` when started while plugged into USB; boot still
  reached Plasma/SSH after the battery recovered.

See [`../../docs/DEVICE_FEATURES.md`](../../docs/DEVICE_FEATURES.md) for the
all-device matrix and [`../../afterparty/PLAN.md`](../../afterparty/PLAN.md)
for build/CI checkpoints.
