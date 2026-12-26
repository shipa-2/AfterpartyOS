# AfterpartyOS / Kupfer port — Xiaomi Redmi 4 Prime (`markw`, MSM8953)

This directory documents the **AfterpartyOS** (Kupfer-based) port to the
Xiaomi Redmi 4 Prime (`markw`, Snapdragon 625 / MSM8953). The buildable port
lives in [`../afterparty/`](../afterparty/) under the `markw` profile.

> **Hardware constraint:** this unit has **no UART RX/TX connected**, so
> bring-up must use fastboot/USB/SSH or on-device logs only. Do not assume
> serial console output is available.

## Status

| Checkpoint | Status | Evidence |
| --- | --- | --- |
| MSM8953 `7.1.3-r0` kernel + markw DTB cross-build | done (host build) | `linux-msm8953-7.1.3-1` contains `msm8953-xiaomi-markw.dtb` |
| PMI8950 torch driver in kernel package | done (host build) | `leds-qcom-pmi8950-torch.ko` in kernel package; DTS enables `pmi8950_flash_led` as `white:flash` |
| Device package `device-msm8953-xiaomi-markw` | built (host) | deviceinfo/machine-info package; hardware validation pending |
| Firmware package `firmware-msm8953-xiaomi-markw` | placeholder built | vendor GPU zap files are **not** redistributed; add from phone |
| AfterpartyOS image build | pending/first CI run | `.github/workflows/afterparty-build.yml` matrix `markw`; local image build in progress |
| Display / touch / audio / Wi-Fi / modem / GPS / camera / charger / suspend | unverified on AfterpartyOS | import/validate from [`../`](../README.md) and `markw-nura` bring-up notes |

## What was imported from `markw-nura`

- Kernel configuration from the working Nura edge kernel
  (`config-7.1.3-msm8953`, placed at `afterparty/pkgbuilds/linux/msm8953/config-msm8953.aarch64`).
- Kernel source tag `v7.1.3-r0` from `msm8953-mainline/linux`.
- PMI8950 dual-channel torch driver and PMI8950 DTS node from
  `pmaports-pending-0001.patch` (Kostiantyn Andriiuk / xiaomi-vince work).
- Markw DTS flashlight enable patch
  (`0002-arm64-dts-msm8953-xiaomi-markw-enable-pmi8950-flash-led.patch`).
- `CONFIG_LEDS_QCOM_PMI8950_TORCH=m` added via
  `afterparty/pkgbuilds/linux/msm8953/extra_config` because the Nura
  `/proc/config.gz` snapshot predates the in-tree option.

## Layout

```text
markw-kupfer/
├── README.md                         this file
├── AGENTS.md                         AI/contributor rules for this port
├── PLAN.md                           checkpoints and open hardware tests
├── docs/
│   ├── HARDWARE.md                   verified/unverified hardware matrix
│   └── TESTING.md                    build + no-uart test workflow
└── fixes/
    └── flashlight-pmi8950/README.md  PMI8950 torch fix details
```

## Build

```sh
# From hub root; no sudo needed if docker/podman is accessible
./afterparty/scripts/ci-build.sh markw

# Outputs: dist/markw/ (aboot.img, boot-partition.img, root.img.zst,
#          userdata.rawsparse.img.zst[.part-*], build-info.txt, SHA256SUMS)
```

For local/manual Kupfer commands see [`../afterparty/README.md`](../afterparty/README.md).

## Related

- [`../afterparty/`](../afterparty/) — AfterpartyOS distro build stack
- [`../afterparty/PLAN.md`](../afterparty/PLAN.md) — distro checkpoints
- [`../lavender-kupfer/`](../lavender-kupfer/) — sibling SDM660/Kupfer port
- `markw-nura` (external sibling workspace) — source of kernel config and torch patches
