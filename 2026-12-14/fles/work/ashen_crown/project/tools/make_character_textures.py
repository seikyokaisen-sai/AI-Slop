"""Generate small, original fabric tiles for named Vesper Strand residents."""
from __future__ import annotations

import struct
import zlib
from pathlib import Path

OUT = Path(__file__).resolve().parents[1] / "textures"
SIZE = 96


def chunk(kind: bytes, data: bytes) -> bytes:
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data) & 0xFFFFFFFF)


def make_tile(name: str, base: tuple[int, int, int], warp: tuple[int, int, int], weft: tuple[int, int, int], accent: tuple[int, int, int], phase: int) -> None:
    rows = bytearray()
    for y in range(SIZE):
        rows.append(0)
        for x in range(SIZE):
            grain = ((x * 19 + y * 31 + (x * y) % 17 + phase) % 9) - 4
            color = list(base)
            if (x + y * 2 + phase) % 16 < 3:
                color = list(warp)
            if (y + x * 2 + phase // 2) % 18 < 2:
                color = list(weft)
            if (x + y + phase) % 32 in (0, 1) and (x - y + phase) % 24 < 4:
                color = list(accent)
            rows.extend(max(0, min(255, channel + grain)) for channel in color)
            rows.append(255)
    raw = bytes(rows)
    png = bytearray(b"\x89PNG\r\n\x1a\n")
    png += chunk(b"IHDR", struct.pack(">IIBBBBB", SIZE, SIZE, 8, 6, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(raw, 9))
    png += chunk(b"IEND", b"")
    (OUT / name).write_bytes(png)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    make_tile("ilyra_saltglass_weave.png", (34, 58, 57), (49, 80, 78), (68, 96, 89), (131, 166, 151), 13)
    make_tile("noll_boatwright_wool.png", (54, 43, 34), (75, 53, 39), (94, 67, 47), (167, 112, 65), 29)
    make_tile("sella_springkeeper_linen.png", (67, 71, 52), (91, 91, 61), (113, 104, 68), (181, 152, 93), 47)


if __name__ == "__main__":
    main()
