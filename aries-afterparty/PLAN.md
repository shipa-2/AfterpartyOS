# Sony Xperia Z3 Compact (`aries`) — AfterpartyOS/Kupfer plan

Last updated: 2026-12-27.

Goal: bring AfterpartyOS (ARMv7 / Kupfer fork) to the Sony Xperia Z3 Compact
(`aries`, D5803/D5833, MSM8974Pro). The device is available/ready for bring-up;
no hardware validation has happened yet.

## Checkpoints

| Checkpoint | Status |
| --- | --- |
| CP0 — Confirm model, bootloader state, TA backup and partition layout | pending |
| CP1 — Pin upstream msm8974-mainline / pmOS references | done (see `reference/README.md`; mainline aries DTS identified) |
| CP2 — Add ARMv7 (armv7h) build target/toolchain/CI support in `afterparty/` | pending |
| CP3 — Build `linux-msm8974` 6.16.x with aries DTB and config | pending |
| CP4 — Build device/firmware placeholder packages | pending |
| CP5 — Build flashable ARMv7 image and verify boot | pending |
| CP6 — Verify display, touch, USB/SSH/UART, GPU | pending |
| CP7 — Verify Wi-Fi/BT, audio, modem, GPS, cameras, charging, suspend | pending |

## Open questions / first tasks

- [ ] Confirm exact model on the unit (D5803 or D5833), current ROM, and
      whether the bootloader is already unlocked.
- [ ] If still on stock/locked, back up TA partition/DRM keys before unlocking.
- [ ] Confirm whether the unit has usable mainline entry (fastboot / RCM /
      bootloader unlock) and establish a debug channel.
- [ ] Decide ARMv7 desktop target: Plasma Mobile is heavy for 2 GB / 2014 SoC;
      consider a lighter shell (Phosh/Sway/Sxmo-style) for first boot.
- [ ] Audit `afterparty/` and package recipes for armv7h support; add profile
      and builder/toolchain path before any image attempt.

## Safety notes

- Unlocking/flashing can wipe userdata and Sony TA/DRM keys; see
  `docs/FLASHING.md` and `../docs/SAFETY.md`.
- Do not flash another device's firmware/modem; use this phone's own stock
  partitions for modem/Wi-Fi/ADSP blobs.
