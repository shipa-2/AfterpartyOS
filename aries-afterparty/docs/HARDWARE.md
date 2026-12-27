# `aries` hardware status (AfterpartyOS / ARMv7)

Standalone AfterpartyOS evidence table for Sony Xperia Z3 Compact (`aries`,
D5803/D5833, MSM8974Pro). No hardware validation yet.

| Feature | Status | Evidence / notes |
| --- | --- | --- |
| Boot to Linux / desktop | Unverified | no ARMv7 image built yet |
| Display / backlight | Unverified | 720p panel; mainline aries DTS exists |
| Touch | Unverified | Synaptics touchscreen in DTS |
| GPU acceleration | Unverified | Adreno 330 / freedreno |
| USB networking / SSH | Unverified | establish debug channel first |
| UART console | Unverified | check test pads/access on unit |
| Flashing | Unverified | verify unlock/partitions/backups before writing |
| Wi-Fi / Bluetooth | Unverified | use phone's own firmware partitions |
| Modem / calls / SMS / data | Unverified | different infra from lavender/markw |
| GPS | Unverified | test after boot |
| Audio | Unverified | test after boot |
| Cameras | Unverified | test after boot |
| Flashlight | Unverified | test after boot |
| Charging / battery | Unverified | check battery health/charging first |
| Suspend | Unverified | test after boot |
