# Xiaomi Redmi 4 Prime (`markw`) — AfterpartyOS/Kupfer plan

Last updated: 2026-12-26.

Goal: port AfterpartyOS (Kupfer-based, Plasma Mobile) to Xiaomi Redmi 4 Prime
(`markw`, MSM8953), including the rear PMI8950 flashlight/torch, with no UART
RX/TX assumption.

## Checkpoints

| Checkpoint | Status |
| --- | --- |
| CP1 — Import markw kernel config + PMI8950 torch patches from `markw-nura` | done |
| CP2 — Cross-build `linux-msm8953` 7.1.3 + markw DTB + torch module | done on host x86_64; `linux-msm8953-7.1.3-1` built |
| CP3 — Build markw device + firmware placeholder packages | done on host; `device-msm8953-xiaomi-markw-0.1-1`, `firmware-msm8953-xiaomi-markw-0.1-1` |
| CP4 — Build flashable markw image via AfterpartyOS pipeline | local/CI build in progress |
| CP5 — Verify boot/display/touch on markw hardware | pending (fastboot device not enumerated during last check) |
| CP6 — Verify flashlight/torch (`white:flash`) on hardware | pending |
| CP7 — Verify Wi-Fi/Bluetooth/audio/modem/GPS/camera/charger/suspend | pending |
| CP8 — Add real vendor GPU zap firmware to a private/production image | pending |

## Flashlight patch checkpoint

- Driver: `afterparty/pkgbuilds/linux/msm8953/0001-leds-qcom-pmi8950-torch-and-dts.patch`
- Markw DTS: `afterparty/pkgbuilds/linux/msm8953/0002-arm64-dts-msm8953-xiaomi-markw-enable-pmi8950-flash-led.patch`
- Kconfig: `CONFIG_LEDS_QCOM_PMI8950_TORCH=m` in `linux/msm8953/extra_config`
- Built module confirmed in kernel package:
  `usr/lib/modules/7.1.3-msm8953/kernel/drivers/leds/leds-qcom-pmi8950-torch.ko`
- Expected sysfs label: `/sys/class/leds/white:flash` (DT `label = "white:flash"`).
- Hardware test pending; no UART output available.

## Open questions / next steps

- [ ] Check markw in fastboot (`fastboot devices -l`) and capture `getvar`
  product/partition details when connected.
- [ ] Verify image boots with display/touch; note that Nura's markw DTS has
  display via simpleframebuffer/new panels and touch nodes disabled in the
  snapshot; test and import any missing Nura DTS/panel/touch patches if needed.
- [ ] Test torch via `multi_intensity` / `brightness` on `/sys/class/leds/white:flash`.
- [ ] Obtain `a506_zap.mdt` and `a506_zap.b02` from the phone's own firmware for
  GPU acceleration; do not commit vendor files.
- [ ] Test modem/calls/SMS/data, Wi-Fi/Bluetooth, audio, cameras, charger,
  suspend once basic boot is confirmed.
