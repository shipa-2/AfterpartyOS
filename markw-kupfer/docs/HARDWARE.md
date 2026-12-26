# markw hardware status (AfterpartyOS/Kupfer)

No UART RX/TX is connected on the tested Redmi 4 Prime unit, so every entry
below requires fastboot/USB/SSH or on-device evidence.

| Subsystem | Hardware | Status on AfterpartyOS | Notes |
| --- | --- | --- | --- |
| SoC | Qualcomm MSM8953 (Snapdragon 625) | Kernel cross-built | `linux-msm8953 7.1.3-1` |
| RAM / storage | 3/4 GB RAM, eMMC, microSD | Untested | deviceinfo uses `/dev/disk/by-partlabel/userdata`, `/dev/mmcblk1` for microSD; verify on phone |
| Display | 1080×1920 panel | Untested | Nura kernel source uses markw DTB; check panel/simpledrm logs via USB |
| Touch | markw touchscreen | Untested | Nura DTS snapshot has touch nodes disabled; may need port-specific bring-up |
| Flashlight | PMI8950 dual-channel flash/torch | Driver+DT built, hardware test pending | label `white:flash`; see `fixes/flashlight-pmi8950/README.md` |
| GPU | Adreno 506 | Untested | vendor `a506_zap.mdt`/`.b02` not included in placeholder firmware package |
| Wi-Fi / Bluetooth | WCN3680-class combo | Untested | Needs real device test |
| Modem / calls / SMS / data | MSM8953 modem | Untested | Follow `afterparty` and lavender modem notes where applicable |
| Audio | AW8738 speaker amp, WCD codec | Untested | Nura kernel config has AW8738; UCM not ported yet |
| Cameras | S5K3L8 rear, OV5670 front | Untested | Nura config enables drivers; userspace camera stack untested |
| Charger / battery | PMI8950 SMBCHG / fuel gauge | Untested | Nura config enables drivers |
| Suspend / buttons / sensors | various | Untested | Import from `markw-nura` after boot verification |
