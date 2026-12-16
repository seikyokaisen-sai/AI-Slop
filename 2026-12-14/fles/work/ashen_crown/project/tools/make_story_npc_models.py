"""Generate the original, textured and rigged Mira and Aldric story models."""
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


def mat(name: str, color, roughness=0.85, metallic=0.0, emission=None):
    pbr = {"baseColorFactor": [*color, 1.0], "metallicFactor": metallic, "roughnessFactor": roughness}
    value = {"name": name, "pbrMetallicRoughness": pbr}
    if emission is not None:
        value["emissiveFactor"] = list(emission)
    return value


def png_chunk(kind: bytes, payload: bytes) -> bytes:
    return struct.pack(">I", len(payload)) + kind + payload + struct.pack(">I", zlib.crc32(kind + payload) & 0xFFFFFFFF)


def make_weave_texture(kind: str, seed: int) -> bytes:
    """Produce a small authored cloth atlas with a region-specific weave."""
    width = height = 128
    rng = random.Random(seed)
    if kind == "mira":
        palette = ((39, 52, 48), (51, 65, 58), (68, 77, 66), (79, 67, 53))
    else:
        palette = ((45, 60, 75), (56, 72, 86), (69, 81, 91), (82, 88, 91))
    pixels = bytearray()
    for y in range(height):
        for x in range(width):
            u, v = x / width, y / height
            twill = math.sin(math.tau * (u * 14.0 + v * 0.11)) * math.sin(math.tau * (v * 11.0 - u * 0.07))
            band = math.sin(math.tau * (v * 4.0 + math.sin(math.tau * u * 2.0) * 0.035))
            noise = rng.randrange(-4, 5)
            selector = twill * 0.32 + band * 0.20 + noise * 0.028
            index = 0 if selector < -0.30 else (1 if selector < 0.04 else (2 if selector < 0.38 else 3))
            base = palette[index]
            pixels.extend(max(0, min(255, channel + noise)) for channel in base)
            pixels.append(255)
    scanlines = b"".join(b"\0" + pixels[y * width * 4:(y + 1) * width * 4] for y in range(height))
    return (b"\x89PNG\r\n\x1a\n" + png_chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0))
            + png_chunk(b"IDAT", zlib.compress(scanlines, 9)) + png_chunk(b"IEND", b""))


class HumanGeometry(rig.Geometry):
    """Keep clothing edges readable but trim duplicate vertices for laptop use."""
    def ellipsoid(self, center, radii, material: int, bone: int, segments: int = 10, rings: int = 6) -> None:
        super().ellipsoid(center, radii, material, bone, min(segments, 9), min(rings, 6))

    def tapered(self, start, end, radius_start: float, radius_end: float, material: int, bone: int, sides: int = 7) -> None:
        super().tapered(start, end, radius_start, radius_end, material, bone, min(sides, 7))


MIRA_BONES = [
    ("Root", -1, (0, 0, 0)), ("Pelvis", 0, (0, .91, 0)), ("Spine", 1, (0, .31, 0)),
    ("Chest", 2, (0, .35, 0)), ("Neck", 3, (0, .24, 0)), ("Head", 4, (0, .20, 0)),
    ("HairCap", 5, (0, .035, .04)), ("Braid_L", 5, (-.12, -.05, .035)), ("BraidTip_L", 7, (-.01, -.34, .11)),
    ("Shoulder_L", 3, (-.33, .015, 0)), ("Arm_L", 9, (-.015, -.02, 0)), ("Forearm_L", 10, (-.01, -.35, 0)), ("Hand_L", 11, (0, -.34, -.015)),
    ("Shoulder_R", 3, (.33, .015, 0)), ("Arm_R", 13, (.015, -.02, 0)), ("Forearm_R", 14, (.01, -.35, 0)), ("Hand_R", 15, (0, -.34, -.015)),
    ("Thigh_L", 1, (-.16, -.015, 0)), ("Calf_L", 17, (0, -.42, 0)), ("Foot_L", 18, (0, -.36, -.02)),
    ("Thigh_R", 1, (.16, -.015, 0)), ("Calf_R", 20, (0, -.42, 0)), ("Foot_R", 21, (0, -.36, -.02)),
    ("CoatTail_L", 1, (-.12, -.12, .11)), ("CoatTail_R", 1, (.12, -.12, .11)), ("SashTail", 3, (.09, .08, .12)),
]

ALDRIC_BONES = [
    ("Root", -1, (0, 0, 0)), ("Pelvis", 0, (0, .94, 0)), ("Spine", 1, (0, .28, 0)),
    ("Chest", 2, (0, .37, 0)), ("Neck", 3, (0, .23, 0)), ("Head", 4, (0, .19, 0)),
    ("Mantle_L", 3, (-.20, .11, .13)), ("Mantle_R", 3, (.19, .10, .14)), ("Beard", 5, (0, -.05, .01)),
    ("Shoulder_L", 3, (-.39, .01, 0)), ("Arm_L", 9, (-.01, -.01, 0)), ("Forearm_L", 10, (-.01, -.39, 0)), ("Hand_L", 11, (0, -.34, 0)),
    ("Shoulder_R", 3, (.39, .01, 0)), ("Arm_R", 13, (.01, -.01, 0)), ("Forearm_R", 14, (.01, -.39, 0)), ("Hand_R", 15, (0, -.34, 0)),
    ("Thigh_L", 1, (-.20, -.025, 0)), ("Calf_L", 17, (0, -.44, 0)), ("Foot_L", 18, (0, -.40, -.035)),
    ("Thigh_R", 1, (.20, -.025, 0)), ("Calf_R", 20, (0, -.44, 0)), ("Foot_R", 21, (0, -.40, -.035)),
    ("CoatTail_L", 1, (-.13, -.17, .10)), ("CoatTail_R", 1, (.13, -.17, .10)), ("MantleTail", 6, (-.03, -.14, .12)),
]


def _face(g, b, skin: int, eyes: int, brow: int, lip: int, hair: int, head_y: float, female: bool) -> None:
    y = head_y
    g.ellipsoid((0, y, -.005), (.225 if female else .245, .292, .205), skin, b["Head"], 12, 8)
    g.ellipsoid((0, y - .16, -.028), (.17 if female else .185, .132, .16), skin, b["Head"], 10, 6)
    for side in (-1, 1):
        g.ellipsoid((side * .225, y - .005, .00), (.049, .076, .065), skin, b["Head"], 8, 5)
        g.ellipsoid((side * .094, y + .018, -.181), (.051, .031, .019), brow, b["Head"], 8, 5)
        g.ellipsoid((side * .094, y + .018, -.197), (.021, .021, .009), eyes, b["Head"], 7, 5)
        g.tapered((side * .050, y + .071, -.193), (side * .143, y + .060, -.178), .022 if not female else .017, .010, hair, b["Head"], 5)
    g.tapered((0, y - .005, -.185), (0, y - .105, -.220), .034, .022, skin, b["Head"], 6)
    g.ellipsoid((0, y - .108, -.218), (.036, .027, .028), skin, b["Head"], 7, 5)
    g.tapered((-.060, y - .181, -.166), (.061, y - .187, -.169), .008, .006, lip, b["Head"], 5)


def mira_asset():
    materials = [
        mat("Mira · charcoal-green road cloth with embedded twill", (1, 1, 1), .94),
        mat("Warm olive undercoat", (.18, .22, .17), .94),
        mat("Soft sienna skin", (.72, .47, .37), .82),
        mat("Chestnut hair and red-brown braid", (.23, .085, .046), .88),
        mat("Oxblood red thread and scarf", (.56, .085, .105), .90),
        mat("Road-worn umber leather", (.24, .14, .095), .92),
        mat("Tarnished courier brass", (.58, .40, .20), .53, .55),
        mat("Cold iron picks and dagger", (.30, .37, .39), .52, .62),
        mat("Freckle and seam shadow", (.31, .17, .13), .89),
        mat("Amber-hazel eye", (.55, .28, .07), .32, 0, (.14, .045, .008)),
        mat("Worn moss-green cloak lining", (.25, .31, .24), .97),
    ]
    g = HumanGeometry(len(materials))
    bones = MIRA_BONES
    b = {entry[0]: i for i, entry in enumerate(bones)}
    # Strong tapered silhouette; fitted waist, short split coat, light travel gear.
    g.ellipsoid((0, 1.47, .012), (.295, .395, .205), 0, b["Chest"], 12, 7)
    g.ellipsoid((0, 1.46, -.178), (.205, .335, .055), 1, b["Chest"], 10, 6)
    g.tapered((0, 1.25, .015), (0, .38, .08), .27, .34, 0, b["Pelvis"], 12)
    # Short divided hem leaves quick footwork and the belt silhouette visible.
    for side, bone in [(-1, "CoatTail_L"), (1, "CoatTail_R")]:
        g.ribbon([(side * .04, 1.30, .05), (side * .20, 1.02, .13), (side * .26, .56, .16), (side * .11, .50, .16)], .25, 0, b[bone])
        g.ribbon([(side * .04, 1.27, .035), (side * .19, 1.00, .10), (side * .25, .57, .13)], .025, 4, b[bone])
    # Cross-body harness and the bright loose red thread that identifies her at range.
    g.tapered((-.29, 1.83, -.10), (.20, 1.09, -.22), .052, .043, 5, b["Chest"], 6)
    g.tapered((-.30, 1.84, -.14), (.18, 1.12, -.252), .017, .012, 4, b["Chest"], 5)
    g.ellipsoid((-.265, 1.75, -.17), (.065, .07, .035), 6, b["Chest"], 8, 5)
    g.box((.015, 1.48, -.239), (.028, .30, .012), 4, b["Chest"])
    g.box((.015, 1.31, -.239), (.090, .018, .014), 6, b["Chest"])
    # Belt, lockpick roll, quiet satchel and a low-profile sheath.
    g.tapered((-.28, 1.01, -.015), (.28, 1.01, -.015), .045, .045, 5, b["Pelvis"], 8)
    g.box((0, 1.01, -.257), (.12, .12, .035), 6, b["Pelvis"])
    g.ellipsoid((-.33, .96, .04), (.16, .21, .14), 5, b["Pelvis"], 9, 6)
    g.box((-.33, 1.075, -.08), (.17, .07, .035), 6, b["Pelvis"])
    g.box((.31, .86, -.09), (.11, .31, .10), 5, b["Pelvis"])
    g.tapered((.31, .83, -.154), (.31, .60, -.16), .040, .015, 7, b["Pelvis"], 6)
    # Three keys/picks peep out of an open belt roll; small loops remain readable in close shots.
    for index in range(3):
        x = -.075 + index * .075
        g.tapered((x, .90, -.28), (x + .025, .77 + index * .02, -.285), .009, .005, 7, b["Pelvis"], 5)
    # Head and signature braid: dark side braid bound with red cord, not a generic hood.
    _face(g, b, 2, 9, 3, 8, 3, 2.19, True)
    g.ellipsoid((0, 2.44, .025), (.242, .158, .218), 3, b["HairCap"], 11, 6)
    g.ellipsoid((-.13, 2.35, -.13), (.14, .18, .09), 3, b["Head"], 9, 6)
    g.tapered((.04, 2.47, -.17), (.17, 2.32, -.19), .11, .075, 3, b["Head"], 7)
    g.tapered((.16, 2.35, -.17), (.205, 2.15, -.105), .075, .035, 3, b["Head"], 7)
    g.tapered((-.23, 2.38, -.005), (-.30, 2.16, .035), .085, .060, 3, b["Braid_L"], 7)
    g.tapered((-.30, 2.16, .035), (-.34, 1.89, .10), .060, .024, 3, b["BraidTip_L"], 7)
    for y in [2.25, 2.12, 1.99]:
        g.tapered((-.34, y, .055), (-.29, y - .018, .06), .012, .010, 4, b["BraidTip_L"], 5)
    # Scarf collar and two asymmetric tails, one marked by her red thread.
    g.ellipsoid((0, 1.91, -.005), (.245, .086, .188), 4, b["Neck"], 10, 5)
    g.ribbon([(.12, 1.88, .04), (.25, 1.66, .24), (.22, 1.36, .34), (.31, 1.13, .28)], .15, 4, b["SashTail"])
    g.ribbon([(.05, 1.86, .09), (-.03, 1.60, .36), (-.04, 1.38, .46)], .085, 10, b["SashTail"])
    # Shoulders and sleeves are soft; one forearm has a leather guard and cord wraps.
    for side, shoulder, arm, fore, hand in [(-1, "Shoulder_L", "Arm_L", "Forearm_L", "Hand_L"), (1, "Shoulder_R", "Arm_R", "Forearm_R", "Hand_R")]:
        g.ellipsoid((side * .34, 1.75, .00), (.18, .16, .18), 10 if side < 0 else 1, b[shoulder], 9, 5)
        g.tapered((side * .35, 1.77, .00), (side * .39, 1.42, -.01), .13, .11, 0, b[arm], 8)
        g.tapered((side * .39, 1.42, -.01), (side * .40, 1.08, -.03), .105, .082, 1, b[fore], 8)
        g.ellipsoid((side * .40, 1.00, -.045), (.080, .105, .073), 5, b[hand], 8, 5)
        for finger in range(3):
            fx = side * (.37 + .035 * finger)
            g.tapered((fx, .99, -.08), (fx, .91, -.13), .025, .012, 5, b[hand], 5)
    for wrap_y in [1.16, 1.21, 1.26]:
        g.tapered((-.485, wrap_y, -.005), (-.315, wrap_y + .018, -.005), .010, .010, 4, b["Forearm_L"], 5)
    # Narrow trousers, high-laced road boots, knee articulation.
    for side, thigh, calf, foot in [(-1, "Thigh_L", "Calf_L", "Foot_L"), (1, "Thigh_R", "Calf_R", "Foot_R")]:
        x = side * .16
        g.tapered((x, .94, .01), (x, .49, .02), .125, .101, 1, b[thigh], 8)
        g.ellipsoid((x, .52, -.02), (.108, .105, .12), 5, b[calf], 8, 5)
        g.tapered((x, .48, .015), (x, .14, .015), .094, .072, 0, b[calf], 8)
        g.ellipsoid((x, .105, -.08), (.103, .105, .20), 5, b[foot], 8, 5)
        g.box((x, .15, -.205), (.205, .07, .17), 7, b[foot])
        g.tapered((x - .09, .24, -.12), (x + .09, .24, -.12), .015, .015, 6, b[foot], 6)
    animations = _human_animations("mira", b)
    return materials, bones, g, animations, make_weave_texture("mira", 14307)


def aldric_asset():
    materials = [
        mat("Aldric · slate-blue road mantle with embedded woven texture", (1, 1, 1), .93),
        mat("Worn blue-grey wool", (.21, .28, .34), .94),
        mat("Aged warm skin", (.59, .40, .31), .87),
        mat("Iron-grey hair and beard", (.37, .39, .38), .92),
        mat("Old road-warden steel", (.31, .38, .41), .59, .60),
        mat("Dulled oath-brass", (.57, .43, .25), .57, .48),
        mat("Dark scabbard leather", (.17, .105, .073), .92),
        mat("Plain training-sword iron", (.42, .48, .49), .47, .61),
        mat("Oxblood seal wax", (.32, .055, .058), .91),
        mat("Old hazel eyes", (.33, .20, .095), .36, 0, (.06, .026, .005)),
        mat("Stone-grey mantle lining", (.44, .49, .49), .96),
    ]
    g = HumanGeometry(len(materials))
    bones = ALDRIC_BONES
    b = {entry[0]: i for i, entry in enumerate(bones)}
    # Broad shoulders, weighted coat and a slightly stooped, worked posture.
    g.ellipsoid((0, 1.49, .015), (.34, .42, .225), 0, b["Chest"], 12, 7)
    g.ellipsoid((0, 1.49, -.18), (.225, .34, .055), 1, b["Chest"], 10, 6)
    g.tapered((0, 1.27, .02), (0, .24, .10), .34, .43, 0, b["Pelvis"], 12)
    # Mantle halves descend behind him. The split lets the boot line and belt remain clear.
    g.ribbon([(-.02, 2.03, .11), (-.34, 1.72, .30), (-.49, 1.22, .39), (-.32, .28, .38)], .34, 0, b["Mantle_L"])
    g.ribbon([(.02, 2.03, .11), (.34, 1.72, .30), (.48, 1.20, .40), (.30, .28, .39)], .31, 1, b["Mantle_R"])
    g.ribbon([(-.20, 1.58, .43), (-.36, 1.10, .51), (-.25, .33, .49)], .035, 10, b["Mantle_L"])
    g.ribbon([(.19, 1.58, .43), (.34, 1.07, .51), (.24, .32, .49)], .028, 5, b["Mantle_R"])
    # Practical cuirass panels and his deliberate, broken-crown clasp.
    g.ellipsoid((0, 1.62, -.23), (.30, .28, .065), 4, b["Chest"], 10, 6)
    g.ellipsoid((0, 1.62, -.285), (.245, .225, .035), 1, b["Chest"], 9, 5)
    for y, width in [(1.82,.39),(1.66,.43),(1.49,.36),(1.33,.28)]:
        g.box((0,y,-.313),(width,.035,.028),5,b["Chest"])
    # Crest is a split road-sign arch with the blank middle line, not a royal crown.
    g.tapered((-.105,1.81,-.338),(-.075,1.97,-.338),.024,.012,5,b["Chest"],6)
    g.tapered((-.075,1.97,-.338),(-.015,1.91,-.338),.012,.010,5,b["Chest"],6)
    g.tapered((.015,1.91,-.338),(.075,1.97,-.338),.010,.012,5,b["Chest"],6)
    g.tapered((.075,1.97,-.338),(.105,1.81,-.338),.012,.024,5,b["Chest"],6)
    # Three return seals in a worn chain: a visual reminder that he kept the order.
    for index in range(3):
        x = -.25 + index * .09
        g.ellipsoid((x, 1.12, -.245), (.044, .057, .026), 8, b["Pelvis"], 7, 4)
        g.box((x, 1.05, -.246), (.046, .05, .027), 5, b["Pelvis"])
    # Road sword at left hip, intentionally plain and practice blunted.
    g.tapered((-.35, .82, -.07), (-.33, 1.38, -.12), .043, .028, 6, b["Pelvis"], 7)
    g.tapered((-.33, 1.35, -.12), (-.31, 1.81, -.15), .028, .009, 7, b["Pelvis"], 6)
    g.tapered((-.43, 1.38, -.13), (-.23, 1.38, -.13), .025, .025, 5, b["Pelvis"], 7)
    g.box((-.33, 1.31, -.13), (.085, .12, .07), 5, b["Pelvis"])
    # Face: older jaw, restrained eyes, deep brow and a trimmed, segmented beard.
    _face(g, b, 2, 9, 3, 8, 3, 2.18, False)
    g.ellipsoid((0, 2.02, -.035), (.16, .14, .13), 3, b["Beard"], 9, 6)
    for side in (-1, 1):
        g.tapered((side * .14, 2.15, -.04), (side * .12, 1.99, -.18), .082, .055, 3, b["Beard"], 7)
    g.ellipsoid((0, 2.39, .03), (.251, .16, .23), 3, b["Head"], 11, 6)
    g.ellipsoid((-.11, 2.31, -.12), (.14, .14, .095), 3, b["Head"], 9, 5)
    g.tapered((-.20, 2.42, -.02), (-.27, 2.18, .03), .07, .02, 3, b["Head"], 6)
    # A deep crease above the eye and a lighter old scar interrupt his uniform look.
    g.tapered((-.15, 2.25, -.193), (-.04, 2.23, -.194), .011, .008, 8, b["Head"], 5)
    g.tapered((.10, 2.43, -.185), (.025, 2.31, -.205), .010, .003, 5, b["Head"], 5)
    g.ellipsoid((0, 1.89, -.035), (.238, .095, .19), 1, b["Neck"], 10, 5)
    g.tapered((-.07, 1.91, -.18), (.07, 1.78, -.29), .055, .012, 5, b["Chest"], 6)
    # A single battered shoulder plate and a stitched empty name-tab.
    g.ellipsoid((-.45, 1.93, .00), (.27, .21, .29), 4, b["Shoulder_L"], 9, 6)
    g.box((-.49, 1.78, -.22), (.21, .12, .035), 5, b["Shoulder_L"])
    g.box((.31, 1.69, -.19), (.085, .22, .03), 10, b["Chest"])
    for side, shoulder, arm, fore, hand in [(-1, "Shoulder_L", "Arm_L", "Forearm_L", "Hand_L"), (1, "Shoulder_R", "Arm_R", "Forearm_R", "Hand_R")]:
        g.ellipsoid((side*.39,1.76,.005),(.18,.17,.18),4 if side<0 else 1,b[shoulder],9,5)
        g.tapered((side*.40,1.79,0),(side*.43,1.40,-.01),.145,.12,1,b[arm],8)
        g.tapered((side*.43,1.40,-.01),(side*.44,1.04,-.02),.12,.09,1,b[fore],8)
        # Left glove is bare leather; right glove keeps the old oath plate.
        g.ellipsoid((side*.44,.97,-.035),(.09,.11,.08),6,b[hand],8,5)
        for finger in range(3):
            fx=side*(.40+finger*.035)
            g.tapered((fx,.96,-.08),(fx,.87,-.12),.027,.014,6,b[hand],5)
        if side > 0:
            g.ellipsoid((.44,1.22,-.11),(.12,.12,.055),4,b[fore],8,5)
    for side, thigh, calf, foot in [(-1,"Thigh_L","Calf_L","Foot_L"),(1,"Thigh_R","Calf_R","Foot_R")]:
        x=side*.20
        g.tapered((x,.94,.015),(x,.50,.018),.15,.125,1,b[thigh],8)
        g.ellipsoid((x,.52,-.02),(.128,.12,.13),4,b[calf],8,5)
        g.tapered((x,.48,.01),(x,.13,.018),.118,.088,6,b[calf],8)
        g.ellipsoid((x,.11,-.08),(.12,.11,.21),6,b[foot],8,5)
        g.box((x,.15,-.21),(.235,.075,.18),4,b[foot])
        g.tapered((x-.10,.38,-.13),(x+.10,.38,-.13),.014,.014,5,b[calf],6)
    animations = _human_animations("aldric", b)
    return materials, bones, g, animations, make_weave_texture("aldric", 91627)


def _human_animations(kind: str, bones: dict[str, int]):
    if kind == "mira":
        return [
            ("idle",2.5,[("Spine","x",[0,-.010,0,.01,0]),("Head","z",[0,.015,-.006,-.01,0]),("Braid_L","x",[0,.02,.035,.01,0]),("BraidTip_L","z",[0,.025,.045,.012,0]),("SashTail","x",[0,.03,.055,.018,0])]),
            ("walk",.78,[("Thigh_L","x",[-.42,0,.42,0,-.42]),("Thigh_R","x",[.42,0,-.42,0,.42]),("Calf_L","x",[.06,-.17,-.03,.16,.06]),("Calf_R","x",[-.03,.16,.06,-.17,-.03]),("Arm_L","x",[.24,0,-.24,0,.24]),("Arm_R","x",[-.27,0,.27,0,-.27]),("Braid_L","x",[0,.07,.02,-.07,0]),("SashTail","x",[0,.09,.02,-.09,0])]),
            ("run",.56,[("Thigh_L","x",[-.68,0,.68,0,-.68]),("Thigh_R","x",[.68,0,-.68,0,.68]),("Arm_L","x",[.38,0,-.38,0,.38]),("Arm_R","x",[-.40,0,.40,0,-.40]),("Spine","x",[-.08,-.09,-.08,-.07,-.08]),("BraidTip_L","z",[.06,-.08,.04,.09,.06]),("SashTail","x",[.10,-.12,-.03,.13,.10])]),
            ("interact",.92,[("Spine","x",[0,-.09,-.16,-.05,0]),("Head","x",[0,-.06,-.10,-.02,0]),("Arm_R","z",[0,-.23,-.48,-.16,0]),("Forearm_R","x",[0,-.10,-.21,-.07,0]),("Hand_R","z",[0,.12,.22,.06,0])]),
            ("talk",1.55,[("Spine","z",[0,-.035,-.015,.025,0]),("Head","z",[0,.03,-.045,.015,0]),("Arm_L","z",[0,.12,.18,.06,0]),("Forearm_L","z",[0,-.10,-.20,-.06,0]),("Hand_L","x",[0,-.10,-.20,-.08,0])]),
            ("gesture",1.35,[("Spine","x",[0,-.045,-.02,.04,0]),("Head","z",[0,.04,.08,.02,0]),("Arm_L","z",[0,.28,.68,.50,0]),("Forearm_L","x",[0,-.12,-.34,-.18,0]),("Hand_L","z",[0,.08,.16,.06,0]),("SashTail","x",[0,.05,.10,.04,0])]),
            ("attack",.48,[("Spine","z",[0,-.08,-.18,-.04,0]),("Arm_R","z",[0,-.10,-.64,-.20,0]),("Forearm_R","x",[0,-.18,-.37,-.08,0])]),
        ]
    return [
        ("idle",2.8,[("Spine","x",[0,-.022,-.025,-.015,0]),("Chest","z",[0,.010,0,-.01,0]),("Head","z",[0,.012,-.018,-.005,0]),("Mantle_L","x",[0,.018,.028,.01,0]),("Mantle_R","x",[0,-.015,-.025,-.008,0])]),
        ("walk",.96,[("Thigh_L","x",[-.35,0,.35,0,-.35]),("Thigh_R","x",[.35,0,-.35,0,.35]),("Calf_L","x",[.03,-.13,-.02,.13,.03]),("Calf_R","x",[-.02,.13,.03,-.13,-.02]),("Arm_L","x",[.12,0,-.12,0,.12]),("Arm_R","x",[-.15,0,.15,0,-.15]),("Mantle_L","x",[0,.05,.02,-.05,0]),("Mantle_R","x",[0,-.045,-.015,.045,0])]),
        ("run",.69,[("Thigh_L","x",[-.54,0,.54,0,-.54]),("Thigh_R","x",[.54,0,-.54,0,.54]),("Arm_L","x",[.25,0,-.25,0,.25]),("Arm_R","x",[-.28,0,.28,0,-.28]),("Spine","x",[-.05,-.06,-.05,-.04,-.05]),("MantleTail","x",[.04,-.07,.01,.06,.04])]),
        ("interact",1.12,[("Spine","x",[0,-.12,-.20,-.07,0]),("Head","x",[0,.035,.07,.02,0]),("Arm_R","z",[0,.08,.32,.12,0]),("Forearm_R","x",[0,-.12,-.29,-.12,0]),("Hand_R","z",[0,.06,.15,.04,0])]),
        ("talk",1.8,[("Spine","x",[0,-.035,-.025,.01,0]),("Chest","z",[0,-.025,-.01,.02,0]),("Head","z",[0,.02,-.04,-.012,0]),("Arm_R","z",[0,.10,.16,.06,0]),("Forearm_R","x",[0,-.08,-.16,-.06,0])]),
        ("gesture",1.65,[("Spine","z",[0,-.04,-.06,-.015,0]),("Head","z",[0,-.035,-.09,-.025,0]),("Arm_L","z",[0,.18,.42,.28,0]),("Forearm_L","x",[0,-.10,-.26,-.10,0]),("Hand_L","z",[0,.03,.12,.04,0])]),
        ("attack",.72,[("Spine","z",[0,-.08,-.15,-.04,0]),("Arm_R","x",[0,.16,.72,.25,0]),("Forearm_R","x",[0,-.12,-.48,-.15,0]),("Arm_L","z",[0,.10,.22,.08,0])]),
    ]


def build_one(name: str, builder, output_name: str) -> Path:
    materials, bones, geometry, animations, texture = builder()
    data = rig.encode_gltf(name, materials, bones, geometry, animations)
    data = texture_embed.embed_texture(data, texture, 0)
    output = ROOT / "characters" / output_name
    output.write_bytes(data)
    vertices = sum(len(group["p"]) // 3 for group in geometry.groups.values())
    print(f"Wrote {output.name}: {len(data):,} bytes, {len(bones)} bones, {vertices:,} vertices, embedded cloth atlas, {len(animations)} clips")
    return output


def main() -> None:
    (ROOT / "characters").mkdir(parents=True, exist_ok=True)
    build_one("MiraRedthread", mira_asset, "mira_redthread.glb")
    build_one("SirAldricRoadwarden", aldric_asset, "aldric_roadwarden.glb")


if __name__ == "__main__":
    main()
