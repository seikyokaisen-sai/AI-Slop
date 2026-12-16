"""Create a seamless, low-frequency ash-soil tile with the Python standard library."""
from __future__ import annotations

import math
import random
import struct
import zlib
from pathlib import Path


SIZE = 512
OUTPUT = Path(__file__).resolve().parents[1] / "textures" / "valdris_ashsoil.png"


def lattice(width: int, height: int, seed: int) -> list[list[float]]:
    rng = random.Random(seed)
    return [[rng.random() for _ in range(width)] for _ in range(height)]


def smooth(value: float) -> float:
    return value * value * (3.0 - 2.0 * value)


def sample(grid: list[list[float]], x: float, y: float) -> float:
    height = len(grid)
    width = len(grid[0])
    gx = (x / SIZE) * width
    gy = (y / SIZE) * height
    ix = math.floor(gx)
    iy = math.floor(gy)
    fx = smooth(gx - ix)
    fy = smooth(gy - iy)
    a = grid[iy % height][ix % width]
    b = grid[iy % height][(ix + 1) % width]
    c = grid[(iy + 1) % height][ix % width]
    d = grid[(iy + 1) % height][(ix + 1) % width]
    top = a + (b - a) * fx
    bottom = c + (d - c) * fx
    return top + (bottom - top) * fy


def make_png() -> None:
    coarse = lattice(12, 12, 641)
    medium = lattice(32, 32, 1207)
    fine = lattice(88, 88, 1993)
    grain = lattice(192, 192, 2026)
    moss = lattice(18, 18, 811)
    rows = bytearray()
    for y in range(SIZE):
        rows.append(0)  # PNG filter: None
        for x in range(SIZE):
            broad = sample(coarse, x, y)
            mid = sample(medium, x, y)
            detail = sample(fine, x, y)
            grit = sample(grain, x, y)
            lichen = sample(moss, x, y)
            tone = broad * 0.56 + mid * 0.27 + detail * 0.13 + grit * 0.04
            value = (tone - 0.5) * 58.0
            # Cool grey-brown silt with low-contrast olive lichen and rare ash.
            r = 73.0 + value
            g = 72.0 + value
            b = 66.0 + value * 0.94
            moss_strength = max(0.0, (lichen - 0.62) * 0.38)
            r -= moss_strength * 10.0
            g += moss_strength * 5.0
            b -= moss_strength * 5.0
            fleck = max(0.0, (grit - 0.91) * 42.0)
            r += fleck
            g += fleck * 0.91
            b += fleck * 0.76
            rows.extend((
                max(0, min(255, int(r))),
                max(0, min(255, int(g))),
                max(0, min(255, int(b))),
                255,
            ))
    raw = bytes(rows)

    def chunk(kind: bytes, data: bytes) -> bytes:
        payload = kind + data
        return struct.pack(">I", len(data)) + payload + struct.pack(">I", zlib.crc32(payload) & 0xFFFFFFFF)

    png = bytearray(b"\x89PNG\r\n\x1a\n")
    png.extend(chunk(b"IHDR", struct.pack(">IIBBBBB", SIZE, SIZE, 8, 6, 0, 0, 0)))
    png.extend(chunk(b"IDAT", zlib.compress(raw, level=9)))
    png.extend(chunk(b"IEND", b""))
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_bytes(png)
    print(f"Wrote {OUTPUT} ({len(png):,} bytes)")


if __name__ == "__main__":
    make_png()
