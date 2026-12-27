# AGENTS.md — `aries-afterparty` (Sony Xperia Z3 Compact, MSM8974 / ARMv7)

## Scope

Port AfterpartyOS to Sony Xperia Z3 Compact (`aries`, D5803/D5833), a 32-bit
ARMv7 MSM8974Pro device. Keep all port-specific evidence and docs here; shared
distro/ARMv7 build changes belong in `../afterparty/`.

## Golden rules

1. **Evidence over claims.** Never mark display, touch, GPU, modem, audio,
   cameras or suspend verified without on-device evidence. Update
   `PLAN.md`, `docs/HARDWARE.md` and the root matrix when verified.
2. **Hardware safety.** Before unlocking/flashing, confirm exact model and
   bootloader state, back up TA/DRM keys if still locked, and back up existing
   boot/recovery and partition table. Unlocking wipes userdata. Never flash
   bootloader/modem/TA partitions unless a documented recovery path exists.
3. **No vendor blobs in git.** Keep firmware packages as placeholders; copy
   the phone's own partitions into private images.
4. **ARCHITECTURE:** this port is **armv7h**, unlike the existing aarch64
   lavender/markw targets. Do not assume aarch64 packages, toolchains or CI
   artifacts work. Validate every package's `arch=` and kernel build separately.
5. **No build artifacts in git.** Ignore caches, source trees, downloaded
   tarballs, generated images and sparse userdata.

## Hardware bring-up workflow (to establish)

- First connect the phone and record: exact model D5803/D5833, bootloader
  unlock state, existing ROM, USB IDs, `fastboot getvar all`, partition table.
- Use mainline DTS `qcom-msm8974pro-sony-xperia-shinano-aries` and the
  `msm8974-mainline/linux` kernel line; do not reuse sdm660/msm8953 kernel code.
- Reference packages to adapt: `device-sony-leo`, `soc-qcom-msm8974`,
  `linux-postmarketos-qcom-msm8974` 6.16.12, firmware packages from the phone's
  own stock partitions (see `reference/README.md`).
- Establish a debug channel early (USB RCM/fastboot, USB networking/SSH, or
  documented UART pads). Capture logs and update `PLAN.md` at each checkpoint.

## Change checklist

- [ ] Make the smallest coherent change in the right directory.
- [ ] Run offline validation (`../afterparty/scripts/validate.sh` once armv7
      checks exist) and affected package builds.
- [ ] Verify on hardware when possible; record commands/logs.
- [ ] Update `PLAN.md`, `docs/HARDWARE.md`, `fixes/README.md` and root
      `README.md`/`docs/DEVICE_FEATURES.md` when status changes.
- [ ] Check `git status` for generated files before committing.
