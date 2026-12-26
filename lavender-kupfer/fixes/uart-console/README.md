# UART debug console

## Problem

The phone had no reliable user-visible debug path while bringing up Linux; USB
enumeration was not available/configured.

## Fix

- Add `console=tty0 console=ttyMSM0,115200n8` to the device kernel cmdline in
  the lavender device package (`deviceinfo_kernel_cmdline`), alongside
  `msm.prefer_mdp5=false`.
- Keep the login credentials/profile from `kupferbootstrap.toml` (`shipa`,
  default password `1`).
- Add reusable helpers:
  - `scripts/uart_login.py` — log in, run a command, print output, log out.
  - `scripts/uart_cmd.py` — send a raw line/watch output without logging in.
- Enable the kernel console in the boot image; tested on `/dev/ttyUSB0`
  115200 8N1.

## Verification

Verified over UART: boot logs captured, shell login works, camera probe/capture
and `dmesg` tests were all run via `scripts/uart_login.py`.

Example:

```sh
sudo python3 scripts/uart_login.py /dev/ttyUSB0 'uname -a; cam -l' 10
```

## Caveats

- You may need root or membership in the serial device group to access
  `/dev/ttyUSB0`.
- Override `UART_USER`/`UART_PASSWORD` if the project profile password changes.
- UART is still the most reliable debug channel; do not disable the console
  when debugging new hardware.
