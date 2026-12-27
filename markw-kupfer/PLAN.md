# Xiaomi Redmi 4 Prime (`markw`) — AfterpartyOS/Kupfer plan

Last updated: 2026-12-27.

Goal: port AfterpartyOS (Kupfer-based, Plasma Mobile) to Xiaomi Redmi 4 Prime
(`markw`, MSM8953), including the rear PMI8950 flashlight/torch, with no UART
RX/TX assumption.

## Checkpoints

| Checkpoint | Status |
| --- | --- |
| CP1 — Import markw kernel config + PMI8950 torch patches | done |
| CP2 — Cross-build `linux-msm8953` 7.1.3 + markw DTB + torch module | done on host x86_64; local build `7.1.3-1`; repo now carries panel/touch/torch-label patches `0003`–`0005` (rebuild pending) |
| CP3 — Build markw device + firmware placeholder packages | done; deviceinfo now drops lk2nd/qhypstub, adds `panel_mdss_r63350` early module; firmware remains placeholder (vendor blobs not committed) |
| CP4 — Build flashable markw image via AfterpartyOS pipeline | local KBS host build done; CI run pending |
| CP5 — Verify boot/display/touch on markw hardware | **boot/display/SSH/GPU verified**; touch driver binds (physical gesture confirmation pending) |
| CP6 — Verify flashlight/torch on hardware | **partial**: `white:torch` on/off brightness toggle works in sysfs; driver label patch `0005` pending rebuild; visual/Plasma tile check pending |
| CP7 — Verify Wi-Fi/Bluetooth/audio/modem/GPS/camera/charger/suspend | pending (battery was at 3.49 V / 1% charging during bring-up) |
| CP8 — Add real vendor GPU zap firmware to a private/production image | **done on live test unit** by copying `a506_zap.*` from stock `cust` partition to `/lib/firmware/qcom/msm8953/xiaomi/markw/`; repo keeps placeholder only |

## Working hardware facts (2026-12-26/27)

- **Flashing/boot:** plain Android boot image (`aboot.img`) flashed to `boot`
  boots directly from the stock bootloader. No `lk2nd` in `/proc/device-tree`
  or cmdline. Combined `lk2nd+qhypstub+aboot.bin` did not boot on this unit.
  `deviceinfo_lk2nd` was removed.
- **Display:** `soc@0/display-subsystem@1a00000/dsi@1a94000/panel@0` with
  `compatible = "mdss,r63350"` binds `panel-mdss-r63350` (`panel-r63350`);
  `card0-DSI-1` connected/enabled, mode `1080x1920`, backlight 2048/4095.
  Plasma Mobile lockscreen starts.
- **Touch:** `edt-ft5336` at i2c-2 `0x38` (`edt,edt-ft5336`,
  `edt,edt-ft5306`) binds `edt-ft5x06`; input `generic ft5x06 (51)` on
  `event1`.
- **GPU:** after copying the phone's stock `a506_zap.mdt/b00/b01/b02` from
  the `cust`/vendor partition (LABEL `vendor`, files under `/firmware/`) into
  `/lib/firmware/qcom/msm8953/xiaomi/markw/`, Adreno 506 initializes with no
  zap-shader error; `/dev/dri/renderD128` exists and KWin selects the DRM
  backend. Without these files, the kernel logs
  `Unable to load .../a506_zap.mdt` and falls back to software rendering.
- **USB/SSH:** RNDIS gadget `1d6b:0104`, `usb0` = `172.16.42.1/24`.
- **Torch:** PMI8950 driver loads; current LED name is `white:torch` (driver
  hardcodes it in `0001`; patch `0005` honors the DT label `white:flash`).
  `multi_intensity = "4 4"`, `brightness = 4` -> `0` works in sysfs.
- **Battery:** 3.49 V / 1%, `Charging`; earlier USB dropouts coincided with
  near-empty battery. The user later found the phone heavily discharged; the
  lockscreen bootloop may be a low-battery brownout rather than only a software
  loop. Charge it powered off to a healthy level before retesting, and keep it
  on USB power during heavy bring-up.

## Fixes in the kernel package

- `0001-leds-qcom-pmi8950-torch-and-dts.patch` — PMI8950 torch driver (from
  Kostiantyn Andriiuk's xiaomi-vince work; headers preserved)
- `0002-arm64-dts-msm8953-xiaomi-markw-enable-pmi8950-flash-led.patch` —
  enables flash node with label `white:flash`
- `0003-arm64-dts-msm8953-xiaomi-markw-use-mdss-r63350-panel.patch` —
  selects `mdss,r63350` panel
- `0004-arm64-dts-msm8953-xiaomi-markw-enable-ft5336-touchscreen.patch` —
  enables FT5336/FT5306 touchscreen (`status = "okay"`)
- `0005-leds-qcom-pmi8950-torch-honor-devicetree-label.patch` — uses DT
  `label` property for the LED name (`white:flash`)

## Open questions / next steps

- [ ] Confirm physical touch gestures on the Plasma lockscreen.
- [ ] Rebuild kernel/device packages with patches `0003`–`0005` and the
      updated `deviceinfo_modules_initfs` (`panel_mdss_r63350`), build a fresh
      image, and verify out-of-the-box boot without manual DTB editing.
- [ ] Verify LED appears as `white:flash` after patch `0005` and test Plasma
      torch toggle (visual confirmation).
- [ ] Document/extract stock `cust` firmware copy step for production images
      without committing vendor files (see `markw-kupfer/docs/TESTING.md`).
- [ ] Test Wi-Fi, Bluetooth, audio, modem/calls/SMS/data, GPS, cameras,
      charging/battery endurance and suspend.
- [ ] Run self-hosted CI workflow and attach markw artifacts/release.
