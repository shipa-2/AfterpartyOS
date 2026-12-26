# Flashing guide (Xiaomi Redmi Note 7 / `lavender`)

This procedure is for the **Shenchao** default profile, but the same partition
rules apply to BOE and Tianma variants. It was validated on hardware.

> **Warning:** flashing `userdata` erases Android data and installs the Kupfer
> image. Verify the device, image path and checksums before running fastboot.
> Never flash a bootloader (`aboot`/`xbl`), modem or other low-level partition
> unless you have a known-good recovery path.

## Files produced by the image build

For the default profile the image build writes:

```text
.cache/images/sdm660-xiaomi-lavender-shenchao-plasma-mobile-boot.img
.cache/images/sdm660-xiaomi-lavender-shenchao-plasma-mobile-root.img
.cache/images/sdm660-xiaomi-lavender-shenchao-plasma-mobile-full.img
.cache/images/sdm660-xiaomi-lavender-shenchao-plasma-mobile-full.sparse.img
```

The boot image uses an Android boot header v0 with the Shenchao DTB appended.
The full image is the disk image that goes to `userdata`.

## Prepare the RAW-only sparse userdata image

This bootloader does **not** correctly apply Android sparse `FILL` or
`DONT_CARE` chunks on `userdata`; ext4 metadata ends up corrupted. Always
generate the sparse image with `scripts/make_sparse.py`, which emits only RAW
chunks, and verify it reconstructs byte-for-byte to `full.img`:

```sh
FULL=.cache/images/sdm660-xiaomi-lavender-shenchao-plasma-mobile-full.img
SPARSE=/tmp/opencode/lavender-userdata.rawsparse.img

python3 scripts/make_sparse.py "$FULL" "$SPARSE"
python3 scripts/check_sparse.py "$FULL" "$SPARSE"
```

`check_sparse.py` rejects `FILL`/`DONT_CARE` chunks, checks the reconstructed
size and compares the reconstructed SHA-256 with `full.img`. Do not flash if it
fails.

## Flash

1. Put the phone into fastboot (power + volume down, or `adb reboot
   bootloader` from an existing Android install) and confirm it is visible:

   ```sh
   fastboot devices -l
   fastboot getvar current-slot
   ```

2. Zero/erase `dtbo` for the initial flash (`dtbo` can conflict with the custom
   kernel/DTB setup):

   ```sh
   fastboot erase dtbo
   ```

3. Flash a verification-disabled `vbmeta` image. Kupfer does not flash vbmeta
   automatically. Use `avbtool` from the host Android tools:

   ```sh
   avbtool make_vbmeta_image --flags 2 --padding_size 4096 \
       --output /tmp/opencode/lavender-vbmeta.img
   fastboot flash vbmeta /tmp/opencode/lavender-vbmeta.img
   ```

4. Extract and flash the Android boot image (`aboot.img`) from the Kupfer boot
   partition image. The `.cache/images/...-boot.img` file is a **500 MB ext2
   partition image** containing `/boot/Image.gz`, `/boot/dtbs`,
   `/boot/initramfs-linux.img` and the generated `/aboot.img`; flashing that
   ext2 image directly to the 64 MB `boot` partition fails with
   `Volume Full`.

   ```sh
   BOOTPART=.cache/images/sdm660-xiaomi-lavender-shenchao-plasma-mobile-boot.img
   ABOOT=/tmp/opencode/lavender-aboot.img
   rm -f "$ABOOT"
   debugfs -R "dump /aboot.img $ABOOT" "$BOOTPART"
   file "$ABOOT"   # expect "Android bootimg ..."
   fastboot flash boot "$ABOOT"
   ```

   Keep the extracted file as `lavender-aboot.img` (about 29 MB) when flashing.

5. Flash the verified RAW-only sparse image to `userdata`:

   ```sh
   fastboot flash userdata /tmp/opencode/lavender-userdata.rawsparse.img
   ```

   This is the slow step (roughly 3–4 minutes on the tested phone). Do not
   unplug the cable or interrupt fastboot.

6. Reboot the phone (power-cycle if needed). On this bootloader `fastboot
   reboot` is unreliable and may stay in fastboot, power off, or spam
   `Handling Cmd: reboot`. It is fine to unplug and hold power to reboot.

## Verify after boot

If UART is connected, watch the boot log and log in:

```sh
python3 scripts/uart_login.py /dev/ttyUSB0 'uname -a; cat /etc/os-release'
```

Useful checks:

```sh
# No ext4 salvage/corruption messages in the boot log
# Check nested Kupfer partitions were found
lsblk
mount | grep kupfer

# Camera stack
cam -l
ls -l /dev/media0 /dev/video* /dev/dma_heap/*
cat /usr/share/libcamera/ipa/simple/s5kgm1.yaml
```

If the phone does not boot, capture the UART log before retrying. Re-check that
`vbmeta` was flashed with verification disabled and that the boot image matches
the panel variant (`shenchao` by default).

## Updating only the boot image or only userdata

- Kernel/DTB/firmware-in-initramfs changes only need the new `boot.img` flashed
  to `boot` (after rebuilding the image).
- Rootfs/userspace package changes need a new `userdata` RAW-only sparse image.
- Camera kernel and userspace changes are normally paired: flash both the new
  boot image and the new userdata image, as done for the camera bring-up.

## Safety notes

- Do not use `fastboot -S 100M flash userdata raw.img` as a substitute for the
  RAW-only sparse image on this bootloader; it has corrupted ext4 metadata in
  testing.
- Never reuse an old sparse image with a new `full.img`; always regenerate and
  verify the hash.
- Keep a UART adapter connected for hardware debugging when possible.
  `/dev/ttyUSB0` at 115200 8N1 is the verified debug path.
