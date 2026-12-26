#!/usr/bin/env python3
"""Validate a RAW-only Android sparse image against a raw disk image.

Usage: check_sparse.py <full.img> <sparse.img>

Fails if the sparse image contains FILL/DONT_CARE/CRC chunks (which this
phone's bootloader mishandles), or if its size/SHA-256 does not match full.img.
"""
import hashlib
import os
import struct
import sys

SPARSE_HEADER = struct.Struct("<IHHHHIIII")
CHUNK_HEADER = struct.Struct("<HHII")
MAGIC = 0xED26FF3A
TYPE_RAW = 0xCAC1
CHUNK_NAMES = {
    0xCAC1: "RAW",
    0xCAC2: "FILL",
    0xCAC3: "DONT_CARE",
    0xCAC4: "CRC32",
}


def fail(message: str) -> None:
    print(f"FAIL: {message}", file=sys.stderr)
    raise SystemExit(1)


if len(sys.argv) != 3:
    print(f"usage: {sys.argv[0]} <full.img> <sparse.img>", file=sys.stderr)
    raise SystemExit(2)

raw_path, sparse_path = sys.argv[1], sys.argv[2]
raw_size = os.path.getsize(raw_path)
raw_hash = hashlib.sha256()
with open(raw_path, "rb") as f:
    for block in iter(lambda: f.read(1024 * 1024), b""):
        raw_hash.update(block)

out_hash = hashlib.sha256()
out_size = 0
chunk_count = 0

with open(sparse_path, "rb") as f:
    header = f.read(SPARSE_HEADER.size)
    if len(header) != SPARSE_HEADER.size:
        fail("truncated sparse header")
    magic, major, minor, file_hdr_sz, chunk_hdr_sz, blk_sz, total_blks, total_chunks, _ = (
        SPARSE_HEADER.unpack(header)
    )
    if magic != MAGIC:
        fail(f"bad sparse magic 0x{magic:08x}")
    if major != 1 or minor != 0:
        fail(f"unsupported sparse version {major}.{minor}")
    if file_hdr_sz != SPARSE_HEADER.size or chunk_hdr_sz != CHUNK_HEADER.size:
        fail(f"unexpected header sizes file={file_hdr_sz} chunk={chunk_hdr_sz}")
    f.seek(file_hdr_sz)

    for index in range(total_chunks):
        chunk = f.read(chunk_hdr_sz)
        if len(chunk) != chunk_hdr_sz:
            fail(f"truncated chunk header at chunk {index}")
        chunk_type, _reserved, chunk_sz, total_sz = CHUNK_HEADER.unpack(chunk)
        name = CHUNK_NAMES.get(chunk_type, f"0x{chunk_type:04x}")
        if chunk_type != TYPE_RAW:
            fail(f"chunk {index} is {name}, expected RAW only")
        data_size = chunk_sz * blk_sz
        if total_sz != chunk_hdr_sz + data_size:
            fail(f"chunk {index} size mismatch: total_sz={total_sz}, expected {chunk_hdr_sz + data_size}")
        remaining = data_size
        while remaining:
            data = f.read(min(1024 * 1024, remaining))
            if not data:
                fail(f"truncated RAW data in chunk {index}")
            out_hash.update(data)
            out_size += len(data)
            remaining -= len(data)
        chunk_count += 1

    trailing = f.read(1)
    if trailing:
        fail("trailing bytes after sparse chunks")

expected_size = total_blks * blk_sz
if out_size != expected_size:
    fail(f"reconstructed size {out_size} != header size {expected_size}")
if out_size != raw_size:
    fail(f"reconstructed size {out_size} != raw image size {raw_size}")
if chunk_count != total_chunks:
    fail(f"chunk count {chunk_count} != header {total_chunks}")
if out_hash.hexdigest() != raw_hash.hexdigest():
    fail(f"sha256 mismatch: reconstructed={out_hash.hexdigest()} raw={raw_hash.hexdigest()}")

print(f"OK: {sparse_path}")
print(f"  RAW chunks: {chunk_count}")
print(f"  size: {out_size} bytes")
print(f"  sha256: {out_hash.hexdigest()}")
