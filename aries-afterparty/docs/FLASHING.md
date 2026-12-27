# Flashing `aries` — safety procedure (to be verified)

**Status: DO NOT flash yet.** This is a scaffold; no AfterpartyOS image has
been built or validated for `aries`.

Before any write:

1. Confirm exact model `D5803` or `D5833` (`fastboot getvar all` / sticker) and
   verify the bootloader unlock state.
2. If still locked/stock, back up the TA partition / DRM keys using the
   appropriate Sony method for this firmware; unlocking may wipe them.
3. Record the partition table and back up existing boot/recovery and any
   important partitions off the phone.
4. Charge the phone and verify battery health; old Z3 Compact batteries may be
   weak.
5. Never flash another device's boot/modem/TA/firmware partitions.

Once ARMv7 images exist, document exact verified commands here following
[`../../docs/SAFETY.md`](../../docs/SAFETY.md) and the port's own evidence.
