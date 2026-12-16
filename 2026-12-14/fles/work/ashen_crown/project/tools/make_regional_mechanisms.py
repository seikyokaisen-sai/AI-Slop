"""Generate original low-poly regional mechanisms as animated, textured GLBs.

The meshes are art assets. Gameplay should provide the collision, interaction
state, and any vertical travel; the GLB animations are readable authored motion
for the mechanism's visible moving parts.
"""
from __future__ import annotations

import json
import math
import random
import struct
import sys
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "world_assets" / "mechanisms"
sys.path.insert(0, str(Path(__file__).resolve().parent))
import make_boss_models as riglib

SAMPLES = (0.0, .25, .5, .75, 1.0)


def _mat(name, color, metallic=0.0, roughness=.86, emission=None):
    result = {"name": name, "pbrMetallicRoughness": {"baseColorFactor": [*color, 1.0], "metallicFactor": metallic, "roughnessFactor": roughness}}
    if emission:
        result["emissiveFactor"] = list(emission)
    return result


def _png_chunk(kind: bytes, data: bytes) -> bytes:
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data) & 0xFFFFFFFF)


def _texture_png(seed: int, style: str) -> bytes:
    """A small tile-friendly weathering atlas with grain, cut-stone seams, or iron scuffs."""
    rng = random.Random(seed)
    w = h = 128
    rows = []
    for y in range(h):
        row = bytearray([0])
        for x in range(w):
            noise = rng.randrange(-10, 11)
            if style == "wood":
                grain = math.sin(math.tau * (y / 13.0 + math.sin(math.tau * x / 71.0) * .06)) * 13
                fleck = -20 if (x % 43 in (0, 1) and y % 31 in (4, 5, 6)) else 0
                value = max(48, min(232, int(166 + grain + fleck + noise)))
            elif style == "stone":
                seam = -43 if (x % 32 in (0, 1) or y % 24 in (0, 1)) else 0
                vein = math.sin(math.tau * (x / 49.0 + y / 73.0)) * 7
                value = max(45, min(236, int(174 + seam + vein + noise)))
            else:
                scratch = -34 if ((x * 7 + y * 13) % 89 in (0, 1)) else 0
                brush = math.sin(math.tau * (x / 23.0 + math.sin(math.tau * y / 57.0) * .09)) * 6
                value = max(54, min(239, int(182 + scratch + brush + noise)))
            row.extend((value, value, value, 255))
        rows.append(bytes(row))
    raw = b"".join(rows)
    header = struct.pack(">2I5B", w, h, 8, 6, 0, 0, 0)
    return b"\x89PNG\r\n\x1a\n" + _png_chunk(b"IHDR", header) + _png_chunk(b"IDAT", zlib.compress(raw, 8)) + _png_chunk(b"IEND", b"")


def _embed_texture(glb: bytes, image: bytes, image_name: str) -> bytes:
    magic, version, _ = struct.unpack_from("<4sII", glb, 0)
    if magic != b"glTF" or version != 2:
        raise ValueError("Expected a GLB 2.0 payload")
    json_len, json_type = struct.unpack_from("<I4s", glb, 12)
    if json_type != b"JSON":
        raise ValueError("Expected the JSON chunk first")
    doc = json.loads(glb[20:20 + json_len].decode("utf-8").rstrip(" \0"))
    bin_at = 20 + json_len
    bin_len, bin_type = struct.unpack_from("<I4s", glb, bin_at)
    if bin_type != b"BIN\0":
        raise ValueError("Expected a binary chunk")
    binary = bytearray(glb[bin_at + 8:bin_at + 8 + bin_len])
    while len(binary) % 4:
        binary.append(0)
    image_offset = len(binary)
    binary.extend(image)
    view_index = len(doc["bufferViews"])
    doc["bufferViews"].append({"buffer": 0, "byteOffset": image_offset, "byteLength": len(image), "mimeType": "image/png"})
    doc["images"] = [{"name": image_name, "bufferView": view_index, "mimeType": "image/png"}]
    doc["samplers"] = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}]
    doc["textures"] = [{"sampler": 0, "source": 0}]
    for material in doc["materials"]:
        material.setdefault("pbrMetallicRoughness", {})["baseColorTexture"] = {"index": 0}
    doc["buffers"][0]["byteLength"] = len(binary)
    json_chunk = json.dumps(doc, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    json_chunk += b" " * ((4 - len(json_chunk) % 4) % 4)
    binary_bytes = bytes(binary) + b"\0" * ((4 - len(binary) % 4) % 4)
    total = 12 + 8 + len(json_chunk) + 8 + len(binary_bytes)
    return struct.pack("<4sII", b"glTF", 2, total) + struct.pack("<I4s", len(json_chunk), b"JSON") + json_chunk + struct.pack("<I4s", len(binary_bytes), b"BIN\0") + binary_bytes


def _box_rot(geo, center, size, material, bone, rx=0.0, ry=0.0, rz=0.0):
    cx, cy, cz = center
    sx, sy, sz = (v * .5 for v in size)
    cr, sr = math.cos(rx), math.sin(rx)
    cp, sp = math.cos(ry), math.sin(ry)
    cyaw, syaw = math.cos(rz), math.sin(rz)

    def tr(p):
        x, y, z = p
        y, z = y * cr - z * sr, y * sr + z * cr
        x, z = x * cp + z * sp, -x * sp + z * cp
        x, y = x * cyaw - y * syaw, x * syaw + y * cyaw
        return (x + cx, y + cy, z + cz)

    corners = [
        (-sx,-sy,-sz),(sx,-sy,-sz),(sx,sy,-sz),(-sx,sy,-sz),
        (-sx,-sy,sz),(sx,-sy,sz),(sx,sy,sz),(-sx,sy,sz),
    ]
    p = [tr(v) for v in corners]
    faces = [(0,1,2,3),(5,4,7,6),(4,0,3,7),(1,5,6,2),(3,2,6,7),(4,5,1,0)]
    for a,b,c,d in faces:
        geo.quad(material,bone,p[a],p[b],p[c],p[d])


def _beam(geo, a, b, thickness, material, bone, sides=6):
    geo.tapered(a,b,thickness,thickness,material,bone,sides)


def _materials(style: str):
    if style == "mill":
        return [
            _mat("Weathered oak framing · grain atlas",(.52,.34,.18),0,.92),
            _mat("Fresh cut paddle edges",(.67,.47,.26),0,.89),
            _mat("Aged black iron",(.22,.25,.24),.58,.71),
            _mat("Millstone footings",(.34,.35,.31),0,.98),
            _mat("Copper bearing caps",(.54,.34,.14),.62,.52),
        ]
    if style == "sluice":
        return [
            _mat("Peat-dark oak",(.29,.25,.17),0,.97),
            _mat("Tide-polished iron",(.27,.35,.33),.58,.7),
            _mat("Moss-green stone",(.35,.42,.34),0,.98),
            _mat("Old tide marks",(.72,.65,.42),.04,.83),
            _mat("Deep channel water",(.11,.24,.25),.18,.35,(.015,.052,.056)),
        ]
    if style == "lift":
        return [
            _mat("Soot-black frame oak",(.31,.25,.19),0,.94),
            _mat("Quarry cage iron",(.19,.23,.23),.65,.64),
            _mat("Rusted pulley bronze",(.48,.28,.12),.71,.58),
            _mat("Coal-dark counterweight",(.12,.14,.14),.5,.78),
            _mat("Kiln warning ochre",(.68,.34,.12),.12,.78),
        ]
    return [
        _mat("Blackpine heartwood",(.24,.21,.14),0,.96),
        _mat("Weathered signal bronze",(.39,.32,.18),.68,.58),
        _mat("Ridge stone",(.32,.36,.34),0,.98),
        _mat("Lantern amber glass",(.86,.43,.10),.22,.3,(.55,.19,.018)),
        _mat("Pale signal paint",(.74,.68,.50),.04,.82),
    ]


def _mill_wheel(geo):
    bones = [("Root",-1,(0,0,0)),("Wheel",0,(0,2.48,0)),("Gear",0,(1.46,2.48,.04)),("Crank",0,(1.95,2.48,.04))]
    b = {name:i for i,(name,_,_) in enumerate(bones)}
    root, wheel, gear, crank = b["Root"],b["Wheel"],b["Gear"],b["Crank"]
    # Two stout frames straddle the working wheel; the channel visibly passes under it.
    for x in (-1.46,1.46):
        geo.box((x,.14,0),(3.65,.28,1.05),3,root)
        _box_rot(geo,(x,2.45,-.34),(.24,4.45,.28),0,root,rz=-.05 if x<0 else .05)
        _box_rot(geo,(x,2.45,.34),(.24,4.45,.28),0,root,rz=.05 if x<0 else -.05)
        _beam(geo,(x,.45,-.42),(x,4.43,-.42),.11,0,root)
        _beam(geo,(x,.45,.42),(x,4.43,.42),.11,0,root)
        geo.box((x,4.62,0),(.42,.32,1.32),1,root)
    geo.box((0,.12,0),(3.5,.22,1.02),3,root)
    # Wheel plane is YZ; spokes, outer rims, and paddles all follow one animated axle.
    cy, cz, radius = 2.48, 0.0, 1.62
    for x in (-.56,.56):
        for i in range(16):
            a0 = math.tau*i/16
            a1 = math.tau*(i+1)/16
            p0=(x,cy+math.cos(a0)*radius,cz+math.sin(a0)*radius)
            p1=(x,cy+math.cos(a1)*radius,cz+math.sin(a1)*radius)
            _beam(geo,p0,p1,.105,1,wheel,5)
        for i in range(8):
            a=math.tau*i/8
            _beam(geo,(x,cy,cz),(x,cy+math.cos(a)*radius*.94,cz+math.sin(a)*radius*.94),.10,0,wheel,5)
    for i in range(12):
        theta=math.tau*i/12
        center=(0,cy+math.cos(theta)*1.37,cz+math.sin(theta)*1.37)
        _box_rot(geo,center,(1.18,.16,.34),1,wheel,rx=theta)
        geo.box((0,center[1],center[2]),(1.32,.09,.11),0,wheel)
    # Axle, toothed side wheel, hand crank and a hanging rope give the assembly scale cues.
    geo.tapered((-1.93,cy,cz),(1.98,cy,cz),.17,.17,2,wheel,9)
    gear_radius=.47
    for i in range(12):
        angle=math.tau*i/12
        y=cy+math.cos(angle)*gear_radius
        z=cz+math.sin(angle)*gear_radius
        geo.box((1.50,y,z),(.18,.20,.12),2,gear)
    for i in range(10):
        a0=math.tau*i/10
        a1=math.tau*(i+1)/10
        _beam(geo,(1.47,cy+math.cos(a0)*.38,cz+math.sin(a0)*.38),(1.47,cy+math.cos(a1)*.38,cz+math.sin(a1)*.38),.065,4,gear,5)
    geo.tapered((1.98,cy,cz),(2.32,cy,cz),.11,.11,4,crank,7)
    geo.tapered((2.31,cy,cz),(2.31,cy-.48,cz),.045,.045,2,crank,6)
    geo.box((2.31,cy-.52,cz),(.14,.16,.18),1,crank)
    geo.tapered((0,4.64,0),(0,3.1,-.12),.022,.022,2,root,5)
    geo.box((0,3.02,-.12),(.34,.27,.13),4,root)
    return bones


def _greyfen_sluice(geo):
    bones=[("Root",-1,(0,0,0)),("GateLeaf",0,(0,.10,.22)),("Winch",0,(1.83,3.53,.12))]
    b={name:i for i,(name,_,_) in enumerate(bones)}
    root,gate,winch=b["Root"],b["GateLeaf"],b["Winch"]
    # Stone cheeks and heavy tide posts frame an opening wide enough for a skiff.
    geo.box((-2.35,1.78,0),(.52,3.56,.95),2,root)
    geo.box((2.35,1.78,0),(.52,3.56,.95),2,root)
    geo.box((0,3.64,0),(5.10,.62,1.05),2,root)
    geo.box((0,.14,.12),(5.2,.28,1.36),2,root)
    geo.box((0,.34,-.28),(4.28,.25,.55),1,root)
    # Hanging leaf: horizontal tide boards, iron strap bands, and a lower toothed edge.
    geo.box((0,1.44,.20),(4.14,2.64,.28),0,gate)
    for y in (.44,.74,1.04,1.34,1.64,1.94,2.24,2.49):
        geo.box((0,y,.365),(4.20,.065,.085),1,gate)
    for x in (-1.55,0,1.55):
        geo.box((x,1.45,.39),(.12,2.55,.10),1,gate)
        for y in (.52,1.16,1.80,2.40):
            geo.ellipsoid((x,y,.47),(.052,.052,.022),1,gate,6,4)
    for x in (-1.88,1.88):
        geo.box((x,1.47,.42),(.18,2.78,.14),1,gate)
    # A three-step tide record is cut into the left cheek and filled with pale chalk.
    for i,y in enumerate((.78,1.38,2.03)):
        geo.box((-2.04,y,.51),(.22,.10,.035),3,root)
        geo.box((-1.92,y-.10,.512),(.035,.20,.035),3,root)
        if i==2:
            geo.box((-1.78,y-.15,.513),(.22,.035,.035),3,root)
    # Exposed cross-shaft and chain pulley communicate the gate's operation.
    geo.tapered((-2.0,3.46,.10),(2.0,3.46,.10),.095,.095,1,root,8)
    for x in (-1.84,1.84):
        geo.ellipsoid((x,3.46,.10),(.27,.27,.09),1,winch,8,5)
        for i in range(8):
            a=math.tau*i/8
            geo.box((x,3.46+math.cos(a)*.28,.10+math.sin(a)*.02),(.10,.12,.12),1,winch)
    geo.tapered((1.85,3.46,.14),(2.12,3.46,.14),.06,.06,1,winch,6)
    geo.tapered((2.11,3.46,.14),(2.11,3.02,.14),.035,.035,1,winch,5)
    return bones


def _cinderwatch_lift(geo):
    bones=[("Root",-1,(0,0,0)),("Cage",0,(0,1.34,.05)),("Pulley",0,(0,4.77,0)),("Counterweight",0,(1.12,2.58,.08))]
    b={name:i for i,(name,_,_) in enumerate(bones)}
    root,cage,pulley,counter=b["Root"],b["Cage"],b["Pulley"],b["Counterweight"]
    # A-frame feet sit on a bolted quarry sill; cross-braces and hazard plates are visible.
    for x in (-1.62,1.62):
        geo.box((x,.16,0),(.54,.32,2.10),1,root)
        _beam(geo,(x*.76,.32,-.72),(x,5.37,-.72),.18,0,root,6)
        _beam(geo,(x*.76,.32,.72),(x,5.37,.72),.18,0,root,6)
        geo.box((x,4.86,0),(.44,.36,2.1),0,root)
    for y in (1.05,2.25,3.45,4.85,5.38):
        geo.box((0,y,-.72),(3.42,.18,.24),0,root)
        geo.box((0,y,.72),(3.42,.18,.24),0,root)
    geo.box((0,.22,0),(3.75,.35,2.25),3,root)
    # Swing gate, close-radius chain, ribbed cage floor and safety chevrons.
    geo.box((0,1.34,.05),(1.56,.17,1.55),1,cage)
    for x in (-.77,.77):
        for z in (-.72,.82):
            geo.box((x,1.40,z),(.13,1.92,.13),1,cage)
    for y in (.58,1.05,1.52,1.98):
        for x in (-.79,.79):
            geo.box((x,y,.05),(.12,.11,1.60),1,cage)
        for z in (-.75,.84):
            geo.box((0,y,z),(1.56,.11,.12),1,cage)
    for x in (-.43,.43):
        _box_rot(geo,(x,.46,.90),(.26,.13,.06),4,cage,rz=-.48 if x<0 else .48)
    # Main pulley and return wheel, with square side flanges and spoke ribs.
    for x in (-.73,.73):
        geo.ellipsoid((x,4.78,0),(.12,.58,.58),2,pulley,10,6)
        for i in range(8):
            a=math.tau*i/8
            _box_rot(geo,(x,4.78+math.cos(a)*.32,math.sin(a)*.32),(.18,.42,.10),1,pulley,rx=a)
    geo.tapered((-.92,4.78,0),(.92,4.78,0),.12,.12,2,pulley,8)
    # Chain/cable run crosses the top beam, then drops to cage and counterweight.
    for x in (-.42,.42):
        geo.tapered((x,5.03,0),(x,2.31,.05),.028,.028,2,root,5)
        geo.tapered((x,2.31,.05),(x,1.87,.05),.028,.028,2,cage,5)
    geo.box((1.14,2.58,.08),(.76,1.28,.78),3,counter)
    for y in (2.12,2.42,2.74,3.03):
        geo.box((1.14,y,.49),(.82,.08,.055),2,counter)
    geo.tapered((1.14,3.21,.08),(1.14,4.77,.02),.024,.024,2,root,5)
    return bones


def _blackpine_beacon(geo):
    bones=[("Root",-1,(0,0,0)),("Shutter_L",0,(-.37,4.02,.05)),("Shutter_R",0,(.37,4.02,.05)),("Brazier",0,(0,4.74,0))]
    b={name:i for i,(name,_,_) in enumerate(bones)}
    root,left,right,brazier=b["Root"],b["Shutter_L"],b["Shutter_R"],b["Brazier"]
    # Tiered stone step and tapered heartwood shaft, with iron collars and marked bearings.
    for y,r in ((.18,.90),(.42,.74),(.64,.56)):
        geo.ellipsoid((0,y,0),(r,.18,r),2,root,10,4)
    geo.tapered((0,.64,0),(0,4.42,0),.29,.19,0,root,8)
    for y in (.92,1.73,2.55,3.29,4.30):
        geo.tapered((0,y,0),(0,y+.13,0),.36,.36,1,root,8)
        for i in range(8):
            a=math.tau*i/8
            geo.box((math.cos(a)*.36,y+.06,math.sin(a)*.36),(.10,.12,.10),4,root)
    # Crown-shaped roof ring and glowing amber brazier, readable from a ridgeline.
    geo.tapered((0,4.42,0),(0,4.90,0),.25,.43,1,brazier,8)
    geo.ellipsoid((0,4.90,0),(.22,.25,.22),3,brazier,8,5)
    for i in range(8):
        a=math.tau*i/8
        start=(math.cos(a)*.22,4.77,math.sin(a)*.22)
        end=(math.cos(a)*.42,5.25,math.sin(a)*.42)
        _beam(geo,start,end,.055,1,brazier,5)
    geo.ellipsoid((0,5.20,0),(.20,.34,.20),3,brazier,8,5)
    # Paired shutters hinge open on a signal; each has pale rune slats and iron hinge plates.
    for bone,side in ((left,-1),(right,1)):
        center=(side*.76,4.05,.06)
        _box_rot(geo,center,(.78,.94,.13),0,bone,rz=-side*.06)
        for y in (3.69,3.92,4.15,4.38):
            geo.box((side*.76,y,.145),(.64,.075,.045),4,bone)
        geo.box((side*.40,4.05,.16),(.10,1.02,.10),1,bone)
        for y in (3.65,4.43):
            geo.ellipsoid((side*.40,y,.22),(.08,.08,.06),1,bone,7,4)
    # Fire guards form a visible broken-crown crest rather than a plain lamp post.
    for side in (-1,1):
        _beam(geo,(side*.15,4.58,.02),(side*.48,5.48,.02),.075,1,brazier,5)
        geo.tapered((side*.48,5.48,.02),(side*.60,5.61,.02),.09,.015,4,brazier,5)
    return bones


def _animations(asset_id: str):
    if asset_id == "valdris_mill_waterwheel":
        return [
            ("idle",2.8,[("Wheel","x",[0,.035,0,-.035,0]),("Gear","x",[0,-.08,0,.08,0]),("Crank","x",[0,-.08,0,.08,0])]),
            ("turn_wheel",1.65,[("Wheel","x",[0,-.28,-.56,-.84,-1.12]),("Gear","x",[0,.30,.60,.90,1.20]),("Crank","x",[0,.30,.60,.90,1.20])]),
        ]
    if asset_id == "greyfen_sluice_gate":
        return [
            ("idle",3.0,[("GateLeaf","x",[0,.012,0,-.012,0]),("Winch","x",[0,.035,0,-.035,0])]),
            ("sluice_open",1.5,[("GateLeaf","x",[0,.18,.46,.76,1.00]),("Winch","x",[0,-.42,-.92,-1.42,-1.88])]),
            ("sluice_close",1.5,[("GateLeaf","x",[1.0,.76,.46,.18,0]),("Winch","x",[-1.88,-1.42,-.92,-.42,0])]),
        ]
    if asset_id == "cinderwatch_quarry_lift":
        return [
            ("idle",2.6,[("Pulley","x",[0,.025,0,-.025,0]),("Cage","z",[-.012,0,.012,0,-.012]),("Counterweight","z",[.02,0,-.02,0,.02])]),
            ("lift_operate",1.8,[("Pulley","x",[0,-.34,-.70,-1.06,-1.42]),("Cage","z",[0,.025,0,-.025,0]),("Counterweight","z",[0,-.14,-.22,-.11,0])]),
        ]
    return [
        ("idle",2.9,[("Shutter_L","y",[0,-.015,0,.015,0]),("Shutter_R","y",[0,.015,0,-.015,0]),("Brazier","y",[0,.012,0,-.012,0])]),
        ("signal_open",1.2,[("Shutter_L","y",[0,.12,.42,.72,.86]),("Shutter_R","y",[0,-.12,-.42,-.72,-.86]),("Brazier","y",[0,.02,0,-.02,0])]),
        ("signal_close",1.2,[("Shutter_L","y",[.86,.72,.42,.12,0]),("Shutter_R","y",[-.86,-.72,-.42,-.12,0])]),
    ]


def specs():
    return [
        ("valdris_mill_waterwheel","ValdrisMillWaterwheel","wood",_mill_wheel),
        ("greyfen_sluice_gate","GreyfenSluiceGate","stone",_greyfen_sluice),
        ("cinderwatch_quarry_lift","CinderwatchQuarryLift","iron",_cinderwatch_lift),
        ("blackpine_signal_beacon","BlackpineSignalBeacon","wood",_blackpine_beacon),
    ]


def build() -> None:
    OUT.mkdir(parents=True,exist_ok=True)
    for asset_id, display, texture_style, builder in specs():
        material_style={"wood":"mill","stone":"sluice","iron":"lift"}.get(texture_style,"beacon")
        materials=_materials(material_style)
        geo=riglib.Geometry(len(materials))
        bones=builder(geo)
        glb=riglib.encode_gltf(display,materials,bones,geo,_animations(asset_id))
        glb=_embed_texture(glb,_texture_png(611+sum(map(ord,asset_id)),texture_style),display+" original weathering")
        path=OUT/(asset_id+".glb")
        path.write_bytes(glb)
        vertex_count=sum(len(group["p"])//3 for group in geo.groups.values())
        print(f"Wrote {path.relative_to(ROOT)}: {len(glb):,} bytes, {len(bones)} bones, {vertex_count:,} verts, {len(_animations(asset_id))} clips")


if __name__ == "__main__":
    build()
