# markw hardware status (AfterpartyOS / Kupfer)

Standalone AfterpartyOS feature table for the Xiaomi Redmi 4 Prime (`markw`,
MSM8953). No UART RX/TX is wired on the test unit, so every entry requires
fastboot/USB/SSH or on-device evidence.

| Feature | Status | Evidence / notes |
| --- | --- | --- |
| Boot to Plasma Mobile | Built, Unverified | `linux-msm8953 7.1.3-1` + `msm8953-xiaomi-markw.dtb` cross-built; local full image + lk2nd `aboot.bin` built; hardware test pending |
| Display | Unverified | 1080x1920 panel; markw DTB built |
| Touch | Unverified | touch node/status needs on-device validation |
| GPU acceleration | Unverified | Adreno 506; vendor `a506_zap.mdt` / `a506_zap.b02` required from phone firmware |
| USB networking / SSH | Unverified | planned debug channel (no UART) |
| UART console | Unavailable | no RX/TX wired |
| Flashing | Unverified | test image and checksums before fastboot |
| Wi-Fi / Bluetooth | Unverified | combo drivers enabled in kernel config |
| Modem / calls / SMS / data | Unverified | test after boot |
| GPS | Unverified | test after boot |
| Audio | Unverified | AW8738 speaker amp + WCD codec in config; userspace UCM not ported |
| Cameras | Unverified | S5K3L8 rear / OV5670 front drivers in config; userspace not tested |
| Flashlight | Built, Unverified | PMI8950 dual-channel torch driver and `white:flash` DTB node in kernel package; hardware test pending |
| Charging / battery | Unverified | PMI8950 SMBCHG / fuel gauge drivers in config |
| Suspend | Unverified | test after boot |

See [`../../docs/DEVICE_FEATURES.md`](../../docs/DEVICE_FEATURES.md) for the
all-device matrix and [`../../afterparty/PLAN.md`](../../afterparty/PLAN.md)
for build/CI checkpoints.
