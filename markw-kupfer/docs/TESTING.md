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

## Check fastboot connection

```sh
fastboot devices -l
fastboot getvar product
fastboot getvar partition-size:userdata
```

## Flashlight sysfs test (once booted and kernel package is installed)

```sh
# Confirm module + LED
lsmod | grep pmi8950
ls -l /sys/class/leds/white:flash
# Torch on (example 4 levels/cool+warm; verify driver ABI first)
echo 4 4 > /sys/class/leds/white:flash/multi_intensity
echo 1 > /sys/class/leds/white:flash/brightness
echo 0 > /sys/class/leds/white:flash/brightness
```

## Collect logs without UART

```sh
dmesg > /tmp/dmesg.txt
journalctl -b > /tmp/journal.txt
cat /tmp/dmesg.txt /tmp/journal.txt
```
