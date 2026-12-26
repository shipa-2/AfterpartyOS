#!/usr/bin/env python3
"""Convert a raw disk image to an Android sparse image using RAW chunks only.

This avoids CHUNK_TYPE_FILL / CHUNK_TYPE_DONT_CARE because the Xiaomi Redmi
Note 7 (lavender) bootloader does not apply fill chunks correctly when flashing
userdata. All bytes (including zeros) are sent as RAW chunks, chunked well below
the bootloader's max-download-size.
"""
import struct, sys, os

src, dst = sys.argv[1], sys.argv[2]
BLK = 4096
MAX_RAW_BYTES = 32 * 1024 * 1024  # 32 MiB per RAW chunk
MAX_RAW_BLKS = MAX_RAW_BYTES // BLK

total_size = os.path.getsize(src)
assert total_size % BLK == 0, "image size must be block aligned"
total_blks = total_size // BLK

header_fmt = "<IHHHHIIII"
chunk_fmt = "<HHII"
MAGIC = 0xED26FF3A
TYPE_RAW = 0xCAC1

chunk_count = 0

with open(src, "rb") as f, open(dst, "wb") as out:
    out.write(b"\x00" * 28)
    remaining = total_blks
    while remaining:
        cblks = min(remaining, MAX_RAW_BLKS)
        data = f.read(cblks * BLK)
        assert len(data) == cblks * BLK
        out.write(struct.pack(chunk_fmt, TYPE_RAW, 0, cblks, 12 + len(data)))
        out.write(data)
        chunk_count += 1
        remaining -= cblks
    end = out.tell()
    out.seek(0)
    out.write(struct.pack(header_fmt, MAGIC, 1, 0, 28, 12, BLK, total_blks, chunk_count, 0))
    out.seek(end)

print(f"wrote {dst}: total_blks={total_blks} chunks={chunk_count} size={end}")
