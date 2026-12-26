# Testing and debugging

## Host-side checks

```sh
# Offline package validation, local checksums and deviceinfo variant dry-run
./scripts/validate.sh

# Also verify all remote sources with makepkg --verifysource
./scripts/validate.sh --online
```

The validation script intentionally checks the local portable project files.
After changing a package, bump its `pkgrel`, update any `sha256sums` and re-run
validation before building.

Useful manual checks:

```sh
# Sparse image safety
python3 scripts/make_sparse.py FULL.img /tmp/userdata.rawsparse.img
python3 scripts/check_sparse.py FULL.img /tmp/userdata.rawsparse.img

# Raw disk image partition layout (root required for loop devices)
fdisk -l .cache/images/*-full.img
```

## Building packages

```sh
# Build changed packages (use scripts/kbs.sh from anywhere)
./scripts/kbs.sh packages build \
    linux/sdm660 \
    device/device-sdm660-common \
    device/device-sdm660-xiaomi-lavender \
    plasma_mobile/plasma-camera

# Rebuild the full default image
./scripts/kbs.sh image build
```

Before rebuilding the kernel, delete the package workspace so patches apply to
a clean source tree:

```sh
rm -rf pkgbuilds/linux/sdm660/src pkgbuilds/linux/sdm660/pkg
```

Logs of previous hardware tests are not committed; save important command
output into `PLAN.md` or the relevant `docs/` page when it changes a status.

## UART access

The verified debug path is a UART adapter on `/dev/ttyUSB0`, 115200 8N1. The
account comes from `kupferbootstrap.toml` (`shipa` / `1` by default; override
with `UART_USER` / `UART_PASSWORD` if you change it).

```sh
# Run a command and wait for it to finish
sudo python3 scripts/uart_login.py /dev/ttyUSB0 \
    'uname -a; cat /etc/os-release' 10

# Send a raw line / watch output (e.g. boot log)
sudo python3 scripts/uart_cmd.py /dev/ttyUSB0 'dmesg | tail' 3
```

The login helper exits the shell after each command so the next invocation
gets a fresh login prompt.

If several login failures occur, `pam_faillock` temporarily locks the account
and even the correct password (`1`) is rejected by getty, ssh password auth and
sudo. Clear the lock without root with:

```sh
truncate -s 0 /run/faillock/shipa
```

Or wait for the lock timeout / reboot. SSH key auth is unaffected by faillock.

## Camera tests

Run on the phone over UART or a local shell:

```sh
# List libcamera cameras; expect front at camera@36 and rear at camera@10
cam -l

# Capture one still from each camera (adjust index from cam -l output)
timeout 15 cam -c 1 --capture=1 --file=/tmp/front#.ppm
timeout 15 cam -c 2 --capture=1 --file=/tmp/back#.ppm
file /tmp/front*.ppm /tmp/back*.ppm

# DMA heaps and permissions
ls -l /dev/dma_heap/
# /dev/dma_heap/system should be root:video 0660; CMA heaps root-only

# Kernel camera log
dmesg | grep -iE 'camss|s5kgm1|ov13855|csi|cci' | tail -40
```

`cam -c 1 --capture=N --file=/tmp/fps#.ppm` with timing is a quick way to check
raw libcamera capture throughput, but Plasma Camera preview also depends on UI
compositing. Check the app's debug log for the selected stream size:

```sh
journalctl --user -b --no-pager | grep -iE 'plasma-camera|Viewfinder|preview|libcamera'
```

Expected with the local patch: reduced preview configuration around
`2000x1500` (rear) or `2112x1568` (front), and a full-size capture while a
still image is being taken.

## Hardware test checklist

- [ ] Phone boots to Plasma Mobile; panel and touch work.
- [ ] GPU acceleration active (zap shader loaded, no slow software fallback).
- [ ] UART login works and boot log is free of fatal errors.
- [ ] `cam -l` finds both cameras.
- [ ] Still capture works for front and rear; frames contain scene content.
- [ ] Plasma Camera preview is smooth and upright.
- [ ] Userdata flashing produces no ext4 corruption/salvage messages.
- [ ] Record results in `PLAN.md` / `docs/HARDWARE.md`.
