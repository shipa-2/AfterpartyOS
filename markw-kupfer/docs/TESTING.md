# Testing markw (no UART RX/TX)

## Build

```sh
# From hub root
./afterparty/scripts/ci-build.sh markw
ls -lh dist/markw/
```

Validation (inside builder image or host with makepkg):

```sh
./afterparty/scripts/validate.sh
```

## Flash

`markw` boots a plain Android boot image directly from the stock bootloader;
do **not** prepend `lk2nd`/`qhypstub` for this port. Keep the phone on USB
power while testing (the test unit battery was at 1% during bring-up).

```sh
fastboot devices -l                 # expect serial e2d5c4b27d93
fastboot flash boot dist/markw/aboot.img
fastboot flash userdata dist/markw/userdata.rawsparse.img
fastboot reboot
```

From an already booted Linux system you can also write the same plain boot
image directly to the boot partition (verify checksum first):

```sh
sudo dd if=aboot.img of=/dev/mmcblk1p21 bs=4M conv=fsync
sync
```

## Install vendor GPU zap firmware (not committed to git)

The firmware files live on the phone's stock `cust` partition
(`LABEL=vendor`, `PARTLABEL=cust`):

```sh
sudo mkdir -p /mnt/cust /lib/firmware/qcom/msm8953/xiaomi/markw
sudo mount -o ro /dev/disk/by-partlabel/cust /mnt/cust
sudo cp /mnt/cust/firmware/a506_zap.* /lib/firmware/qcom/msm8953/xiaomi/markw/
sync
# files: a506_zap.mdt, a506_zap.b00, a506_zap.b01, a506_zap.b02
```

Without them the kernel logs `Unable to load .../a506_zap.mdt` and Plasma
falls back to software rendering; display still works.

## USB networking / SSH

```sh
# Host
sudo ip link set enp2s0f0u3 up
sudo ip addr flush dev enp2s0f0u3
sudo ip addr add 172.16.42.2/24 dev enp2s0f0u3
ssh shipa@172.16.42.1
```

## Verify display, touch, GPU

```sh
# Display panel and mode
readlink /sys/bus/mipi-dsi/devices/1a94000.dsi.0/driver   # panel-r63350
cat /sys/class/drm/card0-DSI-1/status /sys/class/drm/card0-DSI-1/enabled
cat /sys/class/drm/card0-DSI-1/modes                       # 1080x1920

# Touch
cat /sys/bus/i2c/devices/2-0038/name                       # edt-ft5336
readlink /sys/bus/i2c/devices/2-0038/driver                # edt_ft5x06
grep -A6 'ft5x06' /proc/bus/input/devices                  # generic ft5x06 (51), event1

# GPU
ls -l /dev/dri                                             # card0 + renderD128
dmesg | grep -iE 'zap|adreno|msm_dpu|drm' | tail -30
```

## Flashlight sysfs test

```sh
lsmod | grep pmi8950
ls /sys/class/leds/                                       # expected white:flash after patch 0005
# Current local test image before rebuilding with 0005 exposes it as white:torch:
LED=/sys/class/leds/white:flash   # or /sys/class/leds/white:torch
cat "$LED/max_brightness"         # 4
echo "4 4" | sudo tee "$LED/multi_intensity"
echo 4 | sudo tee "$LED/brightness"
sleep 2
echo 0 | sudo tee "$LED/brightness"
```

Ask the user to confirm the physical LED lit during the on period, and check
the Plasma torch tile once the LED name is `white:flash`.

## Collect logs without UART

```sh
dmesg > /tmp/dmesg.txt
journalctl -b > /tmp/journal.txt
cat /tmp/dmesg.txt /tmp/journal.txt
```
