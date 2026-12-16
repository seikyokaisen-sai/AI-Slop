"""Generate original, lightweight skinned boss GLBs for The Ashen Crown.

Each asset is a single skinned mesh with a named compact skeleton, authored
materials, and idle/walk/attack clips.  Geometry is deliberately faceted so the
models remain readable and practical on the Compatibility renderer.
"""
from __future__ import annotations

import json
import math
import struct
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
CHARACTERS = ROOT / "characters"
SAMPLE_TIMES = (0.0, 0.25, 0.5, 0.75, 1.0)


class Geometry:
    def __init__(self, material_count: int) -> None:
        self.groups = {i: {"p": [], "n": [], "uv": [], "j": [], "w": [], "idx": []} for i in range(material_count)}

    @staticmethod
    def _normal(a, b, c):
        ab = (b[0] - a[0], b[1] - a[1], b[2] - a[2])
        ac = (c[0] - a[0], c[1] - a[1], c[2] - a[2])
        n = (ab[1] * ac[2] - ab[2] * ac[1], ab[2] * ac[0] - ab[0] * ac[2], ab[0] * ac[1] - ab[1] * ac[0])
        mag = max(1e-8, math.sqrt(sum(v * v for v in n)))
        return tuple(v / mag for v in n)

    def triangle(self, material: int, bone: int, a, b, c, normal=None) -> None:
        n = self._normal(a, b, c)
        if normal is not None and sum(n[i] * normal[i] for i in range(3)) < 0:
            b, c = c, b
        g = self.groups[material]
        for point, uv in zip((a, b, c), ((0, 0), (1, 0), (1, 1))):
            g["p"].extend(point)
            g["n"].extend(normal if normal is not None else n)
            g["uv"].extend(uv)
            g["j"].extend((bone, 0, 0, 0))
            g["w"].extend((1.0, 0.0, 0.0, 0.0))
            g["idx"].append(len(g["idx"]))

    def quad(self, material: int, bone: int, a, b, c, d, normal=None) -> None:
        self.triangle(material, bone, a, b, c, normal)
        self.triangle(material, bone, a, c, d, normal)

    def cap(self, material: int, bone: int, points, normal) -> None:
        center = tuple(sum(p[i] for p in points) / len(points) for i in range(3))
        for i, point in enumerate(points):
            self.triangle(material, bone, center, point, points[(i + 1) % len(points)], normal)

    def box(self, center, size, material: int, bone: int) -> None:
        cx, cy, cz = center
        sx, sy, sz = (v * 0.5 for v in size)
        faces = [
            (((-sx, -sy, -sz), (sx, -sy, -sz), (sx, sy, -sz), (-sx, sy, -sz)), (0, 0, -1)),
            (((sx, -sy, sz), (-sx, -sy, sz), (-sx, sy, sz), (sx, sy, sz)), (0, 0, 1)),
            (((-sx, -sy, sz), (-sx, -sy, -sz), (-sx, sy, -sz), (-sx, sy, sz)), (-1, 0, 0)),
            (((sx, -sy, -sz), (sx, -sy, sz), (sx, sy, sz), (sx, sy, -sz)), (1, 0, 0)),
            (((-sx, sy, -sz), (sx, sy, -sz), (sx, sy, sz), (-sx, sy, sz)), (0, 1, 0)),
            (((-sx, -sy, sz), (sx, -sy, sz), (sx, -sy, -sz), (-sx, -sy, -sz)), (0, -1, 0)),
        ]
        for points, normal in faces:
            world = [(cx + x, cy + y, cz + z) for x, y, z in points]
            self.quad(material, bone, *world, normal)

    def ellipsoid(self, center, radii, material: int, bone: int, segments: int = 10, rings: int = 6) -> None:
        cx, cy, cz = center
        rx, ry, rz = radii
        grid = []
        for r in range(rings + 1):
            phi = -math.pi * 0.5 + math.pi * r / rings
            row = []
            for s in range(segments + 1):
                theta = 2 * math.pi * s / segments
                nx, ny, nz = math.cos(phi) * math.cos(theta), math.sin(phi), math.cos(phi) * math.sin(theta)
                row.append(((cx + rx * nx, cy + ry * ny, cz + rz * nz), (nx / rx, ny / ry, nz / rz)))
            grid.append(row)
        g = self.groups[material]
        for r in range(rings):
            for s in range(segments):
                for p in ((grid[r][s], grid[r + 1][s], grid[r + 1][s + 1]), (grid[r][s], grid[r + 1][s + 1], grid[r][s + 1])):
                    for point, norm in p:
                        mag = max(1e-8, math.sqrt(sum(v * v for v in norm)))
                        n = tuple(v / mag for v in norm)
                        g["p"].extend(point)
                        g["n"].extend(n)
                        g["uv"].extend((s / segments, r / rings))
                        g["j"].extend((bone, 0, 0, 0))
                        g["w"].extend((1.0, 0.0, 0.0, 0.0))
                        g["idx"].append(len(g["idx"]))

    def tapered(self, start, end, radius_start: float, radius_end: float, material: int, bone: int, sides: int = 7) -> None:
        direction = tuple(end[i] - start[i] for i in range(3))
        length = max(1e-8, math.sqrt(sum(v * v for v in direction)))
        axis = tuple(v / length for v in direction)
        reference = (0.0, 1.0, 0.0) if abs(axis[1]) < 0.91 else (1.0, 0.0, 0.0)
        u0 = (axis[1] * reference[2] - axis[2] * reference[1], axis[2] * reference[0] - axis[0] * reference[2], axis[0] * reference[1] - axis[1] * reference[0])
        umag = max(1e-8, math.sqrt(sum(v * v for v in u0)))
        u = tuple(v / umag for v in u0)
        v = (axis[1] * u[2] - axis[2] * u[1], axis[2] * u[0] - axis[0] * u[2], axis[0] * u[1] - axis[1] * u[0])
        start_ring, end_ring = [], []
        for i in range(sides):
            angle = math.tau * i / sides
            ca, sa = math.cos(angle), math.sin(angle)
            start_ring.append(tuple(start[k] + radius_start * (u[k] * ca + v[k] * sa) for k in range(3)))
            end_ring.append(tuple(end[k] + radius_end * (u[k] * ca + v[k] * sa) for k in range(3)))
        for i in range(sides):
            j = (i + 1) % sides
            self.quad(material, bone, start_ring[i], start_ring[j], end_ring[j], end_ring[i])
        self.cap(material, bone, start_ring, tuple(-q for q in axis))
        self.cap(material, bone, end_ring, axis)

    def ribbon(self, points, width: float, material: int, bone: int) -> None:
        """A low-poly strip following a polyline, split into two-sided facets."""
        left, right = [], []
        for i, point in enumerate(points):
            if i == 0:
                tangent = tuple(points[1][k] - point[k] for k in range(3))
            else:
                tangent = tuple(point[k] - points[i - 1][k] for k in range(3))
            mag = max(1e-8, math.sqrt(tangent[0] ** 2 + tangent[2] ** 2))
            side = (-tangent[2] / mag, 0.0, tangent[0] / mag)
            left.append(tuple(point[k] + side[k] * width * 0.5 for k in range(3)))
            right.append(tuple(point[k] - side[k] * width * 0.5 for k in range(3)))
        for i in range(len(points) - 1):
            self.quad(material, bone, left[i], right[i], right[i + 1], left[i + 1])
            self.quad(material, bone, right[i], left[i], left[i + 1], right[i + 1])


def materials_for(name: str):
    def mat(title, color, metallic=0.0, roughness=0.82, emission=None):
        pbr = {"baseColorFactor": [*color, 1.0], "metallicFactor": metallic, "roughnessFactor": roughness}
        result = {"name": title, "pbrMetallicRoughness": pbr}
        if emission is not None:
            result["emissiveFactor"] = list(emission)
        return result

    if name == "root_eater":
        return [
            mat("Heartwood bark", (0.16, 0.115, 0.075), 0.0, 0.95),
            mat("Split amber wood", (0.34, 0.22, 0.12), 0.0, 0.92),
            mat("Old antler bone", (0.72, 0.63, 0.44), 0.02, 0.78),
            mat("Wet moss", (0.13, 0.25, 0.15), 0.0, 1.0),
            mat("Heart sap", (0.95, 0.31, 0.035), 0.05, 0.28, (0.9, 0.14, 0.012)),
            mat("Hollow eyes", (0.035, 0.025, 0.02), 0.0, 0.46),
            mat("Fenlight", (0.75, 0.9, 0.34), 0.02, 0.3, (0.34, 0.68, 0.08)),
            mat("Rootbound iron", (0.28, 0.31, 0.26), 0.48, 0.65),
            mat("Dried leaf shadow", (0.19, 0.095, 0.045), 0.0, 1.0),
        ]
    if name == "bride_of_reeds":
        return [
            mat("Drowned slate robe", (0.085, 0.16, 0.18), 0.03, 0.91),
            mat("Reedblack folds", (0.035, 0.075, 0.09), 0.0, 0.96),
            mat("Pale drowned porcelain", (0.70, 0.78, 0.73), 0.03, 0.7),
            mat("Reedstem gold", (0.47, 0.36, 0.18), 0.34, 0.77),
            mat("Cold fenlight", (0.32, 0.79, 0.74), 0.02, 0.29, (0.10, 0.62, 0.54)),
            mat("Mask void", (0.018, 0.028, 0.033), 0.0, 0.55),
            mat("Tarnished bells", (0.65, 0.38, 0.12), 0.67, 0.5),
            mat("Bloodless hands", (0.29, 0.47, 0.47), 0.0, 0.84),
            mat("Old mourning ribbon", (0.31, 0.12, 0.17), 0.0, 0.9),
        ]
    return [
        mat("Warden black iron", (0.105, 0.13, 0.15), 0.76, 0.56),
        mat("Hammered plate", (0.32, 0.36, 0.36), 0.7, 0.5),
        mat("Ash-ivory edging", (0.60, 0.57, 0.48), 0.42, 0.63),
        mat("Furnace brass", (0.62, 0.34, 0.11), 0.62, 0.45),
        mat("Heartfire core", (0.96, 0.25, 0.018), 0.05, 0.28, (1.0, 0.11, 0.005)),
        mat("Vent shadow", (0.028, 0.023, 0.02), 0.24, 0.76),
        mat("Sooted leather", (0.16, 0.085, 0.045), 0.0, 0.91),
        mat("Warden's oath marks", (0.74, 0.62, 0.33), 0.58, 0.5),
        mat("Cold forge-grey", (0.23, 0.27, 0.29), 0.58, 0.64),
    ]


def make_root_eater(geo: Geometry) -> list[tuple[str, int, tuple[float, float, float]]]:
    # Quadruped: low shoulders, heavy haunches, forward rack of antlers.
    bones = [
        ("Root", -1, (0, 0, 0)), ("Pelvis", 0, (0, 0.94, 0.44)), ("Chest", 1, (0, 0.28, -0.47)),
        ("Neck", 2, (0, 0.48, -0.80)), ("Head", 3, (0, 0.42, -0.19)), ("Jaw", 4, (0, -0.30, -0.27)),
        ("Tail", 1, (0, 0.31, 0.48)), ("TailTip", 6, (0.02, -0.29, 0.38)),
        ("ForeLeg_L", 2, (-0.43, 0.0, -0.40)), ("ForeShin_L", 8, (0, -0.52, 0)), ("ForePaw_L", 9, (0, -0.45, -0.15)),
        ("ForeLeg_R", 2, (0.43, 0.0, -0.40)), ("ForeShin_R", 11, (0, -0.52, 0)), ("ForePaw_R", 12, (0, -0.45, -0.15)),
        ("HindLeg_L", 1, (-0.40, 0.24, -0.13)), ("HindShin_L", 14, (0, -0.46, -0.03)), ("HindPaw_L", 15, (0, -0.47, -0.10)),
        ("HindLeg_R", 1, (0.40, 0.24, -0.13)), ("HindShin_R", 17, (0, -0.46, -0.03)), ("HindPaw_R", 18, (0, -0.47, -0.10)),
    ]
    b = {entry[0]: i for i, entry in enumerate(bones)}
    # Ribcage, shoulders, haunches, and a narrow bark muzzle form the heavy stag-wolf body.
    geo.ellipsoid((0, 1.31, -0.08), (0.61, 0.45, 0.88), 0, b["Chest"], 12, 7)
    geo.ellipsoid((0, 1.08, 0.52), (0.56, 0.43, 0.67), 1, b["Pelvis"], 10, 6)
    geo.ellipsoid((0, 1.58, -0.48), (0.55, 0.38, 0.50), 1, b["Chest"], 10, 6)
    geo.ellipsoid((0, 1.73, -0.84), (0.35, 0.36, 0.44), 0, b["Neck"], 10, 6)
    geo.ellipsoid((0, 2.12, -1.02), (0.32, 0.37, 0.42), 0, b["Head"], 10, 7)
    geo.ellipsoid((0, 1.99, -1.34), (0.235, 0.185, 0.34), 2, b["Head"], 9, 5)
    geo.ellipsoid((0, 1.82, -1.29), (0.225, 0.105, 0.28), 1, b["Jaw"], 9, 5)
    for side in (-1, 1):
        geo.ellipsoid((side * 0.245, 2.19, -1.28), (0.064, 0.048, 0.035), 5, b["Head"], 8, 5)
        geo.ellipsoid((side * 0.245, 2.19, -1.314), (0.027, 0.024, 0.015), 6, b["Head"], 7, 4)
        geo.ellipsoid((side * 0.13, 1.37, -0.67), (0.13, 0.18, 0.09), 4, b["Chest"], 8, 5)
        # Flat overlapping ribs and hip plates create a deliberate, recognizable spine line.
        for i in range(3):
            z = -0.30 + 0.27 * i
            geo.ellipsoid((side * 0.48, 1.20, z), (0.15, 0.17, 0.25), 8 if i % 2 == 0 else 1, b["Chest"], 7, 4)
        geo.ellipsoid((side * 0.46, 1.18, 0.59), (0.18, 0.27, 0.34), 0, b["Pelvis"], 8, 5)
        # Split antler rack: forked, uneven prongs deliberately avoid a mirrored crown silhouette.
        base = (side * 0.16, 2.38, -0.98)
        fork = (side * 0.30, 2.69, -1.02)
        crown = (side * 0.48, 2.88, -1.03)
        geo.tapered(base, fork, 0.095, 0.070, 2, b["Head"], 7)
        geo.tapered(fork, crown, 0.070, 0.025, 2, b["Head"], 7)
        outer_tip = (side * 0.63, 2.67, -0.96)
        geo.tapered(fork, outer_tip, 0.060, 0.022, 2, b["Head"], 7)
        inner_tip = (side * 0.30, 2.91, -0.92)
        geo.tapered((side * 0.22, 2.59, -0.96), inner_tip, 0.050, 0.018, 2, b["Head"], 7)
        # Shaggy shoulder moss and joint plates mark the animal's habitat.
        geo.ellipsoid((side * 0.52, 1.50, -0.51), (0.18, 0.20, 0.33), 3, b["Chest"], 8, 5)
    # Blackthorn ridge spikes trail from the nape to the hips.
    for i, z in enumerate((-0.62, -0.26, 0.12, 0.50, 0.82)):
        y = 1.70 if i < 2 else 1.57
        geo.tapered((0, y, z), (0, y + 0.25 + 0.04 * (i % 2), z + 0.10), 0.105, 0.012, 2 if i % 2 else 8, b["Chest"] if i < 3 else b["Pelvis"], 6)
    # Uneven draped roots and a heavy tail keep the silhouette organic, not armoured.
    geo.tapered((0, 1.25, 0.92), (0.02, 0.96, 1.30), 0.18, 0.13, 1, b["Tail"], 8)
    geo.tapered((0.02, 0.96, 1.30), (0.08, 0.78, 1.63), 0.13, 0.035, 3, b["TailTip"], 7)
    geo.ellipsoid((0, 1.34, -0.76), (0.19, 0.20, 0.07), 7, b["Chest"], 8, 5)
    for side, upper, shin, paw, x, z, rear in [
        (-1, "ForeLeg_L", "ForeShin_L", "ForePaw_L", -0.43, -0.43, False),
        (1, "ForeLeg_R", "ForeShin_R", "ForePaw_R", 0.43, -0.43, False),
        (-1, "HindLeg_L", "HindShin_L", "HindPaw_L", -0.40, 0.31, True),
        (1, "HindLeg_R", "HindShin_R", "HindPaw_R", 0.40, 0.31, True),
    ]:
        top = 1.22 if not rear else 1.18
        knee = 0.70 if not rear else 0.72
        foot_top = 0.40
        geo.tapered((x, top, z), (x, knee, z - 0.02), 0.19 if not rear else 0.22, 0.14, 1, b[upper], 8)
        geo.tapered((x, knee, z - 0.02), (x, foot_top, z - 0.06), 0.14, 0.105, 0, b[shin], 8)
        geo.ellipsoid((x, 0.25, z - 0.17), (0.17, 0.14, 0.27), 0, b[paw], 8, 5)
        for claw in (-1, 0, 1):
            geo.tapered((x + claw * 0.095, 0.21, z - 0.31), (x + claw * 0.10, 0.12, z - 0.47), 0.055, 0.006, 2, b[paw], 6)
        geo.ellipsoid((x, 0.49, z - 0.03), (0.155, 0.09, 0.17), 3, b[shin], 8, 4)
    return bones


def make_bride(geo: Geometry) -> list[tuple[str, int, tuple[float, float, float]]]:
    bones = [
        ("Root", -1, (0, 0, 0)), ("Pelvis", 0, (0, 1.02, 0)), ("Spine", 1, (0, 0.32, 0)),
        ("Chest", 2, (0, 0.41, 0)), ("Neck", 3, (0, 0.20, 0)), ("Head", 4, (0, 0.47, 0)),
        ("Arm_L", 3, (-0.27, 0.06, 0)), ("Forearm_L", 6, (-0.36, -0.36, -0.02)), ("Hand_L", 7, (-0.20, -0.30, -0.02)),
        ("Arm_R", 3, (0.27, 0.06, 0)), ("Forearm_R", 9, (0.36, -0.36, -0.02)), ("Hand_R", 10, (0.20, -0.30, -0.02)),
        ("Skirt_L", 1, (-0.18, -0.12, 0)), ("Skirt_R", 1, (0.18, -0.12, 0)),
        ("Veil_L", 4, (-0.12, 0.06, 0.12)), ("Veil_R", 4, (0.12, 0.06, 0.12)),
        ("SashTail", 1, (0, 0.08, 0.26)), ("CrownBell_L", 5, (-0.30, 0.40, 0)), ("CrownBell_R", 5, (0.30, 0.40, 0)),
    ]
    b = {entry[0]: i for i, entry in enumerate(bones)}
    # Long drowned dress, with raised ribs and layered notched hems.
    geo.ellipsoid((0, 1.64, 0), (0.29, 0.47, 0.19), 0, b["Chest"], 10, 6)
    geo.tapered((0, 1.32, 0), (0, 1.10, 0.02), 0.24, 0.32, 3, b["Spine"], 8)
    geo.tapered((0, 1.10, 0.02), (0, 0.18, 0.08), 0.31, 0.64, 0, b["Pelvis"], 12)
    geo.tapered((0, 1.13, 0.03), (0, 0.16, 0.08), 0.28, 0.62, 1, b["Skirt_L"], 10)
    # Triangular mourning panels make alternating long and torn lengths instead of a smooth cone.
    for i in range(9):
        angle = math.tau * i / 9
        x = math.sin(angle)
        z = math.cos(angle)
        upper = (x * 0.24, 1.08 - 0.06 * (i % 2), z * 0.12)
        lower = (x * (0.47 + 0.06 * (i % 3)), 0.12 + 0.10 * (i % 3 == 0), z * (0.32 + 0.05 * (i % 2)))
        geo.tapered(upper, lower, 0.15, 0.015, 1 if i % 2 == 0 else 8, b["Skirt_L"] if i % 2 == 0 else b["Skirt_R"], 5)
    # Thin ghostly shoulder mantle and inner throat lantern.
    geo.ellipsoid((0, 1.99, 0.02), (0.43, 0.20, 0.25), 1, b["Chest"], 9, 5)
    geo.ellipsoid((0, 1.68, -0.205), (0.105, 0.17, 0.055), 4, b["Chest"], 8, 5)
    geo.ellipsoid((0, 2.42, 0), (0.235, 0.30, 0.20), 2, b["Head"], 10, 7)
    # Smooth, unsettling funeral mask; dark hollows, a hairline crack, no painted smile.
    for side in (-1, 1):
        geo.ellipsoid((side * 0.088, 2.45, -0.185), (0.047, 0.056, 0.028), 5, b["Head"], 7, 4)
        geo.ellipsoid((side * 0.088, 2.45, -0.207), (0.022, 0.026, 0.012), 4, b["Head"], 7, 4)
    geo.tapered((0.035, 2.65, -0.181), (-0.028, 2.48, -0.210), 0.012, 0.006, 3, b["Head"], 5)
    # Reed wedding crown: broken halo with four uneven reeds and dangling bronze bells.
    crown_points = []
    for i in range(12):
        a = math.tau * i / 12
        crown_points.append((0.25 * math.cos(a), 2.69 + 0.045 * math.sin(a), 0.17 * math.sin(a)))
    for i in range(11):
        geo.tapered(crown_points[i], crown_points[i + 1], 0.025, 0.020, 3, b["Head"], 5)
    reed_ends = [(-0.40, 2.94, 0.04), (-0.20, 3.13, 0.02), (0.13, 3.03, -0.02), (0.37, 2.90, 0.04)]
    for i, endpoint in enumerate(reed_ends):
        start = (-0.18 + i * 0.12, 2.67, 0.0)
        mid = ((start[0] + endpoint[0]) * 0.5 + (0.045 if i % 2 else -0.045), (start[1] + endpoint[1]) * 0.5, endpoint[2])
        geo.tapered(start, mid, 0.037, 0.025, 3, b["Head"], 6)
        geo.tapered(mid, endpoint, 0.025, 0.007, 2, b["Head"], 6)
    for side in (-1, 1):
        geo.ellipsoid((side * 0.32, 2.82, 0.01), (0.06, 0.075, 0.055), 6, b["CrownBell_L"] if side < 0 else b["CrownBell_R"], 8, 5)
        geo.tapered((side * 0.32, 2.78, 0.01), (side * 0.34, 2.62, 0.01), 0.012, 0.006, 3, b["CrownBell_L"] if side < 0 else b["CrownBell_R"], 5)
    # Reaching sleeves, thin wrists, and distinct hooked fingers.
    for side, arm, forearm, hand in [(-1, "Arm_L", "Forearm_L", "Hand_L"), (1, "Arm_R", "Forearm_R", "Hand_R")]:
        geo.tapered((side * 0.31, 2.10, 0), (side * 0.61, 1.73, -0.04), 0.18, 0.14, 0, b[arm], 8)
        geo.tapered((side * 0.61, 1.73, -0.04), (side * 0.79, 1.38, -0.10), 0.14, 0.095, 1, b[forearm], 8)
        geo.tapered((side * 0.79, 1.39, -0.10), (side * 0.83, 1.21, -0.12), 0.085, 0.06, 7, b[hand], 7)
        for finger in range(3):
            dx = side * (0.78 + finger * 0.045)
            geo.tapered((dx, 1.20, -0.14), (dx + side * 0.035, 1.06 - finger * 0.02, -0.18), 0.025, 0.004, 7, b[hand], 5)
    # Back veil and sash flare in the idle/attack clips; doubled facets avoid disappearing in-game.
    geo.ribbon([(0, 2.68, 0.18), (-0.03, 2.25, 0.33), (0.06, 1.72, 0.42), (-0.04, 1.20, 0.46), (0.12, 0.47, 0.52)], 0.26, 1, b["Veil_L"])
    geo.ribbon([(0.04, 2.63, 0.18), (0.18, 2.26, 0.35), (0.12, 1.71, 0.45), (0.23, 1.12, 0.52), (0.04, 0.37, 0.58)], 0.21, 8, b["Veil_R"])
    geo.ribbon([(0, 1.17, 0.18), (-0.12, 0.90, 0.47), (0.08, 0.62, 0.78), (-0.02, 0.34, 1.02)], 0.13, 8, b["SashTail"])
    return bones


def make_warden(geo: Geometry) -> list[tuple[str, int, tuple[float, float, float]]]:
    bones = [
        ("Root", -1, (0, 0, 0)), ("Pelvis", 0, (0, 1.02, 0)), ("Spine", 1, (0, 0.30, 0)),
        ("Chest", 2, (0, 0.44, 0)), ("Neck", 3, (0, 0.29, 0)), ("Head", 4, (0, 0.18, 0)),
        ("Arm_L", 3, (-0.55, 0.40, 0)), ("Forearm_L", 6, (-0.04, -0.47, -0.03)), ("Hand_L", 7, (0, -0.61, -0.06)),
        ("Arm_R", 3, (0.55, 0.40, 0)), ("Forearm_R", 9, (0.04, -0.47, -0.03)), ("Hand_R", 10, (0, -0.61, -0.06)),
        ("Thigh_L", 1, (-0.28, 0.03, 0.03)), ("Calf_L", 12, (0, -0.48, 0.02)), ("Foot_L", 13, (0, -0.41, -0.08)),
        ("Thigh_R", 1, (0.28, 0.03, 0.03)), ("Calf_R", 15, (0, -0.48, 0.02)), ("Foot_R", 16, (0, -0.41, -0.08)),
        ("HammerHead", 11, (0.13, -0.59, -0.11)),
    ]
    b = {entry[0]: i for i, entry in enumerate(bones)}
    # Broad, forward-weighted torso under the signature segmented furnace breastplate.
    geo.ellipsoid((0, 1.70, 0), (0.63, 0.58, 0.38), 0, b["Chest"], 10, 7)
    geo.ellipsoid((0, 1.20, 0.04), (0.50, 0.32, 0.34), 8, b["Spine"], 9, 5)
    geo.ellipsoid((0, 1.14, -0.02), (0.47, 0.13, 0.38), 6, b["Pelvis"], 9, 5)
    geo.ellipsoid((0, 1.77, -0.37), (0.38, 0.39, 0.10), 5, b["Chest"], 9, 6)
    geo.ellipsoid((0, 1.78, -0.47), (0.20, 0.23, 0.045), 4, b["Chest"], 10, 6)
    # Five raised heat slats over a bright furnace lens; the open lower gap is deliberate.
    for i in range(5):
        x = (i - 2) * 0.085
        geo.box((x, 1.79, -0.525), (0.028, 0.34, 0.025), 1, b["Chest"])
    for y in (1.54, 1.98):
        geo.box((0, y, -0.526), (0.40, 0.035, 0.028), 3, b["Chest"])
    geo.ellipsoid((0, 1.78, -0.56), (0.055, 0.07, 0.027), 4, b["Chest"], 8, 5)
    # Stacked chest plates, etched oath lines and rivets, built as overlapping hard facets.
    for i in range(3):
        y = 2.12 - i * 0.22
        width = 0.86 - i * 0.08
        geo.box((0, y, -0.36), (width, 0.15, 0.12), 1 if i != 1 else 8, b["Chest"])
        for side in (-1, 1):
            geo.ellipsoid((side * (width * 0.43), y, -0.435), (0.037, 0.037, 0.025), 7, b["Chest"], 7, 4)
    geo.box((0, 1.91, -0.45), (0.09, 0.31, 0.04), 3, b["Chest"])
    # Head is a furnace bucket helm, not a human face: slit, brow, vent fins, broken crown.
    geo.ellipsoid((0, 2.70, 0.01), (0.32, 0.34, 0.30), 0, b["Head"], 9, 6)
    geo.box((0, 2.54, -0.25), (0.50, 0.21, 0.18), 1, b["Head"])
    geo.box((0, 2.58, -0.35), (0.29, 0.055, 0.03), 5, b["Head"])
    geo.box((0, 2.58, -0.372), (0.19, 0.022, 0.018), 4, b["Head"])
    geo.box((0, 2.94, -0.04), (0.39, 0.085, 0.33), 3, b["Head"])
    for side in (-1, 1):
        geo.tapered((side * 0.19, 2.96, 0.0), (side * 0.42, 3.19, 0.05), 0.085, 0.015, 2, b["Head"], 7)
        geo.box((side * 0.27, 2.65, -0.23), (0.14, 0.41, 0.14), 8, b["Head"])
        # furnace vents behind the crown release a hint of ember light.
        geo.box((side * 0.15, 2.92, 0.26), (0.045, 0.22, 0.03), 4, b["Head"])
    # Massive split pauldrons: six angular tiles and rivets each.
    for side, arm in [(-1, "Arm_L"), (1, "Arm_R")]:
        geo.ellipsoid((side * 0.60, 2.21, 0.02), (0.38, 0.31, 0.38), 1, b[arm], 9, 6)
        geo.box((side * 0.67, 2.15, -0.27), (0.36, 0.24, 0.16), 3, b[arm])
        for i in range(3):
            geo.tapered((side * (0.39 + i * 0.17), 2.40, 0.02), (side * (0.45 + i * 0.18), 2.59, 0.05), 0.095, 0.013, 2, b[arm], 6)
        # Arms and flanged gauntlets articulate separately from the torso.
        geo.tapered((side * 0.62, 2.13, 0.02), (side * 0.68, 1.64, -0.01), 0.23, 0.19, 0, b[arm], 8)
        geo.ellipsoid((side * 0.68, 1.61, -0.02), (0.24, 0.24, 0.22), 1, b["Forearm_L"] if side < 0 else b["Forearm_R"], 8, 5)
        geo.tapered((side * 0.68, 1.58, -0.02), (side * 0.72, 1.17, -0.07), 0.19, 0.17, 8, b["Forearm_L"] if side < 0 else b["Forearm_R"], 8)
        geo.box((side * 0.72, 1.06, -0.12), (0.28, 0.25, 0.30), 0, b["Hand_L"] if side < 0 else b["Hand_R"])
        for claw in (-1, 0, 1):
            geo.tapered((side * 0.72 + claw * 0.09, 1.01, -0.24), (side * 0.72 + claw * 0.10, 0.88, -0.38), 0.055, 0.008, 2, b["Hand_L"] if side < 0 else b["Hand_R"], 6)
    # Heavy greaves, broad boots and split knee guards.
    for side, thigh, calf, foot, x in [(-1, "Thigh_L", "Calf_L", "Foot_L", -0.28), (1, "Thigh_R", "Calf_R", "Foot_R", 0.28)]:
        geo.tapered((x, 1.04, 0.03), (x, 0.59, 0.03), 0.28, 0.24, 8, b[thigh], 8)
        geo.box((x, 0.78, -0.22), (0.36, 0.32, 0.15), 1, b[thigh])
        geo.ellipsoid((x, 0.57, -0.02), (0.25, 0.20, 0.25), 3, b[calf], 8, 5)
        geo.tapered((x, 0.54, 0.02), (x, 0.16, 0.0), 0.21, 0.18, 0, b[calf], 8)
        geo.box((x, 0.38, -0.20), (0.36, 0.34, 0.18), 1, b[calf])
        geo.box((x, 0.17, -0.19), (0.43, 0.18, 0.55), 0, b[foot])
        geo.box((x, 0.23, -0.47), (0.46, 0.055, 0.12), 3, b[foot])
    # Forge maul, built as a broad double wedge and locked to the hammer hand.
    geo.tapered((0.72, 1.16, -0.14), (0.72, 0.53, -0.20), 0.055, 0.042, 6, b["Hand_R"], 7)
    geo.box((0.72, 0.49, -0.20), (0.76, 0.43, 0.50), 1, b["HammerHead"])
    geo.box((0.72, 0.49, -0.475), (0.58, 0.28, 0.06), 3, b["HammerHead"])
    geo.box((0.72, 0.49, 0.075), (0.58, 0.28, 0.06), 3, b["HammerHead"])
    for x in (0.45, 0.99):
        geo.ellipsoid((x, 0.49, -0.52), (0.04, 0.05, 0.03), 7, b["HammerHead"], 7, 4)
    return bones


def _q(axis: str, angle: float):
    s, c = math.sin(angle * 0.5), math.cos(angle * 0.5)
    return {"x": (s, 0.0, 0.0, c), "y": (0.0, s, 0.0, c), "z": (0.0, 0.0, s, c)}[axis]


def build_animation(name: str, duration: float, tracks):
    times = [duration * t for t in SAMPLE_TIMES]
    input_acc = ("times", struct.pack("<5f", *times), 5126, 5, "SCALAR", None, [0.0], [duration])
    samplers, channels = [], []
    return {"name": name, "duration": duration, "tracks": tracks, "input": input_acc, "samplers": samplers, "channels": channels}


def encode_gltf(asset_name: str, materials, bones, geo: Geometry, animation_specs) -> bytes:
    blob = bytearray()
    views, accessors = [], []

    def add_accessor(data: bytes, component: int, count: int, kind: str, target: int | None = None, minimum=None, maximum=None):
        while len(blob) % 4:
            blob.append(0)
        offset = len(blob)
        blob.extend(data)
        view = {"buffer": 0, "byteOffset": offset, "byteLength": len(data)}
        if target is not None:
            view["target"] = target
        views.append(view)
        accessor = {"bufferView": len(views) - 1, "componentType": component, "count": count, "type": kind}
        if minimum is not None:
            accessor["min"] = minimum
        if maximum is not None:
            accessor["max"] = maximum
        accessors.append(accessor)
        return len(accessors) - 1

    primitives = []
    for material, group in geo.groups.items():
        if not group["idx"]:
            continue
        positions, normals, uvs = group["p"], group["n"], group["uv"]
        p_min = [min(positions[i::3]) for i in range(3)]
        p_max = [max(positions[i::3]) for i in range(3)]
        pos_acc = add_accessor(struct.pack("<%sf" % len(positions), *positions), 5126, len(positions) // 3, "VEC3", 34962, p_min, p_max)
        norm_acc = add_accessor(struct.pack("<%sf" % len(normals), *normals), 5126, len(normals) // 3, "VEC3", 34962)
        uv_acc = add_accessor(struct.pack("<%sf" % len(uvs), *uvs), 5126, len(uvs) // 2, "VEC2", 34962)
        joint_acc = add_accessor(struct.pack("<%sH" % len(group["j"]), *group["j"]), 5123, len(group["j"]) // 4, "VEC4", 34962)
        weight_acc = add_accessor(struct.pack("<%sf" % len(group["w"]), *group["w"]), 5126, len(group["w"]) // 4, "VEC4", 34962)
        index_acc = add_accessor(struct.pack("<%sH" % len(group["idx"]), *group["idx"]), 5123, len(group["idx"]), "SCALAR", 34963, [min(group["idx"])], [max(group["idx"])])
        primitives.append({"attributes": {"POSITION": pos_acc, "NORMAL": norm_acc, "TEXCOORD_0": uv_acc, "JOINTS_0": joint_acc, "WEIGHTS_0": weight_acc}, "indices": index_acc, "material": material, "mode": 4})

    nodes = [{"name": asset_name, "children": [1, 2]}, {"name": asset_name + "_SkinnedMesh", "mesh": 0, "skin": 0}, {"name": asset_name + "_Rig", "children": [3]}]
    for i, (name, parent, pos) in enumerate(bones):
        node = {"name": name, "translation": list(pos)}
        children = [j + 3 for j, (_, p, _) in enumerate(bones) if p == i]
        if children:
            node["children"] = children
        nodes.append(node)
    global_positions = []
    for _, parent, pos in bones:
        if parent < 0:
            global_positions.append(pos)
        else:
            p = global_positions[parent]
            global_positions.append((p[0] + pos[0], p[1] + pos[1], p[2] + pos[2]))
    inverse = []
    for x, y, z in global_positions:
        inverse.extend((1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, -x, -y, -z, 1))
    ibm_acc = add_accessor(struct.pack("<%sf" % len(inverse), *inverse), 5126, len(bones), "MAT4")
    bone_index = {name: i + 3 for i, (name, _, _) in enumerate(bones)}
    animations = []
    for animation_name, duration, tracks in animation_specs:
        times = [duration * t for t in SAMPLE_TIMES]
        input_acc = add_accessor(struct.pack("<5f", *times), 5126, 5, "SCALAR", None, [0.0], [duration])
        samplers, channels = [], []
        for bone_name, axis, values in tracks:
            rotations = [_q(axis, value) for value in values]
            output_acc = add_accessor(struct.pack("<%sf" % (4 * len(rotations)), *(v for q in rotations for v in q)), 5126, len(rotations), "VEC4")
            samplers.append({"input": input_acc, "output": output_acc, "interpolation": "LINEAR"})
            channels.append({"sampler": len(samplers) - 1, "target": {"node": bone_index[bone_name], "path": "rotation"}})
        animations.append({"name": animation_name, "samplers": samplers, "channels": channels})
    gltf = {
        "asset": {"version": "2.0", "generator": "The Ashen Crown original boss model tool"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": nodes,
        "meshes": [{"name": asset_name + "_Mesh", "primitives": primitives}],
        "materials": materials,
        "skins": [{"name": asset_name + "_Skin", "inverseBindMatrices": ibm_acc, "skeleton": 2, "joints": [i + 3 for i in range(len(bones))]}],
        "animations": animations,
        "buffers": [{"byteLength": len(blob)}],
        "bufferViews": views,
        "accessors": accessors,
    }
    json_bytes = json.dumps(gltf, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    json_bytes += b" " * ((4 - len(json_bytes) % 4) % 4)
    binary = bytes(blob) + b"\0" * ((4 - len(blob) % 4) % 4)
    total = 12 + 8 + len(json_bytes) + 8 + len(binary)
    return struct.pack("<4sII", b"glTF", 2, total) + struct.pack("<I4s", len(json_bytes), b"JSON") + json_bytes + struct.pack("<I4s", len(binary), b"BIN\0") + binary


def boss_specs():
    return [
        ("root_eater", "Root-Eater", make_root_eater, [
            ("idle", 2.4, [("Chest", "x", [0.00, -0.015, 0.00, 0.015, 0.00]), ("Head", "z", [-0.015, 0.0, 0.015, 0.0, -0.015]), ("TailTip", "x", [-0.10, -0.02, 0.12, 0.02, -0.10])]),
            ("walk", 0.92, [("ForeLeg_L", "x", [-0.42, 0.0, 0.42, 0.0, -0.42]), ("ForeLeg_R", "x", [0.42, 0.0, -0.42, 0.0, 0.42]), ("HindLeg_L", "x", [0.35, 0.0, -0.35, 0.0, 0.35]), ("HindLeg_R", "x", [-0.35, 0.0, 0.35, 0.0, -0.35]), ("Head", "x", [0.0, -0.025, -0.04, -0.025, 0.0])]),
            ("attack", 0.82, [("Neck", "x", [0.0, -0.12, 0.34, 0.12, 0.0]), ("Head", "x", [0.0, -0.22, 0.45, 0.18, 0.0]), ("Jaw", "x", [0.0, -0.12, -0.42, -0.18, 0.0]), ("ForeLeg_L", "x", [0.0, -0.15, -0.76, -0.30, 0.0]), ("ForeLeg_R", "x", [0.0, -0.15, -0.76, -0.30, 0.0])]),
            ("hit", 0.38, [("Chest", "x", [0.0, 0.12, 0.24, 0.08, 0.0]), ("Head", "z", [0.0, 0.12, -0.18, -0.05, 0.0]), ("ForeLeg_L", "x", [0.0, -0.12, -0.16, 0.0, 0.0])]),
            ("death", 1.25, [("Chest", "z", [0.0, -0.10, -0.42, -0.82, -0.96]), ("Neck", "x", [0.0, -0.08, -0.20, -0.33, -0.35]), ("Head", "x", [0.0, 0.08, 0.18, 0.28, 0.30]), ("ForeLeg_L", "x", [0.0, -0.20, -0.48, -0.63, -0.65]), ("ForeLeg_R", "x", [0.0, -0.20, -0.48, -0.63, -0.65]), ("HindLeg_L", "x", [0.0, 0.10, 0.28, 0.42, 0.44]), ("HindLeg_R", "x", [0.0, 0.10, 0.28, 0.42, 0.44])]),
        ]),
        ("bride_of_reeds", "BrideOfReeds", make_bride, [
            ("idle", 3.0, [("Spine", "z", [0.0, -0.018, 0.0, 0.018, 0.0]), ("Head", "y", [-0.025, 0.0, 0.025, 0.0, -0.025]), ("Veil_L", "x", [-0.07, 0.02, 0.08, 0.02, -0.07]), ("Veil_R", "x", [0.06, 0.0, -0.08, 0.0, 0.06]), ("SashTail", "z", [-0.08, 0.0, 0.07, 0.0, -0.08])]),
            ("walk", 1.1, [("Skirt_L", "x", [-0.10, 0.02, 0.12, 0.02, -0.10]), ("Skirt_R", "x", [0.10, -0.02, -0.12, -0.02, 0.10]), ("Veil_L", "z", [0.0, 0.12, 0.03, -0.12, 0.0]), ("Veil_R", "z", [0.0, -0.10, 0.02, 0.10, 0.0])]),
            ("attack", 1.0, [("Spine", "x", [0.0, -0.08, -0.18, 0.05, 0.0]), ("Arm_L", "z", [0.0, -0.20, -0.82, -0.40, 0.0]), ("Arm_R", "z", [0.0, 0.20, 0.82, 0.40, 0.0]), ("Forearm_L", "x", [0.0, -0.30, -0.65, -0.22, 0.0]), ("Forearm_R", "x", [0.0, -0.30, -0.65, -0.22, 0.0]), ("Head", "x", [0.0, 0.04, -0.18, -0.05, 0.0]), ("Veil_L", "x", [0.0, 0.15, 0.52, -0.12, 0.0]), ("Veil_R", "x", [0.0, 0.18, 0.60, -0.08, 0.0])]),
            ("hit", 0.36, [("Spine", "x", [0.0, -0.10, -0.24, -0.08, 0.0]), ("Head", "z", [0.0, 0.10, 0.18, 0.04, 0.0]), ("Arm_L", "z", [0.0, -0.12, -0.25, -0.08, 0.0]), ("Arm_R", "z", [0.0, 0.12, 0.25, 0.08, 0.0]), ("Veil_L", "x", [0.0, -0.18, -0.32, -0.08, 0.0]), ("Veil_R", "x", [0.0, 0.18, 0.32, 0.08, 0.0])]),
            ("death", 1.35, [("Spine", "x", [0.0, -0.12, -0.34, -0.72, -0.84]), ("Head", "x", [0.0, 0.08, 0.18, 0.28, 0.30]), ("Arm_L", "z", [0.0, -0.24, -0.54, -0.82, -0.90]), ("Arm_R", "z", [0.0, 0.24, 0.54, 0.82, 0.90]), ("Veil_L", "x", [0.0, -0.25, -0.55, -0.80, -0.88]), ("Veil_R", "x", [0.0, 0.25, 0.55, 0.80, 0.88]), ("SashTail", "z", [0.0, -0.16, -0.38, -0.60, -0.62])]),
        ]),
        ("furnace_warden", "FurnaceWarden", make_warden, [
            ("idle", 2.5, [("Chest", "x", [0.0, -0.018, 0.0, 0.018, 0.0]), ("Head", "y", [-0.012, 0.0, 0.012, 0.0, -0.012]), ("Arm_L", "x", [0.0, -0.025, 0.0, 0.025, 0.0])]),
            ("walk", 0.84, [("Thigh_L", "x", [-0.28, 0.0, 0.28, 0.0, -0.28]), ("Thigh_R", "x", [0.28, 0.0, -0.28, 0.0, 0.28]), ("Arm_L", "x", [0.20, 0.0, -0.20, 0.0, 0.20]), ("Arm_R", "x", [-0.20, 0.0, 0.20, 0.0, -0.20])]),
            ("attack", 1.05, [("Spine", "z", [0.0, -0.12, 0.20, 0.12, 0.0]), ("Arm_R", "x", [0.0, 0.85, 1.12, 0.26, 0.0]), ("Forearm_R", "x", [0.0, -0.10, -0.65, -0.38, 0.0]), ("HammerHead", "x", [0.0, -0.18, -0.52, -0.18, 0.0]), ("Arm_L", "x", [0.0, -0.16, -0.28, 0.0, 0.0]), ("Head", "z", [0.0, 0.0, -0.08, 0.04, 0.0])]),
            ("hit", 0.40, [("Chest", "z", [0.0, -0.08, -0.18, -0.05, 0.0]), ("Head", "x", [0.0, -0.10, -0.18, -0.04, 0.0]), ("Arm_L", "x", [0.0, -0.12, -0.22, -0.06, 0.0])]),
            ("death", 1.45, [("Spine", "z", [0.0, -0.10, -0.35, -0.72, -0.86]), ("Head", "x", [0.0, -0.08, -0.16, -0.22, -0.25]), ("Arm_R", "x", [0.0, 0.45, 0.75, 1.10, 1.18]), ("Arm_L", "x", [0.0, -0.20, -0.42, -0.62, -0.68]), ("Thigh_L", "x", [0.0, 0.10, 0.28, 0.44, 0.48]), ("Thigh_R", "x", [0.0, 0.10, 0.28, 0.44, 0.48])]),
        ]),
    ]


def main() -> None:
    CHARACTERS.mkdir(parents=True, exist_ok=True)
    for key, gltf_name, builder, animations in boss_specs():
        materials = materials_for(key)
        geo = Geometry(len(materials))
        bones = builder(geo)
        data = encode_gltf(gltf_name, materials, bones, geo, animations)
        path = CHARACTERS / (key + "_boss.glb")
        path.write_bytes(data)
        print(f"Wrote {path.name}: {len(data):,} bytes, {len(bones)} joints, {len(animations)} clips, {len(geo.groups)} material slots")


if __name__ == "__main__":
    main()
