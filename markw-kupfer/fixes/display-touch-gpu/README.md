# markw display / touch / GPU bring-up fixes

These fixes make the mainline MSM8953 kernel usable on the Xiaomi Redmi 4
Prime (`markw`) with AfterpartyOS/Kupfer. All hardware evidence is from the
test unit (serial `e2d5c4b27d93`, 2026-12-26/27).

## Display panel

- **Problem:** markw DTS used `compatible = "xiaomi,markw-panel"` in `&panel`,
  which no kernel panel driver matches. The DSI device stayed without a
  driver and no `/dev/dri` appeared (no display output).
- **Bootloader evidence:** stock cmdline reports
  `mdss_mdp.panel=1:dsi:0:qcom,mdss_dsi_r63350_1080p_video:1:none:cfg:single_dsi`.
- **Fix:** `0003-arm64-dts-msm8953-xiaomi-markw-use-mdss-r63350-panel.patch`
  sets `compatible = "mdss,r63350"`.
- **Result:** `panel-mdss-r63350` (`panel-r63350`) binds at
  `1a94000.dsi.0`; `/sys/class/drm/card0-DSI-1` is `connected`/enabled with
  mode `1080x1920`; backlight `max_brightness=4095`, `brightness=2048`;
  Plasma Mobile lockscreen starts.
- `deviceinfo_modules_initfs` now includes `panel_mdss_r63350` so the panel
  module is available in the initramfs on rebuilt images.

## Touchscreen

- **Hardware:** EDT FT5336/FT5306-compatible controller at i2c address `0x38`
  (user-confirmed `edt,edt-ft5336`, handled by `edt-ft5x06`).
- **Problem:** markw DTS already had `&ft5406_ts` with
  `compatible = "edt,edt-ft5336", "edt,edt-ft5306"` but inherited
  `status = "disabled"`, so no input device was created.
- **Fix:** `0004-arm64-dts-msm8953-xiaomi-markw-enable-ft5336-touchscreen.patch`
  sets `status = "okay"`.
- **Result:** `/sys/bus/i2c/devices/2-0038` is named `edt-ft5336`, bound to
  `edt_ft5x06`; input device `generic ft5x06 (51)` on `event1`. Physical
  gesture confirmation pending.

## GPU acceleration / zap shader firmware

- **Problem:** without `a506_zap.*`, `msm` logs
  `adreno_zap_shader_load ... Unable to load qcom/msm8953/xiaomi/markw/a506_zap.mdt`,
  `gpu hw init failed: -2`, and Plasma runs with software rendering.
- **Firmware source:** the phone's stock `cust` partition (ext4 label
  `vendor`, PARTLABEL `cust`) contains `/firmware/a506_zap.mdt`,
  `a506_zap.b00`, `a506_zap.b01`, `a506_zap.b02`.
- **Fix (local/production image, not committed):** copy those files to
  `/lib/firmware/qcom/msm8953/xiaomi/markw/` on the device/image. See
  [`../../docs/TESTING.md`](../../docs/TESTING.md).
- **Result:** Adreno 506 (`1c00000.gpu`) initializes and binds `msm`; no
  zap-shader error; `/dev/dri/renderD128` present; KWin selects DRM backend.
- `firmware-msm8953-xiaomi-markw` stays a placeholder in git; vendor blobs
  must come from the user's own phone.

## Bootloader note

`markw` boots a plain Android boot image (`aboot.img`) directly from the
stock bootloader; `lk2nd`/`qhypstub` are not required. Earlier combined
`lk2nd+qhypstub+aboot.bin` images did not boot. `deviceinfo_lk2nd` was
removed from the markw device package. (In lk2nd fastboot mode,
`fastboot flash boot` writes at a 512 KiB offset; avoid mixing both layouts.)
