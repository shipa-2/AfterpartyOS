# Plasma Camera binned preview + full-resolution stills

## Problem

Plasma Camera asks libcamera for the default `Viewfinder` configuration, which
picks the largest sensor mode (rear 4000×3000, front 4224×3136). The libcamera
software ISP must debayer those 12–13 MP frames on the GPU, yielding very low
preview frame rate (~8 fps in testing).

## Fix

Local package `pkgbuilds/plasma_mobile/plasma-camera/` pins upstream commit
`ae9690c5170c6118208dba5636b831755f49f0b2` and applies
`0001-plasmacamera-use-binned-preview-and-full-res-stills.patch`:

- For preview, when the default stream is larger than 1080p, request half its
  size. libcamera's simple pipeline then selects the sensor's 2×2 binned mode
  (rear 2000×1500, front 2112×1568, ~3 MP) — 4× fewer pixels to debayer.
- On photo capture, temporarily stop preview, reconfigure at full sensor
  resolution, capture the still frames, then switch back to binned preview.
- `processRequestData()` now reports whether a frame was actually processed so
  stale queued callbacks from a previous configuration are ignored during the
  switch.

Relevant files:

- `pkgbuilds/plasma_mobile/plasma-camera/PKGBUILD`
- `pkgbuilds/plasma_mobile/plasma-camera/0001-plasmacamera-use-binned-preview-and-full-res-stills.patch`

## Verification

Package builds, is included in the image, and was flashed on 2026-12-26
(`plasma-camera 27.03.70-1` verified installed on the phone). On-device
verification still needs to confirm:

- preview frames are smooth (binned mode selected);
- still photo capture produces full-resolution images;
- switching back to preview works after a photo;
- app logs show a reduced preview configuration (e.g. ~2000×1500 /
  2112×1568) and full-size still capture.

Update status in `../../PLAN.md` and `../../docs/HARDWARE.md` after hardware
confirmation.

## Caveats

- The sensor drivers must expose the binned mode; the current s5kgm1/ov13855
  drivers do.
- If another device has a hardware ISP, this workaround may be unnecessary.
