# RAW-only sparse userdata flashing

## Problem

The lavender bootloader mishandles Android sparse images containing `FILL`
(`0xCAC2`) or `DONT_CARE` (`0xCAC3`) chunks when flashing `userdata`. Both
`fastboot -S ... flash userdata raw.img` and sparse images with fill chunks
produced corrupted ext4 metadata and `e2fsck` salvage on boot.

## Fix

- `scripts/make_sparse.py` converts `full.img` to an Android sparse image using
  **RAW chunks only** (`0xCAC1`), all bytes including zeros sent explicitly in
  32 MiB chunks (well below bootloader limits).
- `scripts/check_sparse.py` validates that the sparse image has only RAW
  chunks, reconstructs its size/SHA-256 and compares it with `full.img`.
- Flash procedure (see ../docs/FLASHING.md):
  1. regenerate the sparse image from the current `full.img`;
  2. run `check_sparse.py` and require OK;
  3. flash boot + vbmeta + RAW-only sparse userdata.

## Verification

Verified on hardware: after switching to the RAW-only sparse image, flashing
`userdata` succeeded and the phone booted cleanly with no ext4 corruption.

Known-good full image SHA-256 during initial camera bring-up:
`207e15dbe1460e99ccda47140ba1a550a38a8a2774974cbca57493a37aafbd25`
(always verify your own rebuilt image, do not reuse hashes).

## Caveats

- Never flash a stale sparse image with a new `full.img`.
- Do not use `FILL`/`DONT_CARE` sparse or `fastboot -S` raw loops as a shortcut
  on this bootloader.
- Flashing takes several minutes; do not interrupt the cable.
