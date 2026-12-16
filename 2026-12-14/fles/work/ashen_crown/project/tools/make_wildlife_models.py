"""Build four lightweight, skinned Ashen Crown wildlife assets as self-contained GLBs."""
from __future__ import annotations

import json
import math
import random
import struct
import sys
import zlib
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import make_boss_models as riglib  # Reuse the project's tested low-poly geometry and GLB skin encoder.

ROOT = Path(__file__).resolve().parents[1]
CHARACTERS = ROOT / "characters"
SAMPLE = [0.0, 0.25, 0.5, 0.75, 1.0]


def mat(name, color, roughness=0.88, metallic=0.0, emission=None):
    pbr = {"baseColorFactor": [*color, 1.0], "metallicFactor": metallic, "roughnessFactor": roughness}
    value = {"name": name, "pbrMetallicRoughness": pbr}
    if emission:
        value["emissiveFactor"] = list(emission)
    return value


def png_chunk(kind: bytes, payload: bytes) -> bytes:
    return struct.pack(">I", len(payload)) + kind + payload + struct.pack(">I", zlib.crc32(kind + payload) & 0xFFFFFFFF)


def make_coat_png(species: str, seed: int) -> bytes:
    """Create a tiny seamless, stylized coat atlas with species-specific markings."""
    width = height = 128
    rng = random.Random(seed)
    palettes = {
        "stoat": ((77, 59, 42), (117, 91, 61), (148, 119, 82), (68, 55, 43)),
        "heron": ((91, 104, 103), (121, 133, 129), (67, 80, 83), (153, 155, 143)),
        "goat": ((63, 55, 47), (96, 77, 59), (125, 98, 71), (50, 49, 45)),
        "stag": ((104, 65, 42), (137, 91, 58), (162, 119, 79), (82, 55, 42)),
        "gull": ((135, 148, 150), (169, 177, 171), (91, 106, 113), (205, 202, 187)),
        "hare": ((133, 102, 62), (171, 138, 88), (191, 162, 116), (108, 81, 52)),
        "tortoise": ((67, 83, 52), (101, 118, 68), (135, 132, 82), (54, 70, 48)),
        "snowfox": ((178, 189, 192), (215, 219, 214), (133, 151, 161), (101, 117, 129)),
        "otter": ((55, 69, 64), (83, 96, 84), (119, 123, 102), (36, 48, 47)),
        "sootmoth": ((73, 78, 77), (111, 81, 69), (170, 143, 109), (43, 47, 49)),
        "pinemarten": ((116, 69, 42), (157, 102, 62), (193, 151, 99), (63, 43, 34)),
        "screeskink": ((83, 92, 92), (125, 124, 109), (157, 132, 99), (51, 63, 67)),
        "harvestbadger": ((83, 60, 43), (124, 92, 59), (172, 137, 90), (42, 39, 36)),
        "keelcrab": ((142, 75, 57), (178, 104, 73), (210, 169, 119), (68, 80, 75)),
        "snowgrouse": ((202, 211, 211), (228, 230, 220), (128, 147, 158), (91, 108, 113)),
        "ashcrow": ((35, 43, 52), (56, 67, 78), (94, 105, 111), (23, 29, 38)),
    }
    palette = palettes[species]
    pixels = bytearray()
    for y in range(height):
        for x in range(width):
            u = x / width
            v = y / height
            wave = math.sin(math.tau * (u * 5.0 + math.sin(math.tau * v * 3.0) * 0.035))
            grain = math.sin(math.tau * (v * 11.0 + math.cos(math.tau * u * 7.0) * 0.027))
            noise = rng.randrange(-6, 7)
            selector = wave * 0.34 + grain * 0.24 + noise * 0.018
            if species == "stoat":
                # Warm brown back with ash-tan mottling and a restrained winter-grey cast.
                index = 0 if selector < -0.36 else (1 if selector < 0.18 else (2 if selector < 0.52 else 3))
            elif species == "heron":
                # Slate feather bands: long muted strokes rather than high-contrast noise.
                feather = math.sin(math.tau * (v * 18.0 + u * 0.12))
                index = 2 if selector < -0.44 else (0 if feather < -0.18 else (1 if selector < 0.40 else 3))
            elif species == "goat":
                # Soot-dark coat with uneven iron-brown flecks.
                index = 3 if selector < -0.43 else (0 if selector < -0.08 else (1 if selector < 0.46 else 2))
            elif species == "stag":
                # Russet guard hairs and sparse pale roan specks.
                dot = (math.sin(math.tau * u * 13.0) * math.sin(math.tau * v * 11.0)) > 0.94
                index = 2 if dot else (0 if selector < -0.31 else (1 if selector < 0.33 else 3))
            elif species == "gull":
                feather = math.sin(math.tau * (v * 17.0 + u * 0.06))
                index = 2 if selector < -0.42 else (0 if feather < 0.02 else (1 if selector < 0.42 else 3))
            elif species == "hare":
                index = 3 if selector < -0.43 else (0 if selector < -0.05 else (1 if selector < 0.50 else 2))
            elif species == "tortoise":
                scale = math.sin(math.tau * (u * 6.0)) * math.sin(math.tau * (v * 5.0))
                index = 3 if scale < -0.62 else (0 if scale < -0.10 else (1 if selector < 0.45 else 2))
            elif species == "otter":
                water_ripple = math.sin(math.tau * (v * 12.0 + u * 0.18))
                index = 3 if selector < -0.52 else (0 if water_ripple < -0.12 else (1 if selector < 0.50 else 2))
            elif species == "sootmoth":
                eye_spot = math.sin(math.tau * u * 7.0) * math.sin(math.tau * v * 5.0) > 0.65
                index = 3 if selector < -0.48 else (2 if eye_spot else (0 if selector < 0.12 else 1))
            elif species == "pinemarten":
                fleck = math.sin(math.tau * u * 17.0) * math.sin(math.tau * v * 9.0) > 0.75
                index = 3 if selector < -0.47 else (0 if selector < -0.10 else (2 if fleck else 1))
            elif species == "screeskink":
                plate = math.sin(math.tau * u * 8.0 + math.sin(math.tau * v * 4.0) * 0.14)
                index = 3 if selector < -0.53 else (0 if plate < -0.12 else (2 if selector > 0.53 else 1))
            elif species == "harvestbadger":
                stripe = math.sin(math.tau * (u * 2.0 + 0.04 * math.sin(v * math.tau * 3.0))) > 0.68
                index = 3 if selector < -0.42 else (2 if stripe else (0 if selector < 0.05 else 1))
            elif species == "keelcrab":
                shell_cell = math.sin(math.tau * u * 7.0) * math.sin(math.tau * v * 6.0)
                index = 3 if selector < -0.49 else (0 if shell_cell < -0.25 else (2 if selector > 0.50 else 1))
            elif species == "snowgrouse":
                snow_fleck = math.sin(math.tau * u * 19.0) * math.sin(math.tau * v * 13.0) > 0.66
                index = 3 if selector < -0.53 else (0 if snow_fleck else (2 if selector > 0.61 else 1))
            elif species == "ashcrow":
                feather_bar = math.sin(math.tau * (v * 16.0 + u * 0.10))
                index = 3 if selector < -0.52 else (2 if feather_bar > 0.70 else (0 if selector < 0.18 else 1))
            else:
                frost = math.sin(math.tau * (u * 8.0 + math.sin(math.tau * v * 2.0) * 0.04))
                index = 3 if selector < -0.57 else (2 if frost > 0.72 else (0 if selector < 0.14 else 1))
            base = palette[index]
            pixels.extend(max(0, min(255, channel + noise)) for channel in base)
            pixels.append(255)
    scanlines = b"".join(b"\0" + pixels[y * width * 4 : (y + 1) * width * 4] for y in range(height))
    image_data = b"\x89PNG\r\n\x1a\n" + png_chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0))
    image_data += png_chunk(b"IDAT", zlib.compress(scanlines, 9)) + png_chunk(b"IEND", b"")
    return image_data


def embed_texture(glb: bytes, image: bytes, material_index: int = 0) -> bytes:
    magic, version, _total = struct.unpack_from("<4sII", glb, 0)
    assert magic == b"glTF" and version == 2
    json_length, json_type = struct.unpack_from("<I4s", glb, 12)
    assert json_type == b"JSON"
    document = json.loads(glb[20 : 20 + json_length].decode("utf-8").rstrip(" \0"))
    bin_header = 20 + json_length
    bin_length, bin_type = struct.unpack_from("<I4s", glb, bin_header)
    assert bin_type == b"BIN\0"
    binary = bytearray(glb[bin_header + 8 : bin_header + 8 + bin_length])
    while len(binary) % 4:
        binary.append(0)
    image_offset = len(binary)
    binary.extend(image)
    image_view = len(document["bufferViews"])
    document["bufferViews"].append({"buffer": 0, "byteOffset": image_offset, "byteLength": len(image), "mimeType": "image/png"})
    document["images"] = [{"name": "Original regional coat", "bufferView": image_view, "mimeType": "image/png"}]
    document["samplers"] = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}]
    document["textures"] = [{"sampler": 0, "source": 0}]
    document["materials"][material_index]["pbrMetallicRoughness"]["baseColorTexture"] = {"index": 0}
    document["buffers"][0]["byteLength"] = len(binary)
    json_bytes = json.dumps(document, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    json_bytes += b" " * ((4 - len(json_bytes) % 4) % 4)
    bin_bytes = bytes(binary) + b"\0" * ((4 - len(binary) % 4) % 4)
    total = 12 + 8 + len(json_bytes) + 8 + len(bin_bytes)
    return struct.pack("<4sII", b"glTF", 2, total) + struct.pack("<I4s", len(json_bytes), b"JSON") + json_bytes + struct.pack("<I4s", len(bin_bytes), b"BIN\0") + bin_bytes


def stoat_materials():
    return [
        mat("Meadow stoat coat · embedded ash-brown texture", (0.92, 0.92, 0.92), 0.94),
        mat("Winter throat and cheek", (0.78, 0.69, 0.53), 0.96),
        mat("Dark velvet paws and tail tip", (0.16, 0.12, 0.095), 0.97),
        mat("Amber eyes", (0.64, 0.27, 0.045), 0.26, 0.0, (0.22, 0.06, 0.005)),
        mat("Ochre guard hairs", (0.56, 0.39, 0.22), 0.95),
    ]


def make_stoat(geo):
    bones = [
        ("Root", -1, (0, 0, 0)), ("Pelvis", 0, (0, 0.45, 0.17)), ("Spine", 1, (0, 0.12, -0.24)),
        ("Neck", 2, (0, 0.08, -0.32)), ("Head", 3, (0, 0.08, -0.20)),
        ("Ear_L", 4, (-0.12, 0.07, -0.02)), ("Ear_R", 4, (0.12, 0.07, -0.02)),
        ("Tail", 1, (0, 0.02, 0.37)), ("TailTip", 7, (0, 0.02, 0.31)),
        ("ForeUpper_L", 2, (-0.19, -0.12, -0.23)), ("ForeLower_L", 9, (0, -0.17, 0)),
        ("ForeUpper_R", 2, (0.19, -0.12, -0.23)), ("ForeLower_R", 11, (0, -0.17, 0)),
        ("HindUpper_L", 1, (-0.20, -0.12, 0.24)), ("HindLower_L", 13, (0, -0.18, 0)),
        ("HindUpper_R", 1, (0.20, -0.12, 0.24)), ("HindLower_R", 15, (0, -0.18, 0)),
    ]
    b = {item[0]: i for i, item in enumerate(bones)}
    # Long, low weasel torso with a pale throat and distinctive dark brush tail.
    geo.ellipsoid((0, 0.53, 0.00), (0.29, 0.27, 0.62), 0, b["Spine"], 12, 7)
    geo.ellipsoid((0, 0.45, 0.37), (0.27, 0.23, 0.33), 0, b["Pelvis"], 10, 6)
    geo.ellipsoid((0, 0.56, -0.34), (0.25, 0.25, 0.31), 0, b["Spine"], 10, 6)
    geo.ellipsoid((0, 0.37, -0.13), (0.19, 0.11, 0.47), 1, b["Spine"], 10, 5)
    geo.tapered((0, 0.62, -0.50), (0, 0.76, -0.72), 0.18, 0.14, 0, b["Neck"], 9)
    geo.ellipsoid((0, 0.82, -0.76), (0.20, 0.19, 0.24), 0, b["Head"], 10, 6)
    geo.ellipsoid((0, 0.75, -0.96), (0.13, 0.09, 0.18), 1, b["Head"], 8, 5)
    geo.ellipsoid((0, 0.74, -1.08), (0.055, 0.045, 0.07), 2, b["Head"], 7, 4)
    for side in (-1, 1):
        geo.ellipsoid((side * 0.17, 0.86, -0.87), (0.043, 0.035, 0.028), 2, b["Head"], 7, 4)
        geo.ellipsoid((side * 0.184, 0.87, -0.89), (0.023, 0.023, 0.018), 3, b["Head"], 7, 4)
        # Small rounded ears and a warm brow patch distinguish the stoat from a rabbit.
        geo.ellipsoid((side * 0.14, 0.98, -0.66), (0.09, 0.10, 0.075), 4, b["Ear_L"] if side < 0 else b["Ear_R"], 8, 5)
        geo.ellipsoid((side * 0.22, 0.65, -0.50), (0.08, 0.13, 0.15), 4, b["Neck"], 8, 5)
    for side, upper, lower, x, z in [
        (-1, "ForeUpper_L", "ForeLower_L", -0.20, -0.42), (1, "ForeUpper_R", "ForeLower_R", 0.20, -0.42),
        (-1, "HindUpper_L", "HindLower_L", -0.20, 0.38), (1, "HindUpper_R", "HindLower_R", 0.20, 0.38),
    ]:
        geo.tapered((x, 0.47, z), (x * 1.07, 0.25, z - 0.03), 0.11, 0.085, 0, b[upper], 7)
        geo.tapered((x * 1.07, 0.25, z - 0.03), (x * 1.05, 0.09, z - 0.12), 0.075, 0.06, 2, b[lower], 7)
        geo.ellipsoid((x * 1.05, 0.075, z - 0.18), (0.095, 0.06, 0.15), 2, b[lower], 7, 4)
    geo.tapered((0, 0.50, 0.62), (0.02, 0.64, 0.96), 0.13, 0.085, 0, b["Tail"], 8)
    geo.tapered((0.02, 0.64, 0.96), (0.05, 0.78, 1.16), 0.09, 0.025, 2, b["TailTip"], 8)
    return bones


def heron_materials():
    return [
        mat("Greyfen slate plumage · embedded feather texture", (0.95, 0.95, 0.95), 0.92),
        mat("Pale throat and crown", (0.77, 0.75, 0.65), 0.96),
        mat("Ink-dark flight feathers", (0.15, 0.20, 0.22), 0.91),
        mat("Marsh-gold beak and eyes", (0.78, 0.42, 0.08), 0.42),
        mat("Long rust legs", (0.50, 0.22, 0.10), 0.74),
        mat("Eye glint", (0.88, 0.49, 0.06), 0.22, 0.0, (0.18, 0.06, 0.0)),
    ]


def make_heron(geo):
    bones = [
        ("Root", -1, (0, 0, 0)), ("Body", 0, (0, 1.10, 0.10)), ("NeckBase", 1, (0, 0.12, -0.32)),
        ("NeckMid", 2, (0, 0.32, -0.10)), ("Head", 3, (0, 0.25, -0.10)),
        ("Wing_L", 1, (-0.28, 0.06, 0.0)), ("WingTip_L", 5, (-0.42, -0.04, -0.04)),
        ("Wing_R", 1, (0.28, 0.06, 0.0)), ("WingTip_R", 7, (0.42, -0.04, -0.04)),
        ("Leg_L", 0, (-0.12, 0.78, 0.12)), ("Shin_L", 9, (0, -0.42, 0)), ("Foot_L", 10, (0, -0.56, -0.02)),
        ("Leg_R", 0, (0.12, 0.78, 0.12)), ("Shin_R", 12, (0, -0.42, 0)), ("Foot_R", 13, (0, -0.56, -0.02)),
        ("Tail", 1, (0, -0.02, 0.48)),
    ]
    b = {item[0]: i for i, item in enumerate(bones)}
    geo.ellipsoid((0, 1.12, 0.12), (0.33, 0.25, 0.60), 0, b["Body"], 12, 7)
    geo.ellipsoid((0, 1.10, -0.24), (0.27, 0.22, 0.39), 1, b["Body"], 10, 6)
    geo.ellipsoid((0, 0.98, 0.20), (0.22, 0.13, 0.46), 1, b["Body"], 10, 5)
    # Layered, tapered wings are separate bones so the bird can fold, walk and take a short run.
    for side, wing, tip in [(-1, "Wing_L", "WingTip_L"), (1, "Wing_R", "WingTip_R")]:
        geo.ellipsoid((side * 0.35, 1.20, 0.13), (0.36, 0.12, 0.48), 0, b[wing], 9, 5)
        geo.tapered((side * 0.42, 1.17, -0.04), (side * 0.76, 1.04, 0.42), 0.14, 0.035, 2, b[tip], 7)
        for feather in range(4):
            x = side * (0.54 + feather * 0.09)
            z = 0.28 + feather * 0.12
            geo.tapered((x, 1.12, z), (x + side * 0.18, 1.02 - 0.035 * feather, z + 0.25), 0.10, 0.008, 2 if feather > 1 else 0, b[tip], 5)
    # High, folded neck, pale bib, long straight beak and a small dark eye.
    geo.tapered((0, 1.23, -0.24), (0, 1.56, -0.45), 0.16, 0.12, 0, b["NeckBase"], 8)
    geo.tapered((0, 1.52, -0.44), (0, 1.82, -0.49), 0.12, 0.095, 1, b["NeckMid"], 8)
    geo.ellipsoid((0, 1.91, -0.53), (0.16, 0.15, 0.21), 1, b["Head"], 9, 6)
    geo.tapered((0, 1.90, -0.68), (0, 1.85, -1.12), 0.09, 0.008, 3, b["Head"], 7)
    for side in (-1, 1):
        geo.ellipsoid((side * 0.135, 1.94, -0.63), (0.024, 0.026, 0.022), 5, b["Head"], 6, 4)
        geo.ellipsoid((side * 0.143, 1.943, -0.644), (0.012, 0.014, 0.012), 3, b["Head"], 6, 4)
        geo.tapered((0, 1.85, -0.98), (side * 0.11, 1.83, -1.01), 0.014, 0.008, 3, b["Head"], 5)
    # Stilt legs and splayed toes have their own pivots, rather than floating capsule props.
    for side, leg, shin, foot, x in [(-1, "Leg_L", "Shin_L", "Foot_L", -0.13), (1, "Leg_R", "Shin_R", "Foot_R", 0.13)]:
        geo.tapered((x, 0.80, 0.12), (x, 0.45, 0.12), 0.055, 0.045, 4, b[leg], 6)
        geo.tapered((x, 0.45, 0.12), (x, 0.10, -0.02), 0.045, 0.032, 4, b[shin], 6)
        for toe in (-1, 0, 1):
            geo.tapered((x, 0.09, -0.02), (x + toe * 0.10, 0.045, -0.30 + abs(toe) * 0.08), 0.035, 0.006, 4, b[foot], 5)
    geo.tapered((0, 1.08, 0.55), (0, 1.04, 0.82), 0.10, 0.02, 2, b["Tail"], 6)
    return bones


def goat_materials():
    return [
        mat("Cinderwatch ash coat · embedded soot and russet texture", (0.96, 0.96, 0.96), 0.95),
        mat("Pale ash flank and throat", (0.64, 0.59, 0.49), 0.96),
        mat("Dark face, hooves and beard", (0.14, 0.12, 0.10), 0.94),
        mat("Horn ivory", (0.72, 0.61, 0.42), 0.76),
        mat("Copper ear and collar marks", (0.55, 0.25, 0.13), 0.68),
        mat("Goat eyes", (0.82, 0.39, 0.045), 0.27, 0.0, (0.16, 0.04, 0.002)),
    ]


def make_goat(geo):
    bones = [
        ("Root", -1, (0, 0, 0)), ("Pelvis", 0, (0, 0.78, 0.20)), ("Spine", 1, (0, 0.16, -0.25)),
        ("Neck", 2, (0, 0.22, -0.34)), ("Head", 3, (0, 0.27, -0.23)),
        ("Horn_L", 4, (-0.17, 0.14, -0.02)), ("Horn_R", 4, (0.17, 0.14, -0.02)),
        ("Tail", 1, (0, 0.00, 0.45)), ("TailTuft", 7, (0, 0.10, 0.20)),
        ("ForeUpper_L", 2, (-0.22, -0.16, -0.22)), ("ForeLower_L", 9, (0, -0.34, -0.03)),
        ("ForeUpper_R", 2, (0.22, -0.16, -0.22)), ("ForeLower_R", 11, (0, -0.34, -0.03)),
        ("HindUpper_L", 1, (-0.22, -0.18, 0.22)), ("HindLower_L", 13, (0, -0.34, -0.03)),
        ("HindUpper_R", 1, (0.22, -0.18, 0.22)), ("HindLower_R", 15, (0, -0.34, -0.03)),
    ]
    b = {item[0]: i for i, item in enumerate(bones)}
    geo.ellipsoid((0, 0.95, 0.09), (0.44, 0.43, 0.68), 0, b["Spine"], 11, 7)
    geo.ellipsoid((0, 0.82, 0.42), (0.38, 0.34, 0.38), 0, b["Pelvis"], 10, 6)
    geo.ellipsoid((0, 0.73, -0.05), (0.30, 0.20, 0.45), 1, b["Spine"], 10, 5)
    geo.tapered((0, 1.04, -0.32), (0, 1.35, -0.55), 0.27, 0.19, 0, b["Neck"], 8)
    geo.ellipsoid((0, 1.57, -0.62), (0.25, 0.29, 0.29), 2, b["Head"], 10, 6)
    geo.ellipsoid((0, 1.48, -0.84), (0.17, 0.15, 0.18), 1, b["Head"], 8, 5)
    geo.ellipsoid((0, 1.44, -0.98), (0.07, 0.06, 0.09), 2, b["Head"], 7, 4)
    for side in (-1, 1):
        geo.ellipsoid((side * 0.22, 1.61, -0.76), (0.027, 0.030, 0.022), 5, b["Head"], 6, 4)
        geo.tapered((side * 0.18, 1.77, -0.50), (side * 0.32, 2.03, -0.38), 0.095, 0.072, 3, b["Horn_L"] if side < 0 else b["Horn_R"], 7)
        geo.tapered((side * 0.32, 2.03, -0.38), (side * 0.37, 2.13, -0.19), 0.072, 0.045, 3, b["Horn_L"] if side < 0 else b["Horn_R"], 7)
        geo.tapered((side * 0.37, 2.13, -0.19), (side * 0.27, 2.26, -0.08), 0.045, 0.008, 3, b["Horn_L"] if side < 0 else b["Horn_R"], 7)
        geo.tapered((side * 0.25, 1.58, -0.58), (side * 0.48, 1.52, -0.39), 0.10, 0.018, 4, b["Head"], 6)
    geo.tapered((0, 1.36, -0.86), (0, 1.05, -0.96), 0.11, 0.02, 2, b["Head"], 7)
    # Four sturdy, jointed legs finish in dark split hooves.
    for side, upper, lower, x, z in [
        (-1, "ForeUpper_L", "ForeLower_L", -0.24, -0.39), (1, "ForeUpper_R", "ForeLower_R", 0.24, -0.39),
        (-1, "HindUpper_L", "HindLower_L", -0.23, 0.44), (1, "HindUpper_R", "HindLower_R", 0.23, 0.44),
    ]:
        knee_y = 0.51 if z < 0 else 0.46
        geo.tapered((x, 0.82, z), (x, knee_y, z - 0.02), 0.17, 0.12, 0, b[upper], 7)
        geo.tapered((x, knee_y, z - 0.02), (x, 0.14, z - 0.08), 0.105, 0.075, 2, b[lower], 7)
        geo.box((x, 0.10, z - 0.14), (0.23, 0.16, 0.30), 2, b[lower])
        geo.tapered((x - 0.05, 0.11, z - 0.26), (x - 0.05, 0.05, z - 0.35), 0.034, 0.004, 3, b[lower], 5)
    geo.tapered((0, 0.84, 0.72), (0, 1.08, 0.96), 0.08, 0.03, 0, b["Tail"], 6)
    geo.ellipsoid((0, 1.08, 0.97), (0.10, 0.11, 0.13), 2, b["TailTuft"], 7, 4)
    return bones


def stag_materials():
    return [
        mat("Blackpine russet coat · embedded roan texture", (0.95, 0.95, 0.95), 0.94),
        mat("Pale belly and dapple", (0.78, 0.68, 0.50), 0.94),
        mat("Dark muzzle and hooves", (0.17, 0.12, 0.09), 0.94),
        mat("Old antler ivory", (0.67, 0.55, 0.36), 0.80),
        mat("Amber eyes", (0.71, 0.30, 0.025), 0.25, 0.0, (0.12, 0.03, 0.002)),
        mat("Fern-shadow markings", (0.32, 0.19, 0.12), 0.98),
    ]


def make_stag(geo):
    bones = [
        ("Root", -1, (0, 0, 0)), ("Pelvis", 0, (0, 0.91, 0.22)), ("Spine", 1, (0, 0.17, -0.26)),
        ("Shoulder", 2, (0, 0.16, -0.36)), ("Neck", 3, (0, 0.33, -0.34)), ("Head", 4, (0, 0.26, -0.18)),
        ("Antler_L", 5, (-0.15, 0.14, -0.02)), ("Antler_R", 5, (0.15, 0.14, -0.02)),
        ("Tail", 1, (0, 0.06, 0.42)), ("TailTip", 8, (0, 0.0, 0.20)),
        ("ForeUpper_L", 3, (-0.22, -0.27, -0.08)), ("ForeLower_L", 10, (0, -0.44, -0.01)),
        ("ForeUpper_R", 3, (0.22, -0.27, -0.08)), ("ForeLower_R", 12, (0, -0.44, -0.01)),
        ("HindUpper_L", 1, (-0.23, -0.27, 0.06)), ("HindLower_L", 14, (0, -0.44, 0.02)),
        ("HindUpper_R", 1, (0.23, -0.27, 0.06)), ("HindLower_R", 16, (0, -0.44, 0.02)),
        ("Ear_L", 5, (-0.18, 0.06, 0.0)), ("Ear_R", 5, (0.18, 0.06, 0.0)),
    ]
    b = {item[0]: i for i, item in enumerate(bones)}
    geo.ellipsoid((0, 1.10, 0.10), (0.38, 0.38, 0.69), 0, b["Spine"], 12, 7)
    geo.ellipsoid((0, 0.99, 0.44), (0.36, 0.38, 0.43), 0, b["Pelvis"], 10, 6)
    geo.ellipsoid((0, 1.28, -0.30), (0.34, 0.38, 0.45), 0, b["Shoulder"], 10, 6)
    geo.ellipsoid((0, 1.08, -0.05), (0.23, 0.17, 0.48), 1, b["Spine"], 9, 5)
    # Eight small warm-white spots give the Blackpine stag its recognizable canopy dapple.
    for side in (-1, 1):
        for row in range(4):
            geo.ellipsoid((side * (0.31 + 0.025 * (row % 2)), 1.22 - 0.10 * (row % 2), 0.33 - row * 0.22), (0.035, 0.045, 0.06), 1, b["Spine"], 6, 4)
    geo.tapered((0, 1.38, -0.45), (0, 1.74, -0.63), 0.22, 0.14, 0, b["Neck"], 8)
    geo.tapered((0, 1.70, -0.62), (0, 1.95, -0.73), 0.14, 0.11, 0, b["Neck"], 8)
    geo.ellipsoid((0, 2.01, -0.81), (0.20, 0.20, 0.25), 0, b["Head"], 10, 6)
    geo.tapered((0, 1.94, -0.98), (0, 1.87, -1.18), 0.12, 0.075, 1, b["Head"], 7)
    geo.ellipsoid((0, 1.84, -1.22), (0.082, 0.065, 0.10), 2, b["Head"], 7, 4)
    for side in (-1, 1):
        geo.ellipsoid((side * 0.18, 2.04, -0.96), (0.028, 0.032, 0.025), 2, b["Head"], 6, 4)
        geo.ellipsoid((side * 0.19, 2.05, -0.98), (0.015, 0.018, 0.015), 4, b["Head"], 6, 4)
        geo.tapered((side * 0.15, 2.12, -0.70), (side * 0.29, 2.18, -0.56), 0.055, 0.018, 1, b["Ear_L"] if side < 0 else b["Ear_R"], 6)
        main = b["Antler_L"] if side < 0 else b["Antler_R"]
        base = (side * 0.14, 2.15, -0.73)
        fork = (side * 0.26, 2.40, -0.65)
        crown = (side * 0.29, 2.58, -0.60)
        geo.tapered(base, fork, 0.075, 0.060, 3, main, 7)
        geo.tapered(fork, crown, 0.060, 0.025, 3, main, 7)
        geo.tapered(fork, (side * 0.47, 2.42, -0.62), 0.055, 0.018, 3, main, 7)
        geo.tapered((side * 0.21, 2.30, -0.68), (side * 0.18, 2.50, -0.63), 0.045, 0.012, 3, main, 6)
    # Long clean legs and dark cloven hooves make a readable cervid silhouette.
    for side, upper, lower, x, z, knee in [
        (-1, "ForeUpper_L", "ForeLower_L", -0.22, -0.42, 0.59), (1, "ForeUpper_R", "ForeLower_R", 0.22, -0.42, 0.59),
        (-1, "HindUpper_L", "HindLower_L", -0.23, 0.44, 0.60), (1, "HindUpper_R", "HindLower_R", 0.23, 0.44, 0.60),
    ]:
        geo.tapered((x, 0.94, z), (x, knee, z - 0.02), 0.13, 0.095, 0, b[upper], 7)
        geo.tapered((x, knee, z - 0.02), (x, 0.14, z - 0.10), 0.082, 0.052, 0, b[lower], 7)
        geo.box((x, 0.10, z - 0.16), (0.17, 0.17, 0.25), 2, b[lower])
    geo.tapered((0, 1.04, 0.69), (0, 0.98, 0.92), 0.09, 0.045, 0, b["Tail"], 7)
    geo.ellipsoid((0, 0.99, 0.96), (0.12, 0.17, 0.15), 1, b["TailTip"], 7, 4)
    return bones


def wildlife_specs():
    return [
        ("valdris_meadow_stoat", "ValdrisMeadowStoat", "stoat", stoat_materials, make_stoat, [
            ("idle", 2.3, [("Spine", "x", [0.0, -0.018, 0.0, 0.018, 0.0]), ("Head", "y", [-0.02, 0.0, 0.02, 0.0, -0.02]), ("TailTip", "z", [-0.10, -0.02, 0.10, 0.02, -0.10])]),
            ("walk", 0.88, [("ForeUpper_L", "x", [-0.32, 0.0, 0.32, 0.0, -0.32]), ("ForeUpper_R", "x", [0.32, 0.0, -0.32, 0.0, 0.32]), ("HindUpper_L", "x", [0.30, 0.0, -0.30, 0.0, 0.30]), ("HindUpper_R", "x", [-0.30, 0.0, 0.30, 0.0, -0.30]), ("Tail", "x", [0.0, -0.04, -0.08, -0.04, 0.0])]),
            ("run", 0.56, [("ForeUpper_L", "x", [-0.65, 0.15, 0.65, -0.15, -0.65]), ("ForeUpper_R", "x", [0.65, -0.15, -0.65, 0.15, 0.65]), ("HindUpper_L", "x", [0.62, -0.14, -0.62, 0.14, 0.62]), ("HindUpper_R", "x", [-0.62, 0.14, 0.62, -0.14, -0.62]), ("Spine", "z", [0.0, -0.07, 0.11, -0.07, 0.0]), ("TailTip", "x", [-0.16, 0.05, 0.18, 0.05, -0.16])]),
        ]),
        ("greyfen_marsh_heron", "GreyfenMarshHeron", "heron", heron_materials, make_heron, [
            ("idle", 2.6, [("NeckMid", "x", [0.02, -0.025, 0.02, 0.045, 0.02]), ("Head", "z", [-0.025, 0.0, 0.025, 0.0, -0.025]), ("Wing_L", "z", [0.0, 0.018, 0.0, -0.018, 0.0]), ("Wing_R", "z", [0.0, -0.018, 0.0, 0.018, 0.0])]),
            ("walk", 1.05, [("Leg_L", "x", [-0.24, 0.0, 0.24, 0.0, -0.24]), ("Leg_R", "x", [0.24, 0.0, -0.24, 0.0, 0.24]), ("NeckBase", "x", [-0.04, 0.04, 0.0, -0.04, -0.04]), ("Head", "x", [0.04, 0.0, -0.04, 0.0, 0.04])]),
            ("run", 0.66, [("Leg_L", "x", [-0.48, 0.18, 0.48, -0.18, -0.48]), ("Leg_R", "x", [0.48, -0.18, -0.48, 0.18, 0.48]), ("Wing_L", "z", [0.02, 0.12, 0.18, 0.12, 0.02]), ("Wing_R", "z", [-0.02, -0.12, -0.18, -0.12, -0.02]), ("NeckMid", "x", [0.0, -0.08, -0.14, -0.08, 0.0])]),
        ]),
        ("cinderwatch_ash_goat", "CinderwatchAshGoat", "goat", goat_materials, make_goat, [
            ("idle", 2.4, [("Spine", "x", [0.0, -0.018, 0.0, 0.018, 0.0]), ("Head", "z", [-0.025, 0.015, 0.025, -0.015, -0.025]), ("Tail", "z", [-0.12, -0.02, 0.10, 0.03, -0.12])]),
            ("walk", 0.92, [("ForeUpper_L", "x", [-0.26, 0.0, 0.26, 0.0, -0.26]), ("ForeUpper_R", "x", [0.26, 0.0, -0.26, 0.0, 0.26]), ("HindUpper_L", "x", [0.23, 0.0, -0.23, 0.0, 0.23]), ("HindUpper_R", "x", [-0.23, 0.0, 0.23, 0.0, -0.23]), ("Neck", "x", [0.0, 0.035, 0.0, -0.035, 0.0])]),
            ("run", 0.64, [("ForeUpper_L", "x", [-0.53, 0.18, 0.53, -0.18, -0.53]), ("ForeUpper_R", "x", [0.53, -0.18, -0.53, 0.18, 0.53]), ("HindUpper_L", "x", [0.50, -0.16, -0.50, 0.16, 0.50]), ("HindUpper_R", "x", [-0.50, 0.16, 0.50, -0.16, -0.50]), ("Spine", "z", [0.0, -0.06, 0.09, -0.06, 0.0]), ("Head", "x", [0.0, 0.08, -0.10, 0.04, 0.0])]),
        ]),
        ("blackpine_forest_stag", "BlackpineForestStag", "stag", stag_materials, make_stag, [
            ("idle", 2.8, [("Neck", "x", [0.0, -0.018, 0.0, 0.018, 0.0]), ("Head", "y", [-0.02, 0.0, 0.02, 0.0, -0.02]), ("TailTip", "x", [-0.10, 0.0, 0.10, 0.0, -0.10]), ("Ear_L", "z", [-0.04, 0.03, 0.04, -0.02, -0.04])]),
            ("walk", 1.0, [("ForeUpper_L", "x", [-0.27, 0.0, 0.27, 0.0, -0.27]), ("ForeUpper_R", "x", [0.27, 0.0, -0.27, 0.0, 0.27]), ("HindUpper_L", "x", [0.22, 0.0, -0.22, 0.0, 0.22]), ("HindUpper_R", "x", [-0.22, 0.0, 0.22, 0.0, -0.22]), ("Neck", "x", [-0.03, 0.015, 0.04, 0.015, -0.03])]),
            ("run", 0.68, [("ForeUpper_L", "x", [-0.58, 0.20, 0.58, -0.20, -0.58]), ("ForeUpper_R", "x", [0.58, -0.20, -0.58, 0.20, 0.58]), ("HindUpper_L", "x", [0.52, -0.18, -0.52, 0.18, 0.52]), ("HindUpper_R", "x", [-0.52, 0.18, 0.52, -0.18, -0.52]), ("Spine", "z", [0.0, -0.07, 0.10, -0.07, 0.0]), ("Neck", "x", [0.04, -0.08, -0.12, -0.06, 0.04])]),
        ]),
    ]


def build():
    CHARACTERS.mkdir(parents=True, exist_ok=True)
    for slug, name, coat, material_factory, geometry_factory, animations in wildlife_specs():
        materials = material_factory()
        geometry = riglib.Geometry(len(materials))
        bones = geometry_factory(geometry)
        model = riglib.encode_gltf(name, materials, bones, geometry, animations)
        model = embed_texture(model, make_coat_png(coat, 140 + len(slug)))
        path = CHARACTERS / (slug + ".glb")
        path.write_bytes(model)
        vertex_count = sum(len(group["p"]) // 3 for group in geometry.groups.values())
        print(f"Wrote {path.name}: {len(model):,} bytes, {len(bones)} joints, {vertex_count:,} vertices, clips=idle/walk/run")


if __name__ == "__main__":
    build()
