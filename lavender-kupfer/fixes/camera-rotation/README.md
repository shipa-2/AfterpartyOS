# Camera rotation (upright preview/stills)

## Problem

Both rear and front camera images were 180° rotated in the camera app after the
initial camera bring-up.

## Fix

Adjusted the sensor mounting rotation in the lavender DTS patch
`pkgbuilds/linux/sdm660/0005-dts-lavender-cameras.patch`:

- main S5KGM1: `rotation = <270>;`
- front OV13855: `rotation = <90>;`

Plasma Camera reads libcamera's `properties::Rotation` and converts it to its
own software rotation (`90 -> 270`, `270 -> 90`), so swapping these two values
changes the rendered result by 180° for both cameras.

## Verification

The rebuilt boot image was flashed and the live DTB was read back from the
phone:

```text
/proc/device-tree/soc@0/cci@ca0c000/i2c-bus@1/camera@10/rotation = 270  (rear)
/proc/device-tree/soc@0/cci@ca0c000/i2c-bus@1/camera@36/rotation = 90   (front)
```

Final check is human visual confirmation in Plasma Camera (preview and saved
photo upright for both cameras). Track status in `../../PLAN.md` and
`../../docs/HARDWARE.md`.

## Caveats

- The DTS rotation value is the libcamera mounting rotation convention, not a
  raw flip; do not compensate twice in the app.
- If another camera app ignores `properties::Rotation`, it may need its own
  orientation handling.
