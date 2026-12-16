"""Generate an original low-poly Prince Vaelor GLB with a skinned rig and four clips."""
from __future__ import annotations

import math
import random
import struct
import sys
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(Path(__file__).resolve().parent))
import make_boss_models as rig
import make_wildlife_models as texture_embed


def mat(name: str, color, metallic=0.0, roughness=0.82, emission=None):
    pbr = {"baseColorFactor": [*color, 1.0], "metallicFactor": metallic, "roughnessFactor": roughness}
    item = {"name": name, "pbrMetallicRoughness": pbr}
    if emission is not None:
        item["emissiveFactor"] = list(emission)
    return item


def png_chunk(kind: bytes, payload: bytes) -> bytes:
    return struct.pack(">I", len(payload)) + kind + payload + struct.pack(">I", zlib.crc32(kind + payload) & 0xFFFFFFFF)


def make_damask_texture() -> bytes:
    width = height = 128
    rng = random.Random(716203)
    palette = ((41, 54, 68), (53, 68, 82), (66, 80, 95), (78, 91, 105))
    pixels = bytearray()
    for y in range(height):
        for x in range(width):
            u, v = x / width, y / height
            weave = math.sin(math.tau * (u * 16.0 + v * 0.12)) * math.sin(math.tau * (v * 16.0 - u * 0.10))
            frost = math.cos(math.tau * (u * 4.0 + math.sin(math.tau * v * 4.0) * 0.08))
            noise = rng.randrange(-3, 4)
            index = 0 if weave < -0.5 else (1 if frost < -0.3 else (2 if weave < 0.45 else 3))
            base = palette[index]
            pixels.extend(max(0, min(255, c + noise)) for c in base)
            pixels.append(255)
    scan = b"".join(b"\0" + pixels[y * width * 4:(y + 1) * width * 4] for y in range(height))
    return (b"\x89PNG\r\n\x1a\n" + png_chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0))
            + png_chunk(b"IDAT", zlib.compress(scan, 9)) + png_chunk(b"IEND", b""))


class VaelorGeometry(rig.Geometry):
    """Keep the costume richly layered while lowering duplicate GLB vertices."""
    def ellipsoid(self, center, radii, material: int, bone: int, segments: int = 10, rings: int = 6) -> None:
        super().ellipsoid(center, radii, material, bone, min(segments, 9), min(rings, 5))

    def tapered(self, start, end, radius_start: float, radius_end: float, material: int, bone: int, sides: int = 7) -> None:
        super().tapered(start, end, radius_start, radius_end, material, bone, min(sides, 6))


def build_asset():
    materials = [
        mat("Starless-blue winter damask · embedded woven texture", (1.0, 1.0, 1.0), 0.02, 0.92),
        mat("Black frost velvet", (0.045, 0.070, 0.092), 0.0, 0.96),
        mat("Cold-forged midnight steel", (0.15, 0.21, 0.27), 0.72, 0.50),
        mat("Pale winter plate", (0.47, 0.56, 0.60), 0.68, 0.43),
        mat("Old silver edging", (0.73, 0.70, 0.60), 0.76, 0.39),
        mat("Ash-white hair", (0.79, 0.84, 0.84), 0.0, 0.78),
        mat("Blood-warm human skin", (0.72, 0.54, 0.44), 0.0, 0.76),
        mat("Winter eyes", (0.37, 0.67, 0.77), 0.06, 0.28, (0.10, 0.36, 0.50)),
        mat("Glove and boot leather", (0.09, 0.075, 0.065), 0.03, 0.91),
        mat("Crown oath garnet", (0.35, 0.045, 0.07), 0.27, 0.44),
        mat("Heartfire shard · restrained cold emission", (0.44, 0.77, 0.88), 0.25, 0.24, (0.15, 0.46, 0.64)),
        mat("Vaelor's unspent amber eye", (0.57, 0.34, 0.12), 0.0, 0.30, (0.13, 0.055, 0.009)),
    ]
    g = VaelorGeometry(len(materials))
    bones = [
        ("Root", -1, (0, 0, 0)), ("Pelvis", 0, (0, 0.94, 0)), ("Spine", 1, (0, 0.25, 0)),
        ("Chest", 2, (0, 0.38, 0)), ("Neck", 3, (0, 0.31, 0)), ("Head", 4, (0, 0.19, 0)),
        ("HairBack", 5, (0, 0.02, 0.14)), ("HairTail_L", 5, (-0.11, -0.04, 0.03)), ("HairTail_R", 5, (0.11, -0.04, 0.03)),
        ("Arm_L", 3, (-0.44, 0.30, 0)), ("Forearm_L", 9, (-0.03, -0.42, -0.01)), ("Hand_L", 10, (0, -0.38, -0.03)),
        ("Arm_R", 3, (0.44, 0.30, 0)), ("Forearm_R", 12, (0.03, -0.42, -0.01)), ("Hand_R", 13, (0, -0.38, -0.03)),
        ("Thigh_L", 1, (-0.23, -0.04, 0)), ("Calf_L", 15, (0, -0.43, 0.01)), ("Foot_L", 16, (0, -0.42, -0.06)),
        ("Thigh_R", 1, (0.23, -0.04, 0)), ("Calf_R", 18, (0, -0.43, 0.01)), ("Foot_R", 19, (0, -0.42, -0.06)),
        ("Cape_L", 3, (-0.22, 0.14, 0.18)), ("Cape_R", 3, (0.22, 0.14, 0.18)),
        ("CoatTail_L", 1, (-0.12, -0.16, 0.14)), ("CoatTail_R", 1, (0.12, -0.16, 0.14)),
    ]
    b = {entry[0]: i for i, entry in enumerate(bones)}

    # Lean human frame; clothing layers follow the body rather than turning it into a block.
    g.ellipsoid((0, 1.45, 0.01), (0.31, 0.43, 0.22), 0, b["Spine"], 12, 8)  # damask torso
    g.ellipsoid((0, 1.80, 0.00), (0.45, 0.34, 0.28), 1, b["Chest"], 12, 7)  # mantle underlayer
    g.tapered((0, 1.28, 0.03), (0, 0.10, 0.08), 0.31, 0.48, 0, b["Pelvis"], 14)  # long winter coat
    g.tapered((0, 1.36, 0.00), (0, 0.15, -0.03), 0.21, 0.35, 1, b["CoatTail_L"], 11)  # back split coat
    g.tapered((0, 1.34, 0.05), (0, 0.16, 0.12), 0.20, 0.34, 0, b["CoatTail_R"], 11)

    # Asymmetrical skirt panels: narrow silver seamwork over deep-blue fabric.
    def front_panel(coords, bone, cloth=0, trim=4):
        pts = coords
        g.quad(cloth, bone, pts[0], pts[1], pts[2], pts[3], (0, 0, -1))
        g.quad(cloth, bone, pts[3], pts[2], pts[1], pts[0], (0, 0, 1))
        for a, c in [(pts[0], pts[3]), (pts[1], pts[2])]:
            g.tapered(a, c, 0.012, 0.008, trim, bone, 5)
    front_panel([(-.24,1.25,-.24),(-.015,1.25,-.25),(-.04,.10,-.40),(-.31,.12,-.31)], b["CoatTail_L"], 0, 4)
    front_panel([(.015,1.25,-.25),(.24,1.25,-.24),(.31,.12,-.31),(.04,.10,-.40)], b["CoatTail_R"], 1, 4)
    front_panel([(.10,1.31,-.257),(.21,1.28,-.242),(.36,.24,-.31),(.23,.18,-.39)], b["CoatTail_R"], 9, 2)

    # Raised collar, cold fur mantle and asymmetric pauldrons frame the face.
    g.tapered((0, 1.91, -0.05), (0, 2.20, -0.04), 0.23, 0.18, 1, b["Neck"], 9)
    g.ellipsoid((0, 2.02, 0.08), (0.56, 0.20, 0.37), 5, b["Chest"], 12, 6)
    for side in (-1, 1):
        shoulder_bone = "Arm_L" if side < 0 else "Arm_R"
        # Fur points are short, separated tufts instead of a single plastic ring.
        for tuft in range(4):
            x = side * (0.29 + tuft * 0.075)
            g.tapered((x, 2.08, 0.00), (x + side * 0.02, 1.91 - 0.025 * (tuft % 2), -0.01), 0.09, 0.018, 5, b["Chest"], 6)
        shoulder_radii = (0.31,0.22,0.34) if side > 0 else (0.235,0.17,0.265)
        g.ellipsoid((side * 0.48, 2.09, 0.02), shoulder_radii, 2 if side > 0 else 1, b[shoulder_bone], 10, 6)
        g.tapered((side * 0.32, 2.20, -0.01), (side * 0.63, 2.30, -0.02), 0.13, 0.05, 4, b[shoulder_bone], 7)
        for rivet in range(3):
            g.ellipsoid((side * (0.40 + rivet * 0.08), 2.18 + rivet * 0.025, -0.265), (0.024,0.024,0.014), 4, b[shoulder_bone], 6, 4)

    # Layered chest harness with a broken-star clasp and a cold shard beneath it.
    g.ellipsoid((0, 1.73, -0.224), (0.30, 0.30, 0.075), 2, b["Chest"], 10, 6)
    g.ellipsoid((0, 1.74, -0.286), (0.21, 0.23, 0.045), 3, b["Chest"], 9, 6)
    for y, width in [(1.95, .40),(1.79,.44),(1.63,.38),(1.47,.31)]:
        g.box((0,y,-.293),(width,.055,.042),4,b["Chest"])
    g.ellipsoid((0, 1.78, -0.342), (0.095,0.13,0.035), 9, b["Chest"], 8, 5)
    g.tapered((0,1.69,-.363),(0,1.52,-.361),.05,.012,10,b["Chest"],6)
    # Two diagonal sash bands and sleeve plates break the chest into readable forms.
    g.tapered((-0.34,2.02,-0.14),(0.28,1.54,-0.21),.055,.045,4,b["Chest"],7)
    g.tapered((-0.30,1.92,-0.19),(0.32,1.46,-0.20),.026,.022,9,b["Chest"],6)
    g.ellipsoid((-0.31,1.76,-0.228),(.12,.25,.085),1,b["Chest"],8,5)

    # Human, sharp-featured face with a brow scar, ear guards and clear amber-cold eyes.
    g.ellipsoid((0, 2.37, -0.005), (0.245, 0.30, 0.215), 6, b["Head"], 12, 8)
    g.ellipsoid((0, 2.20, -0.015), (0.19, 0.15, 0.17), 6, b["Head"], 10, 6)  # jaw
    for side in (-1,1):
        g.ellipsoid((side*.246,2.36,-.005),(.050,.085,.075),5,b["Head"],8,5)  # pale side hair/ear
        g.ellipsoid((side*.105,2.405,-.191),(.051,.034,.026),8,b["Head"],8,5)  # eye socket
        g.ellipsoid((side*.105,2.404,-.214),(.026,.021,.014),11 if side < 0 else 7,b["Head"],8,5)
        g.tapered((side*.060,2.462,-.198),(side*.153,2.452,-.17),.022,.012,5,b["Head"],5)  # brow
    g.tapered((0,2.39,-.198),(0,2.27,-.234),.045,.024,6,b["Head"],6)  # nose bridge
    g.ellipsoid((0,2.268,-.236),(.042,.030,.035),6,b["Head"],8,5)
    g.tapered((-.01,2.208,-.185),(.075,2.19,-.188),.008,.005,8,b["Head"],5)  # restrained mouth line
    g.tapered((.11,2.47,-.194),(.03,2.39,-.205),.010,.003,9,b["Head"],5)  # fine old scar

    # Long, pale swept-back hair; asymmetrical braid and windswept locks are his silhouette.
    g.ellipsoid((0,2.54,0.03),(.265,.19,.245),5,b["Head"],12,7)
    g.ellipsoid((0,2.57,.13),(.28,.17,.24),5,b["HairBack"],12,7)
    g.tapered((-.17,2.58,-.08),(-.39,2.66,-.02),.12,.07,5,b["Head"],8)
    g.tapered((-.39,2.66,-.02),(-.44,2.51,.12),.07,.025,5,b["HairTail_L"],7)
    for side in (-1,1):
        g.tapered((side*.19,2.51,.03),(side*.27,2.26,.10),.09,.07,5,b["HairTail_L"] if side<0 else b["HairTail_R"],8)
        g.tapered((side*.27,2.26,.10),(side*.31,1.94,.22),.07,.012,5,b["HairTail_L"] if side<0 else b["HairTail_R"],7)
        g.tapered((side*.18,2.60,.11),(side*.21,2.27,.25),.055,.025,1,b["HairTail_L"] if side<0 else b["HairTail_R"],7)
    for strand in range(5):
        x = -0.17 + strand*0.085
        g.tapered((x,2.58,-.12),(x+0.025,2.48,-.22),(0.045 if strand%2 else .055),.008,5,b["Head"],6)
    # Broken winter diadem: a narrow brow band with one taller split prong, not a generic crown.
    g.tapered((-.22,2.57,-.02),(.22,2.57,-.02),.028,.028,4,b["Head"],8)
    for side, height in [(-1,.18),(1,.31)]:
        x=side*.17
        g.tapered((x,2.58,-.01),(x+side*.045,2.58+height,-.015),.028,.008,4,b["Head"],6)
    g.ellipsoid((.02,2.58,-.042),(.045,.050,.020),9,b["Head"],7,5)

    # Arms, gloves and gauntlets are individually weighted for readable gestures.
    for side, arm, fore, hand in [(-1,"Arm_L","Forearm_L","Hand_L"),(1,"Arm_R","Forearm_R","Hand_R")]:
        g.tapered((side*.43,2.07,0),(side*.63,1.73,-.015),.16,.13,0,b[arm],8)
        g.ellipsoid((side*.60,1.91,-.01),(.20,.23,.18),3,b[arm],9,6)
        g.tapered((side*.63,1.73,-.015),(side*.80,1.43,-.025),.125,.085,1,b[fore],8)
        g.tapered((side*.80,1.44,-.025),(side*.87,1.27,-.09),.09,.065,8,b[hand],7)
        g.ellipsoid((side*.88,1.24,-.105),(.085,.105,.075),8,b[hand],8,5)
        for finger in range(3):
            dx=side*(.84+finger*.047)
            g.tapered((dx,1.21,-.13),(dx+side*.018,1.12,-.16),.021,.009,8,b[hand],5)

    # Slim black trousers and armored boots remain visible below the split hem.
    for side, thigh, calf, foot, x in [(-1,"Thigh_L","Calf_L","Foot_L",-.23),(1,"Thigh_R","Calf_R","Foot_R",.23)]:
        g.tapered((x,.99,.015),(x,.54,.015),.15,.12,1,b[thigh],8)
        g.ellipsoid((x,.54,.01),(.13,.15,.14),2,b[calf],8,5)
        g.tapered((x,.52,.015),(x,.13,.02),.115,.09,8,b[calf],8)
        g.box((x,.35,-.09),(.23,.28,.12),2,b[calf])
        g.ellipsoid((x,.10,-.11),(.15,.10,.27),8,b[foot],8,5)
        g.box((x,.16,-.27),(.24,.07,.19),3,b[foot])
        g.ellipsoid((x,.43,-.14),(.15,.13,.04),4,b[calf],8,5)

    # Split mantle and scarf sweep behind him in motion, attached to the upper back.
    g.ribbon([(0,2.07,.16),(-.04,1.77,.34),(-.12,1.41,.48),(-.15,.92,.55),(-.20,.30,.64)],.40,1,b["Cape_L"])
    g.ribbon([(0,2.07,.16),(.04,1.75,.34),(.13,1.37,.49),(.17,.87,.56),(.23,.26,.61)],.34,0,b["Cape_R"])
    g.tapered((-.13,2.04,.06),(-.45,1.72,.18),.11,.07,5,b["Cape_L"],7)
    g.tapered((.13,2.04,.06),(.48,1.72,.18),.11,.07,5,b["Cape_R"],7)
    # Two small record seals and an uneven chain: the prince's ceremonial ledger badge.
    for side in (-1,1):
        g.ellipsoid((side*.23,1.99,-.215),(.055,.06,.025),4,b["Chest"],7,5)
    g.tapered((-.23,2.00,-.23),(.0,1.82,-.35),.012,.010,4,b["Chest"],5)
    g.tapered((.23,2.00,-.23),(.0,1.82,-.35),.012,.010,4,b["Chest"],5)

    # "The Winter Ledger": a visible, separate-looking staff fixed to the right hand.
    # Its open crescent and suspended shard read clearly even in the distant silhouette.
    staff = b["Hand_R"]
    x, z = .91, -.105
    g.tapered((x,0.24,z),(x,2.44,z),.035,.045,2,staff,8)
    g.tapered((x,0.22,z),(x,0.39,z),.060,.040,4,staff,7)
    g.tapered((x,2.27,z),(x,2.62,z),.065,.046,4,staff,7)
    g.ellipsoid((x,2.64,z),(.10,.12,.09),9,staff,8,5)
    # Incomplete crown/crescent ring around an exposed, cold star shard.
    for start, end in [(-.18,0), (0,.18)]:
        g.tapered((x+start,2.65,z),(x+start*.66,2.91,z+.015),.027,.016,4,staff,7)
        g.tapered((x+start*.66,2.91,z+.015),(x+end,2.70,z),.016,.010,4,staff,7)
    g.ellipsoid((x,2.76,z-.025),(.075,.12,.035),10,staff,8,6)
    g.tapered((x,2.44,z),(x-.12,2.52,z),.018,.012,9,staff,6)
    g.tapered((x,2.44,z),(x+.12,2.52,z),.018,.012,9,staff,6)
    for y in (.62,1.12,1.64,2.07):
        g.ellipsoid((x,y,z),(.054,.032,.054),4,staff,7,4)

    animations = [
        ("idle",3.0,[
            ("Spine","x",[0,-.018,0,.018,0]),("Chest","z",[0,.012,0,-.012,0]),
            ("Head","z",[0,.012,.005,-.006,0]),("HairTail_L","x",[0,-.035,-.015,.025,0]),
            ("HairTail_R","x",[0,.028,.012,-.025,0]),("Cape_L","x",[0,.025,0,-.025,0]),
            ("Cape_R","x",[0,-.020,0,.020,0]),("Hand_R","z",[0,.012,0,-.012,0])]),
        ("walk",1.05,[
            ("Thigh_L","x",[-.42,0,.42,0,-.42]),("Thigh_R","x",[.42,0,-.42,0,.42]),
            ("Calf_L","x",[.05,-.18,-.03,.18,.05]),("Calf_R","x",[-.03,.18,.05,-.18,-.03]),
            ("Arm_L","x",[.22,0,-.22,0,.22]),("Arm_R","x",[-.16,0,.16,0,-.16]),
            ("Forearm_R","z",[0,.06,.10,.05,0]),("Cape_L","x",[0,.08,.02,-.08,0]),
            ("Cape_R","x",[0,-.07,-.02,.07,0]),("HairTail_L","x",[0,.08,.02,-.08,0]),
            ("HairTail_R","x",[0,-.07,-.02,.07,0])]),
        ("attack",1.20,[
            ("Pelvis","y",[0,-.06,-.15,.08,0]),("Chest","y",[0,-.12,-.28,.18,0]),
            ("Arm_R","z",[0,-.72,-1.05,.55,.02]),("Forearm_R","x",[0,-.22,-.55,.62,.02]),
            ("Hand_R","z",[0,.15,.28,-.20,0]),("Arm_L","z",[0,.22,.38,-.16,0]),
            ("Cape_L","x",[0,-.14,-.20,.14,0]),("Cape_R","x",[0,.12,.19,-.13,0]),
            ("Head","x",[0,-.04,-.12,.03,0])]),
        ("hit",0.38,[
            ("Chest","x",[0,-.09,-.20,-.06,0]),("Head","z",[0,.10,.18,.04,0]),
            ("Arm_L","z",[0,.12,.28,.08,0]),("Arm_R","z",[0,-.12,-.28,-.08,0]),
            ("Cape_L","x",[0,-.08,-.16,-.04,0]),("Cape_R","x",[0,.08,.16,.04,0])]),
        ("death",1.30,[
            ("Pelvis","x",[0,.05,.18,.30,.32]),("Spine","x",[0,-.10,-.30,-.58,-.68]),
            ("Chest","x",[0,-.10,-.24,-.42,-.46]),("Head","z",[0,.08,.16,.24,.26]),
            ("Arm_L","z",[0,.16,.42,.68,.74]),("Arm_R","z",[0,-.16,-.42,-.68,-.74]),
            ("Cape_L","x",[0,-.12,-.26,-.42,-.46]),("Cape_R","x",[0,.12,.26,.42,.46])]),
        ("gesture",2.30,[
            ("Chest","x",[0,-.035,-.025,.02,0]),("Head","z",[0,-.04,-.08,-.02,0]),
            ("Arm_L","z",[0,.62,.78,.64,.02]),("Forearm_L","z",[0,-.28,-.44,-.25,0]),
            ("Hand_L","x",[0,-.12,-.18,-.12,0]),("HairTail_L","x",[0,-.04,-.08,-.04,0]),
            ("Cape_L","x",[0,.05,.11,.06,0]),("Cape_R","x",[0,-.04,-.08,-.04,0])]),
    ]
    return materials,bones,g,animations,make_damask_texture()


def build() -> Path:
    materials,bones,geo,animations,texture=build_asset()
    data=rig.encode_gltf("PrinceVaelor",materials,bones,geo,animations)
    data=texture_embed.embed_texture(data,texture,0)
    out=ROOT/"characters"/"prince_vaelor.glb"
    out.write_bytes(data)
    verts=sum(len(group["p"])//3 for group in geo.groups.values())
    print(f"Wrote {out.name}: {len(data):,} bytes, {len(bones)} bones, {verts:,} vertices, embedded damask coat, idle/walk/attack/hit/death/gesture")
    return out


if __name__ == "__main__":
    build()
