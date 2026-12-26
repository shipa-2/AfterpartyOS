# Hardware and flashing safety

These rules apply to every port in the hub. Each port's `docs/FLASHING.md` has
the exact verified commands for that device.

## Before flashing

- Confirm the exact device codename, panel/hardware variant and bootloader
  state (`fastboot getvar all`, slot, unlock status).
- Read the port's flashing guide end-to-end. Never guess partition names or
  offsets.
- Verify image files and checksums. Do not flash a boot image built for another
  variant/panel unless the port documents it as safe.
- Back up anything important; flashing `userdata` normally wipes the device.
- Keep a debug channel ready (UART, USB serial, etc.).

## Sparse images and bootloaders

Some bootloaders mishandle specific sparse image chunk types. For lavender,
Android sparse `FILL`/`DONT_CARE` chunks corrupt ext4 metadata; only
RAW-only sparse images generated and verified by the port's scripts are safe.
Never generalize another device's sparse rule without testing: follow that
port's documented procedure.

## Boot/AVB/dm-verity

- Follow the port's vbmeta/AVB instructions (for example flashing a
  verification-disabled vbmeta image with `avbtool --flags 2`).
- Do not flash bootloader/firmware partitions (`aboot`, `xbl`, modem, etc.)
  unless the port explicitly documents a recovery path and the task requires it.
- If `fastboot reboot` misbehaves, power-cycle or retry as documented instead
  of repeatedly flashing.

## Evidence and claims

- A package compiling or a kernel driver probing is not proof that a feature
  works for a user. Save logs/command output and note what was checked.
- Hardware-only behavior (touch, panel orientation, camera preview smoothness,
  audio routing, modem calls) needs on-device confirmation; if it has not been
  tested, mark it as unverified in `PLAN.md`/`docs/HARDWARE.md`.
- When a hardware test fails, capture the failing log and update the open issues
  instead of hiding or working around it without documentation.

## AI-agent behavior

- Ask for or wait on human confirmation for physical actions that cannot be
  verified from logs (e.g. display/camera appearance), or state clearly what
  remains for the user to check.
- Prefer non-destructive inspection first (`dmesg`, `ls`, `cam -l`, UART logs)
  before changing persistent state.
- Keep changes minimal and reversible; document every workaround that depends
  on a specific bootloader or firmware version.
