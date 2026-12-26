# AGENTS.md — markw AfterpartyOS/Kupfer port

Read the hub [`../AGENTS.md`](../AGENTS.md), [`../afterparty/AGENTS.md`](../afterparty/AGENTS.md),
[`README.md`](README.md) and [`PLAN.md`](PLAN.md) first.

Rules:

1. **Hardware evidence only.** Mark hardware as working only after testing on
   the real Redmi 4 Prime; record exact commands/logs in `PLAN.md` and
   `docs/HARDWARE.md`.
2. **No UART RX/TX is available on this unit.** Never block the port on serial
   console logs. Use fastboot, USB networking/SSH, or on-device files/logs.
3. **Vendor firmware stays out of git.** `firmware-msm8953-xiaomi-markw` is a
   placeholder; copy `a506_zap.mdt` / `a506_zap.b02` from the user's own phone
   when building a production image.
4. **Build through `afterparty/`.** Do not duplicate package recipes here; make
   changes in `afterparty/pkgbuilds` and keep the port docs in sync.
5. **Flashlight fix is tracked.** See `fixes/flashlight-pmi8950/README.md`;
   preserve upstream GPL/SPDX headers and attribution in patches.
6. **Safety.** Never flash an unverified image. Follow `../docs/SAFETY.md` and
   record exact image hashes before fastboot flashing.
