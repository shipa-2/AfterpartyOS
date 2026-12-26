# Device feature matrix (standalone evidence)

This table is maintained by AfterpartyOS from its own builds and on-device
checks. It does not inherit status claims from other distributions or port
trees.

Status key:

- **Verified** — tested on the named device/panel with AfterpartyOS/Kupfer.
- **Partial** — some functionality works, with named limitations.
- **Open** — investigated; a blocker is recorded in the port docs.
- **Built** — cross-built in packages/CI, not yet tested on hardware.
- **Unverified** — no AfterpartyOS on-device evidence yet.

| Feature | `lavender` Shenchao (SDM660) | `lavender` BOE / Tianma | `markw` (MSM8953) |
| --- | --- | --- | --- |
| Boot to Plasma Mobile | Verified — Plasma Mobile boots from Android v0 boot image with appended DTB | Unverified — DTBs/initramfs built only | **Verified** — stock bootloader boots plain `aboot.img` directly (no lk2nd); Plasma Mobile lockscreen starts |
| Display | Verified — Shenchao panel initializes and renders | Unverified | **Verified** — `mdss,r63350` binds `panel-mdss-r63350`; `card0-DSI-1` connected/enabled 1080x1920, backlight on |
| Touch | Verified — works in Plasma Mobile | Unverified | **Partial** — `edt-ft5336` at i2c-2 `0x38` binds `edt_ft5x06`; input `generic ft5x06 (51)` on `event1`; physical gesture check pending |
| GPU acceleration | Verified — Adreno acceleration with `a512_zap.mbn` in initramfs; software fallback without it | Unverified | **Verified** — Adreno 506 init with phone's own `a506_zap.{mdt,b00,b01,b02}` copied from stock `cust`/vendor partition; no zap error, `/dev/dri/renderD128`, KWin uses DRM backend |
| USB networking / SSH | Verified — `usb0` SSH at `172.16.42.1` used for debugging | Unverified | **Verified** — RNDIS `usb0` `172.16.42.1`, SSH used for bring-up |
| UART console | Verified — `/dev/ttyUSB0`, 115200 8N1 | Unverified | Unavailable on the test unit (no RX/TX wired) |
| Flashing | Verified — `boot` + `vbmeta` + RAW-only sparse `userdata`; `make_sparse.py`/`check_sparse.py` verified | Unverified | **Verified** — plain boot image to `boot` + RAW-only sparse `userdata`; device boots |
| Wi-Fi | Verified — user-confirmed working on lavender | Unverified | Unverified |
| Bluetooth | Verified — user-confirmed working on lavender | Unverified | Unverified |
| Modem / calls / SMS / data | Open — ModemManager sees modem, IMEI, SIM in slot 2 and `rmnet_ipa0`, but DMS stays `offline` with `DeviceNotReady`; calls/data do not work yet | Unverified | Unverified |
| GPS | Broken — user-reported not working on lavender | Unverified | Unverified |
| Audio | Verified — user-confirmed working end-to-end | Unverified | Unverified |
| Cameras | Verified — rear S5KGM1 + front OV13855 probe, capture, binned preview, full-res stills and rotation (270°/90°) accepted in Plasma Camera | Unverified | Unverified |
| Flashlight | Verified — LED `white:flash` on/off works; Plasma tile check previously pending | Unverified | **Partial** — PMI8950 driver loads, current LED `white:torch` toggles `multi_intensity`/`brightness` 4→0 in sysfs; patch `0005` honors DT label `white:flash`; visual/Plasma tile check pending |
| Charging / battery | Verified — user-confirmed working | Unverified | Unverified |
| Suspend | Verified — user-confirmed working | Unverified | Unverified |

## Evidence and links

- `lavender` details: [`../lavender-kupfer/docs/HARDWARE.md`](../lavender-kupfer/docs/HARDWARE.md),
  [`../lavender-kupfer/PLAN.md`](../lavender-kupfer/PLAN.md)
- `markw` details: [`../markw-kupfer/docs/HARDWARE.md`](../markw-kupfer/docs/HARDWARE.md),
  [`../markw-kupfer/PLAN.md`](../markw-kupfer/PLAN.md)
- Build status and CI: [`../afterparty/PLAN.md`](../afterparty/PLAN.md)

When a check passes on hardware, update this table together with the port's
`PLAN.md`, `docs/HARDWARE.md` and (if it is a reusable fix) a
`fixes/<slug>/README.md`.
