# Pinned upstream references (`aries`)

- Device codename: `aries` — Sony Xperia Z3 Compact D5803/D5833.
- Mainline DTS (Linux upstream / msm8974-mainline):
  `arch/arm/boot/dts/qcom/qcom-msm8974pro-sony-xperia-shinano-aries.dts`
  compatible: `"sony,xperia-aries", "qcom,msm8974pro", "qcom,msm8974"`.
- `msm8974-mainline/linux` default branch at research time:
  `qcom-msm8974-6.16.y` (pin exact tag/commit when adding kernel package).
- postmarketOS `pmaports` snapshot used for reference (2026-12-27):
  commit `86fd37f5fdd1892995514042d45a523c3bb11c00`:
  - `device/testing/device-sony-leo` (Z3 sibling; adapt for aries)
  - `device/testing/linux-postmarketos-qcom-msm8974` (pkgver `6.16.12`)
  - `device/testing/soc-qcom-msm8974`
- Firmware packages for `leo` exist in pmaports, but **aries firmware must come
  from the aries unit's own stock partitions** until verified.

Keep downloaded sources/tarballs/build outputs out of git.
