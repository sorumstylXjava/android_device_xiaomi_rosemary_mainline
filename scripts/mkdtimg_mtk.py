#!/usr/bin/env python3
"""Wrap a raw FDT blob in a MediaTek dt_table image (magic 0x1eabb7d7).

rosemary's boot.img carries a dt_table with one entry; AOSP only cats the
prebuilt .dtb file, so the wrap must happen before it is copied into the
boot image.
"""
import struct
import sys

DT_TABLE_MAGIC = 0xD7B7AB1E
HEADER_SIZE = 0x20
ENTRY_SIZE = 0x20
ENTRIES_OFFSET = 0x20
DT_OFFSET = HEADER_SIZE + ENTRY_SIZE


def main() -> None:
    if len(sys.argv) != 3:
        raise SystemExit(f"usage: {sys.argv[0]} <input.dtb> <output.img>")
    raw = open(sys.argv[1], "rb").read()
    if raw[:4] != b"\xd0\x0d\xfe\xed":
        raise SystemExit(f"{sys.argv[1]} is not a raw FDT blob")
    # MediaTek dt_table fields are big-endian (verified against stock rosemary dtbo/boot DTB).
    header = struct.pack(
        ">8I",
        DT_TABLE_MAGIC,
        DT_OFFSET + len(raw),  # total_size
        HEADER_SIZE,
        ENTRY_SIZE,
        1,  # dt_entry_count
        ENTRIES_OFFSET,
        0x800,  # page_size (matches stock)
        0,  # version
    )
    entry = struct.pack(
        ">8I",
        len(raw),
        DT_OFFSET,
        0,  # id
        0,  # rev
        0, 0, 0, 0,  # custom
    )
    with open(sys.argv[2], "wb") as out:
        out.write(header + entry + raw)
    print(f"wrote {sys.argv[2]}: {DT_OFFSET + len(raw)} bytes (FDT {len(raw)})")


if __name__ == "__main__":
    main()
