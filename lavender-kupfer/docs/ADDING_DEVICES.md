# Adding more phones

This project is structured so SDM660 and lavender work can grow into broader
Linux phone compatibility. The main rule is to separate **shared SoC/kernel
support** from **device-specific wiring**, and to verify each hardware block
with explicit checkpoints.

## 1. Pick the reference port and pin it

1. Find the postmarketOS device port (or mainline DTS/driver work) for the
   target phone and SoC.
2. Record the upstream repository/commit in `reference/pmaports/COMMIT` and
   in the relevant `PKGBUILD` (`_pmos_commit` or equivalent).
3. Keep copies of the upstream reference deviceinfo, kernel config, firmware
   APKBUILD and DTS references under `reference/pmaports/`.
4. Never copy a DTS node, GPIO, regulator or firmware path without checking it
   against vendor sources (vendor DTBO/DTB, kernel source, board schematics if
   available) and hardware logs.

## 2. Reuse the common SoC package

For another SDM660 phone, reuse `pkgbuilds/device/device-sdm660-common` and
`pkgbuilds/linux/sdm660`:

- Put shared kernel patches (CAMSS, GPU, display, modem, etc.) in the common
  kernel package, with clear patch names and `camera.config`/extra config.
- Put shared userspace quirks, firmware search hooks, DMA-heap rules, UCM and
  service lists in `device-sdm660-common`.
- Keep lavender-specific wiring (regulators, panel touch module, camera MCLK/
  reset GPIOs, firmware blobs) in the device package.
- If another SoC is needed, create `device-<soc>-common` and `linux/<soc>`
  following the same pattern instead of overloading SDM660 files.

## 3. Create the device package

Use `pkgbuilds/device/device-sdm660-xiaomi-lavender/` as a template:

- `PKGBUILD` with a `pkgbase` and one package per panel/variant if the phone
  has multiple panel suppliers; use `devicepkg-helpers` to filter upstream
  `deviceinfo` for each variant.
- `deviceinfo` additions: data partition (`/dev/disk/by-partlabel/userdata`),
  correct microSD block device (check `mmcblk0` vs `mmcblk1` on that SoC),
  kernel cmdline (`console=ttyMSM0,...`, display workarounds), initramfs panel/
  touch/charger modules.
- `xiaomi-*.conf` for initramfs firmware files needed before the firmware
  search hook (e.g. GPU zap shader path).
- Tuning YAMLs for camera sensors if using libcamera SoftISP.
- `machine-info`, `rootston.ini` or desktop scaling as appropriate.
- A firmware package for vendor blobs, with pinned sources/checksums and the
  exact expected install path (`/lib/firmware/...`).

## 4. Add kernel/device support

Checklist for a new device:

- [ ] DTB builds and is installed in `/boot/dtbs/qcom/`; boot image appends the
      correct DTB.
- [ ] Panel variant selection works (DTB + initramfs panel/touch modules).
- [ ] GPU firmware/zap shader is in the default early-probe path and initramfs.
- [ ] Touch, UART console, charging/battery, Wi-Fi, modem, audio, sensors and
      cameras each have a checkpoint and evidence log.
- [ ] Camera DTS supplies are complete (`vdda`, `vdd_sec`, sensor rails,
      L11A/pull-ups if required); rotation values are tested in the target app.
- [ ] `scripts/make_sparse.py`/`check_sparse.py` flow applies if flashing
      `userdata` on a bootloader with sparse quirks.
- [ ] Device profiles exist in `kupferbootstrap.toml` with the target flavour
      and extra size if needed.

## 5. Add documentation and validation

- Add a profile and update `README.md` hardware table.
- Add device-specific notes to `docs/HARDWARE.md` (or a device page if the
  matrix grows) and camera details to `docs/CAMERA.md`.
- Extend `scripts/validate.sh` for new local checksums/variants.
- Keep the app-level workarounds (e.g. binned preview on software ISP) in shared
  package patches when they are generic, not copied per device.

## 6. Verification sequence

1. Build packages with `scripts/kbs.sh packages build ...`.
2. Run `scripts/validate.sh`.
3. Build the image for the device profile.
4. Verify the RAW sparse image and boot image contents locally.
5. Flash boot/vbmeta/userdata following `docs/FLASHING.md`.
6. Capture UART boot log; test each hardware block and record evidence.
7. Commit source, docs and status updates together. Mark anything not tested as
   unverified.
