#!/usr/bin/env python3
"""Send a raw line to the UART console and print received output (no login).

Usage: uart_cmd.py [port] <command> [seconds]
Useful for watching boot logs or sending input to an already logged-in shell.
"""
import sys
import time

try:
    import serial
except ImportError:
    print("pyserial is required (python-serial / pip install pyserial)", file=sys.stderr)
    raise SystemExit(2)

port = sys.argv[1] if len(sys.argv) > 1 and sys.argv[1].startswith("/") else "/dev/ttyUSB0"
args = sys.argv[2:] if len(sys.argv) > 1 and sys.argv[1].startswith("/") else sys.argv[1:]
cmd = args[0] if args else ""
wait = float(args[1]) if len(args) > 1 else 2.0
ser = serial.Serial(port, 115200, timeout=0.2)
try:
    ser.write(b"\n")
    time.sleep(0.2)
    ser.write(cmd.encode() + b"\n")
    end = time.time() + wait
    buf = b""
    while time.time() < end:
        data = ser.read(4096)
        if data:
            buf += data
            end = max(end, min(time.time() + 0.8, time.time() + wait))
    sys.stdout.buffer.write(buf)
finally:
    ser.close()
