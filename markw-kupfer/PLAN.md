# Xiaomi Redmi 4 Prime (`markw`) — AfterpartyOS/Kupfer plan

Last updated: 2026-12-26.

Goal: port AfterpartyOS (Kupfer-based, Plasma Mobile) to Xiaomi Redmi 4 Prime
(`markw`, MSM8953), including the rear PMI8950 flashlight/torch, with no UART
RX/TX assumption.

## Checkpoints

| Checkpoint | Status |
| --- | --- |
| CP1 — Import markw kernel config + PMI8950 torch patches | done |
| CP2 — Cross-build `linux-msm8953` 7.1.3 + markw DTB + torch module | done on host x86_64; `linux-msm8953-7.1.3-1` built |
| CP3 — Build markw device + firmware placeholder packages | done on host; `device-msm8953-xiaomi-markw-0.1-1`, `firmware-msm8953-xiaomi-markw-0.1-1` |
| CP4 — Build flashable markw image via AfterpartyOS pipeline | local KBS host build done (`msm8953-xiaomi-markw-plasma-mobile-full.img`, complete `aboot.bin` with qhypstub/lk2nd); CI run pending |
| CP5 — Verify boot/display/touch on markw hardware | pending (fastboot device not enumerated during last check; local image built, unflashed) |
| CP6 — Verify flashlight/torch (`white:flash`) on hardware | pending |
| CP7 — Verify Wi-Fi/Bluetooth/audio/modem/GPS/camera/charger/suspend | pending |
| CP8 — Add real vendor GPU zap firmware to a private/production image | pending |

## First flash attempt (2026-12-26)

- Flashed `aboot.bin` (40M, lk2nd+qhypstub+Android boot image) to `boot`
  and verified RAW-only sparse `userdata` (8.5G) to markw.
- First boot: host briefly enumerated a Kupfer USB gadget
  (`1d6b:0104`, Product `Arch Linux ARM`, RNDIS interface) for ~0.5 s, then
  it disconnected and did not reappear; no fastboot device afterward.
- Follow-up test flashing plain `aboot.img` over the lk2nd boot layout made the
  phone show a MI-logo bootloop (expected if lk2nd/qhypstub is required).
- Next: re-enter fastboot (`Volume Down + Power`) and restore the lk2nd boot
  image; collect logs via USB/network or lk2nd fastboot (`oem log`) and debug
  why the booted kernel resets/disconnects. No UART RX/TX is available.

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
  product/partition details when connected; local image is at
  `lavender-kupfer/.cache/images/msm8953-xiaomi-markw-plasma-mobile-full.img`
  (built 2026-12-26, not yet flashed).
- [x] Include `boot-qhypstub-git` dependency so lk2nd `aboot.bin` is complete
  (41,748,480 bytes; boot filesystem contains lk2nd.img, qhypstub.bin and aboot.img).
- [ ] Verify image boots with display/touch; check the markw DTS for
  simpledrm/panel and touch node wiring; add any missing patches from on-device
  logs.
- [ ] Test torch via `multi_intensity` / `brightness` on `/sys/class/leds/white:flash`.
- [ ] Obtain `a506_zap.mdt` and `a506_zap.b02` from the phone's own firmware for
  GPU acceleration; do not commit vendor files.
- [ ] Test modem/calls/SMS/data, Wi-Fi/Bluetooth, audio, cameras, charger,
  suspend once basic boot is confirmed.
