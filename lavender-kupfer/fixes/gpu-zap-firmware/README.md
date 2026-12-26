# GPU zap shader firmware path

## Problem

Adreno GPU acceleration did not come up correctly / Plasma Mobile was extremely
slow because the GPU zap shader firmware was not found during the early GPU
probe.

## Fix

- Install the Xiaomi lavender zap shader as `/lib/firmware/a512_zap.mbn`
  (default firmware search path, loaded before the late firmware search hook),
  and keep a copy at `/lib/firmware/kupfer/a512_zap.mbn`.
- Include `/lib/firmware/a512_zap.mbn` in the initramfs via the device package
  (`FILES+=(/lib/firmware/a512_zap.mbn)` in `xiaomi-lavender.conf`).
- Include Adreno `a530_pfp.fw`/`a530_pm4.fw` in initramfs through
  `device-sdm660-common/sdm660-common.conf`.
- Adreno quirks script from postmarketOS is installed by
  `device-sdm660-common`.

Files:

- `pkgbuilds/firmware/firmware-sdm660-xiaomi-lavender/PKGBUILD`
- `pkgbuilds/device/device-sdm660-xiaomi-lavender/xiaomi-lavender.conf`
- `pkgbuilds/device/device-sdm660-common/sdm660-common.conf`
- `pkgbuilds/device/device-sdm660-common/sdm660-adreno-quirks.sh`

## Verification

Verified on the phone: after moving `a512_zap.mbn` to the default path and
adding the UART console, Plasma Mobile renders with GPU acceleration instead of
slow software rendering. `a512_zap.mbn` loads successfully in boot logs.

## Caveats

- Keep the default-path copy; the `/lib/firmware/kupfer/` copy alone was not
  sufficient for the early probe.
- If updating firmware, verify both initramfs inclusion and the logged load.
