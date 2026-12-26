#!/usr/bin/env python3
"""Run a shell command on the phone over its UART console.

Usage: uart_login.py [port] <command> [wait_seconds]
Environment overrides: UART_USER (default shipa), UART_PASSWORD (default 1).

The console is normally /dev/ttyUSB0 at 115200 8N1. You may need to run this
as root or be in the serial device's group (uucp/dialout).
"""
import os
import sys
import time

try:
    import serial
except ImportError:
    print("pyserial is required (python-serial / pip install pyserial)", file=sys.stderr)
    raise SystemExit(2)

port = sys.argv[1] if len(sys.argv) > 1 and sys.argv[1].startswith("/") else "/dev/ttyUSB0"
args = sys.argv[2:] if len(sys.argv) > 1 and sys.argv[1].startswith("/") else sys.argv[1:]
if not args:
    print(__doc__.strip(), file=sys.stderr)
    raise SystemExit(2)
cmd = args[0]
wait_base = float(args[1]) if len(args) > 1 else 8.0
user = os.environ.get("UART_USER", "shipa")
password = os.environ.get("UART_PASSWORD", "1")

ser = serial.Serial(port, 115200, timeout=0.2)


def drain():
    buf = b""
    while True:
        d = ser.read(8192)
        if not d:
            break
        buf += d
    return buf


def read_until(patterns, timeout=6.0):
    buf = b""
    end = time.time() + timeout
    while time.time() < end:
        d = ser.read(4096)
        if d:
            buf += d
            if any(p in buf for p in patterns):
                break
    return buf


def send(s):
    ser.write(s.encode() + b"\r")


try:
    drain()
    send("")
    out = read_until([b"login:", b"$ ", b"# "], 3.0)
    if b"login:" in out:
        send(user)
        out = read_until([b"Password:"], 3.0)
        if b"Password:" not in out:
            print("NO PASSWORD PROMPT:", out[-500:], file=sys.stderr)
            raise SystemExit(1)
        send(password)
        out = read_until([b"$ ", b"# "], 5.0)
        if not (b"$ " in out or b"# " in out):
            print("NO SHELL PROMPT:", out[-1000:], file=sys.stderr)
            raise SystemExit(1)
    elif not (b"$ " in out or b"# " in out):
        print("NO LOGIN OR SHELL PROMPT:", out[-800:], file=sys.stderr)
        raise SystemExit(1)
    drain()
    marker = "__UART_CMD_DONE__"
    ser.write((cmd + "\necho " + marker + "\n").encode())
    buf = b""
    end = time.time() + wait_base
    while time.time() < end:
        d = ser.read(4096)
        if d:
            buf += d
            if marker.encode() in buf:
                time.sleep(0.3)
                buf += drain()
                break
    text = buf.decode(errors="replace").replace("\r\n", "\n").replace("\r", "\n")
    sys.stdout.write(text)
    # Log out cleanly so the next invocation gets a login prompt.
    send("exit")
    time.sleep(0.2)
    drain()
finally:
    ser.close()
