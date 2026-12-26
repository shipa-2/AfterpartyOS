# Fixes

Per-fix documentation lives in one subdirectory per fix. Each fix README
explains the problem, the files that implement it, how it was verified on
hardware and any remaining caveats. General port documentation stays in
`../docs/`.

| Fix | Area | Status |
| --- | --- | --- |
| [`gpu-zap-firmware/`](gpu-zap-firmware/README.md) | Adreno GPU bring-up | verified |
| [`uart-console/`](uart-console/README.md) | Debug console/cmdline | verified |
| [`raw-only-sparse-userdata/`](raw-only-sparse-userdata/README.md) | Flashing/userdata | verified |
| [`camera-kernel-bringup/`](camera-kernel-bringup/README.md) | Kernel/CAMSS/DTS | verified probe + capture |
| [`camera-rotation/`](camera-rotation/README.md) | Camera orientation | flashed + DTB values confirmed; visual UI check pending |
| [`camera-userspace-libcamera/`](camera-userspace-libcamera/README.md) | libcamera/tuning | capture verified; helper warnings open |
| [`camera-dma-heap/`](camera-dma-heap/README.md) | DMA-buf permissions | verified |
| [`camera-preview-binned/`](camera-preview-binned/README.md) | Plasma Camera preview/stills | built/installed/flashed; UI confirmation pending |
| [`plasma-mobile-packages/`](plasma-mobile-packages/README.md) | Plasma Mobile package set | verified boot/UI |
| [`flashlight/`](flashlight/README.md) | PM660L rear flash/torch LED | flashed; `white:flash` sysfs on/off verified, visual check pending |

General docs: [`../docs/README.md`](../docs/README.md).
