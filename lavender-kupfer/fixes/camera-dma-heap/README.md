# Camera DMA-heap permissions

## Problem

libcamera's software ISP tried to allocate frames from the CMA DMA heap
(`/dev/dma_heap/reserved` / `default_cma_region`). On this device the CMA pool
is fragmented after boot, so allocation of frame buffers failed with
`cma: __cma_alloc_frozen: alloc failed ... ret: -16`.

## Fix

`pkgbuilds/device/device-sdm660-common/70-dma-heap.rules`:

- expose only `/dev/dma_heap/system` to the `video` group (`root:video 0660`);
- keep all non-system DMA heaps root-only (`0600`);
- expose `/dev/udmabuf` to `video` (`0660`).

With the CMA heaps inaccessible, libcamera falls back to the system heap
(/dev/dma_heap/system), which works for capture. Also added `video` group
membership expectations from the desktop session/user.

## Verification

Verified on the phone: after making CMA heaps root-only, both front and rear
`cam --capture` succeeded and wrote PPM frames; without it, capture failed at
DMA-buf allocation.

## Caveats

- Do not expose the CMA heaps to `video` as a workaround; that re-breaks capture
  on a fragmented pool.
- `70-dma-heap.rules` is installed by `device-sdm660-common`; rebuild the image
  after changing it.
