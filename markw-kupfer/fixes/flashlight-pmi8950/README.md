# PMI8950 flashlight/torch fix for markw

Ported into AfterpartyOS/Kupfer from the markw bring-up patches.

## Problem

Mainline MSM8953 kernels do not bring up the Xiaomi Redmi 4 Prime (markw)
PMI8950 dual-channel torch/flash block, so Plasma Mobile has no `white:flash`
LED and the rear flashlight does not light.

## Fix

Kernel package `linux/msm8953` (7.1.3-r0) includes:

1. `0001-leds-qcom-pmi8950-torch-and-dts.patch` (from
   `pmaports-pending-0001.patch`, by Kostiantyn Andriiuk, originally for
   xiaomi-vince): adds the `qcom,pmi8950-flash-led` driver under
   `drivers/leds/leds-qcom-pmi8950-torch.c`, its Kconfig/Makefile entries,
   the `pmi8950_flash_led` DTS node in `pmi8950.dtsi`, and binding docs.
2. `0002-arm64-dts-msm8953-xiaomi-markw-enable-pmi8950-flash-led.patch`:
   enables `&pmi8950_flash_led` in `msm8953-xiaomi-markw.dts` with
   `label = "white:flash"` and `qcom,torch-max-microamp = <50000>;`.
3. `extra_config`: `CONFIG_LEDS_QCOM_PMI8950_TORCH=m` (and the existing
   `CONFIG_LEDS_CLASS_MULTICOLOR=m` in the markw kernel config).

## Verification

Host cross-build verified in `linux-msm8953-7.1.3-1-aarch64.pkg.tar.xz`:

```text
boot/dtbs/qcom/msm8953-xiaomi-markw.dtb
usr/lib/modules/7.1.3-msm8953/kernel/drivers/leds/leds-qcom-pmi8950-torch.ko
```

On-device brightness/multi_intensity test is pending (no UART RX/TX on the
test unit; use USB/SSH or on-device shell).
