#!/usr/bin/env python3
"""Create a reduced-memory variant of a flattened device tree.

Usage: mk-1g-dtb.py <src.dtb> <dst.dtb> [size-in-bytes e.g. 0x40000000]

Only the size cell of every single-range /memory node is rewritten, so the
blob keeps its original structure, phandles and string table.  Returns 0 when
a variant was written, 1 when the tree already fits (or cannot be patched).
"""
import struct
import sys

FDT_MAGIC = 0xD00DFEED
FDT_BEGIN_NODE, FDT_END_NODE, FDT_PROP, FDT_END, FDT_NOP = 1, 2, 3, 9, 4


def be32(buf, off):
    return struct.unpack_from(">I", buf, off)[0]


def main():
    if len(sys.argv) < 3:
        print(__doc__)
        return 2
    src, dst = sys.argv[1], sys.argv[2]
    limit = int(sys.argv[3], 0) if len(sys.argv) > 3 else 0x40000000

    data = bytearray(open(src, "rb").read())
    if be32(data, 0) != FDT_MAGIC:
        print("not a device tree: %s" % src)
        return 1

    pos = be32(data, 8)          # off_dt_struct
    depth, in_mem, patched = 0, False, False
    while pos + 4 <= len(data):
        tok = be32(data, pos)
        pos += 4
        if tok == FDT_BEGIN_NODE:
            end = data.index(b"\x00", pos)
            name = data[pos:end].decode("ascii", "replace")
            pos = (end + 4) & ~3
            depth += 1
            in_mem = name == "memory" or name.startswith("memory@")
        elif tok == FDT_END_NODE:
            depth -= 1
            if depth <= 1:
                in_mem = False
        elif tok == FDT_PROP:
            length = be32(data, pos)
            pos += 8                       # skip len + nameoff
            val = pos
            pos = (pos + length + 3) & ~3
            if in_mem and length == 8:     # 2 address cells + 2 size cells, one range
                if be32(data, val + 4) > limit:
                    struct.pack_into(">I", data, val + 4, limit)
                    patched = True
        elif tok in (FDT_END, FDT_NOP):
            if tok == FDT_END:
                break

    if not patched:
        return 1
    open(dst, "wb").write(data)
    print("%s -> %s (memory limited to 0x%x)" % (src, dst, limit))
    return 0


if __name__ == "__main__":
    sys.exit(main())
