"""Generate three original, low-poly, textured and skinned regional cast GLBs."""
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
import make_story_npc_models as story


# A shared anatomical vocabulary keeps clip authoring compact; the costume
# silhouettes, palette, hair, and story props remain character-specific.
CAST_BONES = [
    ("Root", -1, (0, 0, 0)), ("Pelvis", 0, (0, .91, 0)),
    ("Spine", 1, (0, .30, 0)), ("Chest", 2, (0, .35, 0)),
    ("Neck", 3, (0, .24, 0)), ("Head", 4, (0, .20, 0)),
    ("HairTail_L", 5, (-.06, -.03, .035)), ("HairTip_L", 6, (-.015, -.25, .045)),
    ("HairTail_R", 5, (.06, -.03, .035)), ("HairTip_R", 8, (.015, -.24, .045)),
    ("Shoulder_L", 3, (-.35, .01, 0)), ("Arm_L", 10, (-.02, -.02, 0)),
    ("Forearm_L", 11, (-.01, -.34, 0)), ("Hand_L", 12, (0, -.33, 0)),
    ("Shoulder_R", 3, (.35, .01, 0)), ("Arm_R", 14, (.02, -.02, 0)),
    ("Forearm_R", 15, (.01, -.34, 0)), ("Hand_R", 16, (0, -.33, 0)),
    ("Thigh_L", 1, (-.17, -.03, 0)), ("Calf_L", 18, (0, -.42, 0)),
    ("Foot_L", 19, (0, -.36, -.02)), ("Thigh_R", 1, (.17, -.03, 0)),
    ("Calf_R", 21, (0, -.42, 0)), ("Foot_R", 22, (0, -.36, -.02)),
    ("CoatTail_L", 1, (-.12, -.15, .11)), ("CoatTail_R", 1, (.12, -.15, .11)),
    ("SashTail", 3, (.08, .07, .11)), ("Mantle_L", 3, (-.19, .09, .10)),
    ("Mantle_R", 3, (.19, .09, .10)), ("HipProp", 1, (.25, .11, -.11)),
    ("LedgerProp", 1, (-.26, .11, -.12)),
]


def _indices() -> dict[str, int]:
    return {entry[0]: index for index, entry in enumerate(CAST_BONES)}


def _material(name, color, roughness=.85, metallic=0.0, emission=None):
    return story.mat(name, color, roughness, metallic, emission)


def make_cast_atlas(kind: str, seed: int) -> bytes:
    """A tiny deterministic region textile atlas: weave plus role-specific motifs."""
    palettes = {
        "elowen": ((164, 157, 123), (183, 177, 145), (202, 193, 158), (219, 207, 174)),
        "rook": ((33, 43, 57), (43, 55, 70), (55, 67, 80), (69, 78, 88)),
        # Near-ivory thread values multiply the dark wine material tint below.
        # This keeps the woven bell-hem texture while preventing sunlit wool
        # from washing out to pale grey in the Compatibility renderer.
        "nessa": ((205, 187, 208), (222, 201, 216), (238, 218, 226), (250, 234, 236)),
    }
    palette = palettes[kind]
    rng = random.Random(seed)
    size = 128
    pixels = bytearray()
    for y in range(size):
        for x in range(size):
            u, v = x / size, y / size
            weave = math.sin(math.tau * (u * 13 + v * .08)) * math.sin(math.tau * (v * 12 - u * .07))
            if kind == "elowen":
                motif = math.sin(math.tau * (v * 3 + math.sin(math.tau * u * 2) * .025)) * .30
                motif += math.cos(math.tau * (u * 4 + v * .17)) * .12
            elif kind == "rook":
                # Hairline horizontal census bands with occasional tally ticks.
                motif = math.sin(math.tau * v * 8) * .28
                tick = abs(math.sin(math.tau * u * 15)) < .10 and int(v * 8) % 2 == 0
                motif += .20 if tick else 0.0
            else:
                # Broken bell-hem rings, like stitched sound ripples in wool.
                radial = math.sin(math.tau * (v * 4 + math.sin(math.tau * u * 2) * .06))
                motif = radial * .31
            noise = rng.randrange(-3, 4)
            selector = weave * .23 + motif + noise * .025
            index = 0 if selector < -.35 else (1 if selector < -.02 else (2 if selector < .35 else 3))
            base = palette[index]
            pixels.extend(max(0, min(255, channel + noise)) for channel in base)
            pixels.append(255)
    scanlines = b"".join(b"\0" + pixels[y * size * 4:(y + 1) * size * 4] for y in range(size))
    png = (b"\x89PNG\r\n\x1a\n"
           + story.png_chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0))
           + story.png_chunk(b"IDAT", zlib.compress(scanlines, 9))
           + story.png_chunk(b"IEND", b""))
    return png


def _face(g, b, skin, eye, brow, lip, hair, head_y, female=True):
    story._face(g, b, skin, eye, brow, lip, hair, head_y, female)


def _body(g, b, cloth, undercloth, skin, leather, boot, width=.32, hem_material=None):
    """Shared articulated anatomical base, dressed over by each authored design."""
    hem_material = cloth if hem_material is None else hem_material
    g.ellipsoid((0, 1.48, .01), (width, .405, .205), cloth, b["Chest"], 12, 7)
    g.ellipsoid((0, 1.48, -.175), (width * .66, .335, .055), undercloth, b["Chest"], 10, 6)
    g.tapered((0, 1.25, .01), (0, .42, .05), width * .91, width * 1.03, cloth, b["Pelvis"], 11)
    for side, shoulder, arm, fore, hand, thigh, calf, foot in [
        (-1, "Shoulder_L", "Arm_L", "Forearm_L", "Hand_L", "Thigh_L", "Calf_L", "Foot_L"),
        (1, "Shoulder_R", "Arm_R", "Forearm_R", "Hand_R", "Thigh_R", "Calf_R", "Foot_R"),
    ]:
        x = side * width * 1.13
        g.ellipsoid((x, 1.77, 0), (.175, .16, .17), cloth, b[shoulder], 9, 5)
        g.tapered((x, 1.77, 0), (x * 1.05, 1.42, -.01), .132, .108, cloth, b[arm], 8)
        g.tapered((x * 1.05, 1.42, -.01), (x * 1.08, 1.08, -.025), .106, .080, undercloth, b[fore], 8)
        g.ellipsoid((x * 1.08, 1.01, -.04), (.073, .10, .067), skin, b[hand], 8, 5)
        for finger in range(3):
            fx = x * 1.08 + side * (finger - 1) * .034
            g.tapered((fx, .98, -.075), (fx + side * .006, .90, -.10), .023, .012, skin, b[hand], 5)
        leg_x = side * .17
        g.tapered((leg_x, .93, .01), (leg_x, .51, .02), .132, .105, undercloth, b[thigh], 8)
        g.ellipsoid((leg_x, .51, -.01), (.11, .10, .12), leather, b[calf], 8, 5)
        g.tapered((leg_x, .47, .01), (leg_x, .13, .02), .094, .072, undercloth, b[calf], 8)
        g.ellipsoid((leg_x, .105, -.07), (.105, .10, .19), boot, b[foot], 8, 5)
        g.tapered((leg_x - .085, .21, -.13), (leg_x + .085, .21, -.13), .012, .012, 5 if leather != boot else boot, b[foot], 5)
    return hem_material


def elowen_asset():
    materials = [
        _material("Elowen · oat and sage healer's wool atlas", (1, 1, 1), .96),
        _material("Deep river-teal underdress", (.12, .28, .27), .94),
        _material("Warm freckled skin", (.73, .49, .38), .85),
        _material("Ash-gold hair", (.48, .34, .19), .88),
        _material("Old brass herb fittings", (.56, .40, .18), .48, .52),
        _material("Waxed herb leather", (.27, .19, .12), .93),
        _material("Amber memory glass", (.72, .42, .13), .27, .22, (.17, .075, .018)),
        _material("Sage thread and living ward", (.34, .51, .38), .91),
        _material("Hazel eyes", (.34, .19, .075), .30, 0, (.055, .018, .005)),
        _material("Clay-red stitch", (.49, .21, .13), .9),
        _material("Soft linen", (.79, .73, .60), .97),
    ]
    g = story.HumanGeometry(len(materials))
    b = _indices()
    _body(g, b, 0, 1, 2, 5, 5, .33)
    # An asymmetrical healer's shawl leaves her open hand and working arm visible.
    g.ribbon([(-.10, 2.02, .12), (-.34, 1.82, .26), (-.50, 1.42, .35), (-.38, .86, .38)], .34, 0, b["Mantle_L"])
    g.ribbon([(-.08, 1.96, .22), (-.26, 1.76, .35), (-.39, 1.39, .44), (-.31, .94, .44)], .045, 7, b["Mantle_L"])
    g.ribbon([(.03, 1.91, .20), (.29, 1.78, .34), (.42, 1.50, .39)], .20, 10, b["Mantle_R"])
    # Split apron, stitched hems and a three-ring memory ward (not a church cross).
    g.ribbon([(-.25, 1.26, -.04), (-.31, .83, -.08), (-.24, .42, -.05), (-.025, .43, -.08)], .24, 10, b["CoatTail_L"])
    g.ribbon([(.04, 1.26, -.04), (.30, .84, -.08), (.24, .42, -.05), (.025, .43, -.08)], .24, 0, b["CoatTail_R"])
    for side, hem_bone in [(-1, "CoatTail_L"), (1, "CoatTail_R")]:
        g.tapered((side * .12, .49, -.17), (side * .30, .49, -.17), .012, .012, 7, b[hem_bone], 5)
    g.ellipsoid((0, 1.84, -.255), (.12, .10, .035), 4, b["Chest"], 8, 5)
    for i, x in enumerate([-.075, 0, .075]):
        g.ellipsoid((x, 1.84 + (0.035 if i == 1 else 0), -.29), (.032, .042, .018), 6 if i == 1 else 7, b["Chest"], 7, 4)
    # Herb and memory kit: a broad apothecary satchel, vials, dried stems and linen.
    g.ellipsoid((-.34, .94, .09), (.18, .23, .14), 5, b["HipProp"], 9, 6)
    g.ribbon([(-.46, 1.06, -.03), (-.35, .93, -.08), (-.22, .83, -.03)], .16, 10, b["HipProp"])
    for i in range(3):
        x = -.40 + i * .085
        g.tapered((x, 1.04, -.08), (x + .015, .81, -.13), .043, .03, 4, b["HipProp"], 6)
        g.ellipsoid((x + .015, .81, -.13), (.031, .045, .032), 6 if i == 1 else 7, b["HipProp"], 7, 4)
    for i in range(4):
        x = .17 + i * .06
        g.tapered((x, 1.79, -.16), (x + .08, 1.86 - i * .02, -.18), .012, .005, 7, b["Chest"], 5)
    # Face: silver-gold temple streak, soft low bun, and braid bound in sage thread.
    _face(g, b, 2, 8, 3, 9, 3, 2.18, True)
    g.ellipsoid((0, 2.41, .03), (.24, .155, .215), 3, b["Head"], 11, 6)
    g.ellipsoid((0, 2.32, .205), (.18, .13, .10), 3, b["Head"], 9, 5)
    g.ellipsoid((.13, 2.42, -.045), (.065, .055, .042), 10, b["Head"], 8, 5)
    g.tapered((-.20, 2.36, .04), (-.30, 2.13, .08), .075, .050, 3, b["HairTail_L"], 7)
    g.tapered((-.30, 2.13, .08), (-.31, 1.93, .12), .05, .028, 3, b["HairTip_L"], 7)
    for y in [2.17, 2.04, 1.95]:
        g.tapered((-.35, y, .08), (-.28, y - .015, .09), .010, .009, 7, b["HairTip_L"], 5)
    g.ellipsoid((0, 1.89, .01), (.245, .09, .20), 0, b["Neck"], 10, 5)
    # Small palm ward, deliberately painted on her hand rather than worn as rank.
    g.ellipsoid((.39, 1.025, -.109), (.028, .035, .014), 7, b["Hand_R"], 7, 4)
    # Wool boots have a pale, salt-worn cuff and practical ankle wrap.
    for side in [-1, 1]:
        x = side * .17
        g.tapered((x - .07, .25, -.13), (x + .07, .25, -.13), .014, .014, 4, b["Foot_L"] if side < 0 else b["Foot_R"], 5)
    return materials, CAST_BONES, g, _animations("elowen", b)


def rook_asset():
    materials = [
        _material("Ysabet Rook · harbor census coat atlas", (1, 1, 1), .91),
        _material("Ink-dark tailored wool", (.09, .13, .18), .93),
        _material("Deep olive-brown skin", (.45, .29, .21), .82),
        _material("Black hair with ash streak", (.10, .09, .085), .91),
        _material("Gullwatch brass authority seals", (.53, .38, .17), .50, .58),
        _material("Salt-stiff leather case", (.19, .13, .09), .92),
        _material("Census parchment", (.74, .67, .50), .98),
        _material("Dried blue-black ink", (.055, .09, .12), .45),
        _material("Dark amber eyes", (.25, .12, .045), .31, 0, (.04, .012, .002)),
        _material("Oxblood tally wax", (.33, .075, .07), .92),
        _material("Slate harbor mantle", (.22, .28, .34), .90),
    ]
    g = story.HumanGeometry(len(materials))
    b = _indices()
    _body(g, b, 0, 1, 2, 5, 5, .34)
    # Crisp shoulder line and long split magistrate's coat: clerical, not knightly.
    g.ribbon([(-.33, 1.93, .10), (-.51, 1.73, .19), (-.48, 1.39, .24), (-.35, 1.12, .25)], .29, 10, b["Mantle_L"])
    g.ribbon([(.34, 1.93, .10), (.50, 1.72, .20), (.49, 1.39, .26), (.36, 1.10, .26)], .29, 10, b["Mantle_R"])
    g.ribbon([(-.23, 1.24, -.02), (-.31, .80, -.02), (-.28, .28, .08), (-.03, .27, .02)], .29, 0, b["CoatTail_L"])
    g.ribbon([(.02, 1.24, -.02), (.31, .80, -.02), (.28, .28, .08), (.03, .27, .02)], .29, 0, b["CoatTail_R"])
    # High linen collar, severe lapels and measured brass buttons.
    # The standing collar frames the jaw but stays below the chin; keep the
    # face readable in close dialogue shots rather than burying it in cloth.
    g.box((-.15, 1.71, -.205), (.13, .30, .075), 10, b["Chest"])
    g.box((.15, 1.71, -.205), (.13, .30, .075), 10, b["Chest"])
    g.ribbon([(-.22, 1.82, -.25), (-.06, 1.57, -.30), (-.13, 1.30, -.27)], .085, 6, b["Chest"])
    g.ribbon([(.22, 1.82, -.25), (.06, 1.57, -.30), (.13, 1.30, -.27)], .085, 6, b["Chest"])
    for y in [1.57, 1.41, 1.25, 1.09]:
        g.ellipsoid((0, y, -.28), (.035, .036, .016), 4, b["Chest"], 7, 4)
    # A diagonal harbor sash carries real records: leather case, docket leaves,
    # three numbered brass passenger tags and a glass seal with Rook's notch.
    g.tapered((-.30, 1.82, -.11), (.26, 1.10, -.25), .055, .048, 5, b["Chest"], 7)
    g.tapered((-.31, 1.83, -.145), (.25, 1.11, -.29), .018, .015, 4, b["Chest"], 5)
    g.box((-.31, 1.05, -.26), (.35, .42, .17), 5, b["LedgerProp"])
    g.box((-.31, 1.06, -.354), (.28, .32, .025), 6, b["LedgerProp"])
    g.box((-.31, 1.06, -.373), (.22, .015, .008), 7, b["LedgerProp"])
    g.box((-.31, .97, -.375), (.20, .012, .008), 7, b["LedgerProp"])
    for i in range(3):
        x = .19 + i * .065
        g.ellipsoid((x, 1.11, -.32), (.035, .07, .023), 4, b["Pelvis"], 7, 4)
        g.box((x, 1.11, -.347), (.018, .07, .01), 9, b["Pelvis"])
    g.ellipsoid((-.23, 1.38, -.34), (.075, .08, .026), 9, b["Chest"], 8, 5)
    # The small Gullwatch pin is a gull above three tide-lines, her office's
    # harbor mark rather than a generic royal crest.
    g.tapered((.075, 1.77, -.323), (.15, 1.83, -.33), .014, .008, 4, b["Chest"], 5)
    g.tapered((.15, 1.83, -.33), (.225, 1.77, -.323), .008, .014, 4, b["Chest"], 5)
    for index in range(3):
        y = 1.70 - index * .025
        g.tapered((.105, y, -.32), (.195, y, -.32), .007, .007, 4, b["Chest"], 5)
    g.tapered((.19, 1.70, -.24), (.30, 1.84, -.28), .009, .004, 7, b["Chest"], 5)  # tucked quill
    # Face: close-set intent, a single grey temple streak and compact tied hair.
    _face(g, b, 2, 8, 3, 9, 3, 2.18, True)
    g.ellipsoid((0, 2.40, .025), (.245, .16, .22), 3, b["Head"], 11, 6)
    g.ellipsoid((0, 2.34, .21), (.17, .13, .09), 3, b["Head"], 9, 5)
    g.ellipsoid((-.14, 2.41, -.06), (.05, .05, .035), 6, b["Head"], 7, 4)
    g.tapered((.21, 2.36, .06), (.29, 2.20, .10), .055, .034, 3, b["HairTail_R"], 6)
    g.tapered((.29, 2.20, .10), (.28, 2.04, .11), .034, .021, 3, b["HairTip_R"], 6)
    # A faint scar through one brow and ink stain across the working glove.
    g.tapered((.05, 2.25, -.194), (.14, 2.31, -.185), .009, .006, 6, b["Head"], 5)
    g.ellipsoid((.40, 1.00, -.105), (.043, .06, .018), 7, b["Hand_R"], 7, 4)
    # Hem ticks are tally marks, not decorative trim.
    for side, bone in [(-1, "CoatTail_L"), (1, "CoatTail_R")]:
        for i in range(3):
            y = .38 + i * .045
            g.tapered((side * .20, y, -.155), (side * (.27 if i % 2 else .24), y + .025, -.15), .009, .007, 4, b[bone], 5)
    return materials, CAST_BONES, g, _animations("rook", b)


def nessa_asset():
    materials = [
        _material("Nessa · deep mulberry bellkeeper wool atlas", (.22, .12, .20), .96),
        _material("Smoke-blue travel layers", (.19, .25, .30), .94),
        _material("Peach freckled skin", (.78, .52, .40), .85),
        _material("Chestnut curls", (.27, .12, .075), .92),
        _material("Bell bronze and lamp brass", (.56, .36, .12), .49, .60),
        _material("Old candle leather", (.26, .17, .12), .93),
        _material("Honey lamp glass", (.65, .36, .11), .24, .15, (.28, .14, .04)),
        _material("Oat linen and candle wraps", (.71, .63, .48), .98),
        _material("Warm green-brown eyes", (.28, .20, .095), .31, 0, (.04, .022, .006)),
        _material("Old wax and faded red thread", (.43, .17, .14), .91),
        _material("Lantern soot", (.10, .10, .095), .86),
    ]
    g = story.HumanGeometry(len(materials))
    b = _indices()
    _body(g, b, 0, 1, 2, 5, 5, .31)
    # Compact bell-shaped wrap skirt and a huge weather shawl make her silhouette
    # broad at the shoulders and short at the ankles, unlike Mira's road coat.
    g.ribbon([(-.05, 2.00, .12), (-.37, 1.77, .30), (-.45, 1.37, .34), (-.30, 1.16, .31)], .34, 0, b["Mantle_L"])
    g.ribbon([(.08, 1.99, .14), (.37, 1.75, .30), (.44, 1.40, .34), (.33, 1.17, .31)], .33, 0, b["Mantle_R"])
    g.ribbon([(-.23, 1.28, .02), (-.33, .78, .07), (-.35, .42, .10), (-.02, .40, .02)], .32, 0, b["CoatTail_L"])
    g.ribbon([(.02, 1.28, .02), (.33, .78, .07), (.35, .42, .10), (.02, .40, .02)], .32, 0, b["CoatTail_R"])
    for side, bone in [(-1, "CoatTail_L"), (1, "CoatTail_R")]:
        # Three uneven candle-wax stitch marks echo her village's three lamps.
        for i in range(3):
            x = side * (.12 + .055 * i)
            g.ellipsoid((x, .56 + i * .06, -.12), (.022, .027, .012), 7, b[bone], 6, 4)
    g.ribbon([(-.19, 1.85, -.20), (0, 1.65, -.28), (.19, 1.37, -.25)], .13, 7, b["Chest"])
    # Her lantern is a useful old village tool, not a magic weapon: cross frame,
    # honey glass, carrying ring, three stub candles and a small folk-bell.
    g.box((.38, 1.02, -.25), (.22, .31, .18), 10, b["HipProp"])
    g.box((.38, 1.02, -.352), (.15, .22, .025), 6, b["HipProp"])
    for x in [.28, .48]:
        g.tapered((x, .84, -.37), (x, 1.20, -.37), .012, .012, 4, b["HipProp"], 5)
    g.tapered((.27, 1.20, -.37), (.49, 1.20, -.37), .012, .012, 4, b["HipProp"], 5)
    g.ellipsoid((.38, 1.24, -.36), (.06, .035, .028), 4, b["HipProp"], 7, 4)
    for x in [.34, .38, .42]:
        g.tapered((x, 1.10, -.39), (x, 1.16, -.39), .012, .004, 7, b["HipProp"], 5)
    g.tapered((-.34, 1.06, -.10), (-.38, .82, -.12), .016, .009, 4, b["HipProp"], 5)
    g.ellipsoid((-.38, .79, -.12), (.09, .075, .055), 4, b["HipProp"], 8, 5)
    g.ellipsoid((-.38, .71, -.15), (.025, .055, .022), 4, b["HipProp"], 6, 4)
    # Face has copper freckles and short twin plaits, tied with thread, no hood.
    _face(g, b, 2, 8, 3, 9, 3, 2.18, True)
    g.ellipsoid((0, 2.40, .025), (.24, .16, .22), 3, b["Head"], 11, 6)
    g.ellipsoid((-.15, 2.33, -.08), (.12, .15, .13), 3, b["Head"], 9, 5)
    g.ellipsoid((.15, 2.33, -.08), (.12, .15, .13), 3, b["Head"], 9, 5)
    g.tapered((-.20, 2.34, .03), (-.26, 2.10, .08), .072, .048, 3, b["HairTail_L"], 7)
    g.tapered((-.26, 2.10, .08), (-.23, 1.94, .11), .048, .028, 3, b["HairTip_L"], 7)
    g.tapered((.20, 2.34, .03), (.27, 2.12, .08), .072, .048, 3, b["HairTail_R"], 7)
    g.tapered((.27, 2.12, .08), (.25, 1.96, .11), .048, .028, 3, b["HairTip_R"], 7)
    for y in [2.18, 2.04]:
        g.tapered((-.28, y, .07), (-.22, y - .012, .085), .010, .009, 9, b["HairTip_L"], 5)
        g.tapered((.22, y, .085), (.28, y - .012, .07), .010, .009, 9, b["HairTip_R"], 5)
    for side in [-1, 1]:
        g.ellipsoid((side * .055, 2.13, -.209), (.013, .015, .009), 9, b["Head"], 6, 4)
    g.ellipsoid((0, 1.90, .0), (.22, .085, .18), 0, b["Neck"], 10, 5)
    # Worn wick case and chalk roll identify her as the keeper of the village lamps.
    g.box((-.33, .92, .15), (.20, .26, .16), 5, b["HipProp"])
    g.box((-.33, .90, .06), (.15, .15, .025), 7, b["HipProp"])
    g.tapered((-.41, 1.02, .02), (-.24, 1.02, .02), .011, .011, 9, b["HipProp"], 5)
    return materials, CAST_BONES, g, _animations("nessa", b)


def _animations(kind: str, b: dict[str, int]):
    if kind == "elowen":
        return [
            ("idle", 2.8, [("Spine", "x", [0, -.018, -.012, .008, 0]), ("Head", "z", [0, .014, -.018, .008, 0]), ("HairTip_L", "z", [0, .016, .028, .012, 0]), ("Mantle_L", "x", [0, .012, .020, .008, 0])]),
            ("walk", .92, [("Thigh_L", "x", [-.34, 0, .34, 0, -.34]), ("Thigh_R", "x", [.34, 0, -.34, 0, .34]), ("Arm_L", "x", [.12, 0, -.12, 0, .12]), ("Arm_R", "x", [-.14, 0, .14, 0, -.14]), ("CoatTail_L", "x", [0, .06, .02, -.05, 0])]),
            ("run", .68, [("Thigh_L", "x", [-.55, 0, .55, 0, -.55]), ("Thigh_R", "x", [.55, 0, -.55, 0, .55]), ("Arm_L", "x", [.24, 0, -.24, 0, .24]), ("Arm_R", "x", [-.27, 0, .27, 0, -.27]), ("Spine", "x", [-.045, -.06, -.045, -.035, -.045]), ("SashTail", "x", [.06, -.08, -.02, .09, .06])]),
            ("interact", 1.05, [("Spine", "x", [0, -.08, -.15, -.04, 0]), ("Head", "x", [0, -.05, -.08, -.01, 0]), ("Arm_R", "z", [0, -.16, -.35, -.12, 0]), ("Forearm_R", "x", [0, -.08, -.18, -.05, 0]), ("Hand_R", "z", [0, .05, .12, .04, 0])]),
            ("talk", 1.65, [("Spine", "x", [0, -.02, -.015, .01, 0]), ("Head", "z", [0, .025, -.025, .01, 0]), ("Arm_L", "z", [0, .09, .16, .05, 0]), ("Hand_L", "z", [0, .04, .08, .02, 0])]),
            ("gesture", 1.55, [("Spine", "x", [0, -.025, -.035, -.015, 0]), ("Head", "z", [0, .015, -.03, -.01, 0]), ("Arm_L", "z", [0, .25, .55, .39, 0]), ("Arm_R", "z", [0, -.20, -.45, -.29, 0]), ("Forearm_L", "x", [0, -.12, -.24, -.10, 0]), ("Forearm_R", "x", [0, -.09, -.20, -.08, 0])]),
            ("attack", .58, [("Spine", "z", [0, -.07, -.13, -.03, 0]), ("Arm_R", "z", [0, -.12, -.53, -.18, 0]), ("Forearm_R", "x", [0, -.12, -.31, -.08, 0])]),
        ]
    if kind == "rook":
        return [
            ("idle", 2.9, [("Spine", "x", [0, -.014, -.018, -.006, 0]), ("Head", "z", [0, .010, -.012, -.003, 0]), ("HairTip_R", "z", [0, .01, .018, .006, 0]), ("Mantle_R", "x", [0, -.012, -.02, -.007, 0])]),
            ("walk", 1.0, [("Thigh_L", "x", [-.30, 0, .30, 0, -.30]), ("Thigh_R", "x", [.30, 0, -.30, 0, .30]), ("Arm_L", "x", [.08, 0, -.08, 0, .08]), ("Arm_R", "x", [-.07, 0, .07, 0, -.07]), ("CoatTail_L", "x", [0, .025, .01, -.02, 0]), ("CoatTail_R", "x", [0, -.025, -.01, .02, 0])]),
            ("run", .74, [("Thigh_L", "x", [-.49, 0, .49, 0, -.49]), ("Thigh_R", "x", [.49, 0, -.49, 0, .49]), ("Arm_L", "x", [.18, 0, -.18, 0, .18]), ("Arm_R", "x", [-.16, 0, .16, 0, -.16]), ("Spine", "x", [-.035, -.045, -.035, -.025, -.035])]),
            ("interact", 1.1, [("Spine", "x", [0, -.08, -.12, -.04, 0]), ("Head", "x", [0, .025, .05, .01, 0]), ("Arm_R", "z", [0, .12, .28, .10, 0]), ("Forearm_R", "x", [0, -.08, -.22, -.06, 0]), ("Hand_R", "z", [0, .08, .16, .06, 0])]),
            ("talk", 1.75, [("Spine", "x", [0, -.018, -.025, -.005, 0]), ("Head", "z", [0, .018, -.028, -.005, 0]), ("Arm_R", "z", [0, .045, .085, .02, 0]), ("Forearm_R", "x", [0, -.05, -.10, -.04, 0])]),
            ("gesture", 1.6, [("Spine", "x", [0, -.018, -.05, -.02, 0]), ("Head", "z", [0, -.01, -.06, -.015, 0]), ("Arm_R", "z", [0, .18, .36, .23, 0]), ("Forearm_R", "x", [0, -.10, -.22, -.10, 0]), ("Hand_R", "z", [0, .05, .12, .04, 0]), ("LedgerProp", "z", [0, .01, .015, .005, 0])]),
            ("attack", .62, [("Spine", "z", [0, -.06, -.13, -.04, 0]), ("Arm_R", "x", [0, .10, .52, .18, 0]), ("Forearm_R", "x", [0, -.12, -.34, -.10, 0])]),
        ]
    return [
        ("idle", 2.65, [("Spine", "x", [0, -.014, -.02, -.005, 0]), ("Head", "z", [0, .022, -.025, .01, 0]), ("HairTip_L", "z", [0, .025, .04, .012, 0]), ("HairTip_R", "z", [0, -.018, -.03, -.009, 0]), ("HipProp", "z", [0, .012, .02, .005, 0])]),
        ("walk", .86, [("Thigh_L", "x", [-.39, 0, .39, 0, -.39]), ("Thigh_R", "x", [.39, 0, -.39, 0, .39]), ("Arm_L", "x", [.18, 0, -.18, 0, .18]), ("Arm_R", "x", [-.19, 0, .19, 0, -.19]), ("HairTip_L", "z", [0, .055, .015, -.05, 0]), ("HairTip_R", "z", [0, -.05, -.012, .045, 0]), ("CoatTail_L", "x", [0, .05, .02, -.04, 0])]),
        ("run", .62, [("Thigh_L", "x", [-.62, 0, .62, 0, -.62]), ("Thigh_R", "x", [.62, 0, -.62, 0, .62]), ("Arm_L", "x", [.32, 0, -.32, 0, .32]), ("Arm_R", "x", [-.34, 0, .34, 0, -.34]), ("Spine", "x", [-.06, -.08, -.055, -.04, -.06]), ("HairTip_L", "z", [.05, -.08, .03, .10, .05]), ("HairTip_R", "z", [-.04, .08, -.02, -.09, -.04]), ("HipProp", "z", [0, .035, -.01, -.03, 0])]),
        ("interact", .98, [("Spine", "x", [0, -.07, -.13, -.04, 0]), ("Head", "x", [0, -.035, -.07, -.01, 0]), ("Arm_R", "z", [0, -.12, -.39, -.15, 0]), ("Forearm_R", "x", [0, -.10, -.24, -.06, 0]), ("Hand_R", "z", [0, .06, .16, .04, 0]), ("HipProp", "z", [0, .025, .04, .012, 0])]),
        ("talk", 1.6, [("Spine", "x", [0, -.02, -.03, -.005, 0]), ("Head", "z", [0, .025, -.035, .014, 0]), ("Arm_L", "z", [0, .08, .16, .06, 0]), ("Hand_L", "z", [0, .05, .10, .025, 0]), ("HairTip_R", "z", [0, .02, .032, .01, 0])]),
        ("gesture", 1.4, [("Spine", "x", [0, -.02, -.06, -.025, 0]), ("Head", "z", [0, .04, .09, .03, 0]), ("Arm_L", "z", [0, .22, .52, .34, 0]), ("Forearm_L", "x", [0, -.10, -.28, -.12, 0]), ("Arm_R", "z", [0, -.08, -.23, -.12, 0]), ("HipProp", "z", [0, .035, .06, .02, 0])]),
        ("attack", .54, [("Spine", "z", [0, -.07, -.14, -.04, 0]), ("Arm_R", "z", [0, -.15, -.58, -.20, 0]), ("Forearm_R", "x", [0, -.15, -.34, -.08, 0])]),
    ]


def build_one(gltf_name: str, output_name: str, builder, atlas_kind: str, seed: int) -> None:
    materials, bones, geometry, animation_specs = builder()
    data = rig.encode_gltf(gltf_name, materials, bones, geometry, animation_specs)
    data = texture_embed.embed_texture(data, make_cast_atlas(atlas_kind, seed), 0)
    output = ROOT / "characters" / output_name
    output.write_bytes(data)
    vertices = sum(len(group["p"]) // 3 for group in geometry.groups.values())
    print(f"Wrote {output.name}: {len(data):,} bytes, {len(bones)} bones, {vertices:,} vertices, embedded {atlas_kind} atlas, {len(animation_specs)} clips")


def _build_elowen():
    return elowen_asset()


def _build_rook():
    return rook_asset()


def _build_nessa():
    return nessa_asset()


def main() -> None:
    (ROOT / "characters").mkdir(parents=True, exist_ok=True)
    build_one("SisterElowen", "sister_elowen.glb", _build_elowen, "elowen", 71293)
    build_one("YsabetRook", "ysabet_rook.glb", _build_rook, "rook", 128911)
    build_one("NessaBellkeeper", "nessa_bellkeeper.glb", _build_nessa, "nessa", 30281)


if __name__ == "__main__":
    main()
