"""Generate eight compact, original Ashen Crown wildlife GLBs.

Every model has a distinct low-poly anatomy, a small embedded 128px coat atlas,
and looping idle/walk/run clips. Geometry and texture seeds are deterministic.
"""
from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(Path(__file__).resolve().parent))
import make_boss_models as riglib
import make_wildlife_models as coats
from make_regional_wildlife import mat


def _bone_index(bones):
    return {name: index for index, (name, _parent, _position) in enumerate(bones)}


def millstream_otter(geo):
    bones = [
        ("Root", -1, (0, 0, 0)), ("Pelvis", 0, (0, .46, .22)), ("Spine", 1, (0, .08, -.28)),
        ("Shoulder", 2, (0, .08, -.27)), ("Neck", 3, (0, .07, -.30)), ("Head", 4, (0, .09, -.18)),
        ("TailBase", 1, (0, .00, .40)), ("TailMid", 6, (0, .00, .38)), ("TailTip", 7, (0, .00, .33)),
        ("Fore_L", 3, (-.22, -.13, -.18)), ("ForeFoot_L", 9, (0, -.16, -.03)),
        ("Fore_R", 3, (.22, -.13, -.18)), ("ForeFoot_R", 11, (0, -.16, -.03)),
        ("Hind_L", 1, (-.23, -.12, .20)), ("HindFoot_L", 13, (0, -.17, .02)),
        ("Hind_R", 1, (.23, -.12, .20)), ("HindFoot_R", 15, (0, -.17, .02)),
    ]
    b = _bone_index(bones)
    geo.ellipsoid((0, .56, .10), (.34, .27, .62), 0, b["Spine"], 12, 7)
    geo.ellipsoid((0, .47, .39), (.31, .23, .34), 0, b["Pelvis"], 10, 6)
    geo.ellipsoid((0, .43, -.16), (.24, .14, .43), 1, b["Spine"], 10, 5)
    geo.ellipsoid((0, .59, -.32), (.29, .25, .34), 0, b["Shoulder"], 10, 6)
    geo.tapered((0, .62, -.48), (0, .76, -.68), .18, .14, 0, b["Neck"], 8)
    geo.ellipsoid((0, .81, -.77), (.20, .17, .22), 0, b["Head"], 9, 6)
    geo.tapered((0, .76, -.91), (0, .70, -1.10), .12, .07, 2, b["Head"], 7)
    geo.ellipsoid((0, .69, -1.10), (.08, .06, .10), 2, b["Head"], 7, 4)
    for side in (-1, 1):
        geo.ellipsoid((side * .17, .86, -.83), (.027, .03, .023), 3, b["Head"], 6, 4)
        geo.ellipsoid((side * .14, .93, -.68), (.075, .09, .07), 0, b["Head"], 7, 5)
        for whisker in range(2):
            geo.tapered((side * .10, .71 - whisker * .035, -1.03), (side * (.32 + whisker * .06), .75 + whisker * .03, -1.11), .012, .004, 4, b["Head"], 5)
        leg = "Fore_L" if side < 0 else "Fore_R"
        foot = "ForeFoot_L" if side < 0 else "ForeFoot_R"
        hind = "Hind_L" if side < 0 else "Hind_R"
        hindfoot = "HindFoot_L" if side < 0 else "HindFoot_R"
        for z, upper, lower in [(-.35, leg, foot), (.39, hind, hindfoot)]:
            x = side * (.24 if z < 0 else .25)
            geo.tapered((x * .72, .48, z * .75), (x, .25, z), .095, .075, 2, b[upper], 6)
            geo.ellipsoid((x, .16, z - .03), (.105, .09, .14), 2, b[lower], 7, 4)
            for toe in (-1, 0, 1):
                geo.tapered((x + toe * .045, .13, z - .08), (x + toe * .07, .09, z - .21), .025, .006, 4, b[lower], 5)
    geo.tapered((0, .49, .54), (0, .43, .92), .13, .10, 0, b["TailBase"], 8)
    geo.tapered((0, .43, .90), (0, .37, 1.30), .10, .16, 0, b["TailMid"], 8)
    geo.ellipsoid((0, .35, 1.31), (.20, .12, .20), 1, b["TailTip"], 8, 5)
    return bones


def crownscar_moth(geo):
    bones = [
        ("Root", -1, (0, 0, 0)), ("Abdomen", 0, (0, .58, .20)), ("Thorax", 0, (0, .68, -.16)),
        ("Head", 2, (0, .10, -.20)), ("Antenna_L", 3, (-.07, .08, -.03)), ("Antenna_R", 3, (.07, .08, -.03)),
        ("ForeWing_L", 2, (-.10, .04, -.03)), ("ForeWingTip_L", 6, (-.36, -.02, .08)),
        ("ForeWing_R", 2, (.10, .04, -.03)), ("ForeWingTip_R", 8, (.36, -.02, .08)),
        ("HindWing_L", 2, (-.10, -.04, .12)), ("HindWingTip_L", 10, (-.34, -.02, .12)),
        ("HindWing_R", 2, (.10, -.04, .12)), ("HindWingTip_R", 12, (.34, -.02, .12)),
        ("LegFL_L", 2, (-.13, -.14, -.12)), ("LegFL_R", 2, (.13, -.14, -.12)),
        ("LegML_L", 2, (-.14, -.16, .02)), ("LegML_R", 2, (.14, -.16, .02)),
        ("LegHL_L", 1, (-.13, -.12, .17)), ("LegHL_R", 1, (.13, -.12, .17)),
    ]
    b = _bone_index(bones)
    geo.ellipsoid((0, .80, .02), (.25, .19, .30), 0, b["Thorax"], 10, 6)
    for z, radius, material in [(.22, .19, 1), (.45, .16, 2), (.64, .12, 1), (.79, .08, 2)]:
        geo.ellipsoid((0, .71 - (z - .2) * .12, z), (radius, .14, .16), material, b["Abdomen"], 8, 5)
    geo.ellipsoid((0, .94, -.28), (.17, .15, .17), 0, b["Head"], 9, 6)
    for side in (-1, 1):
        geo.ellipsoid((side * .15, .97, -.35), (.055, .065, .05), 3, b["Head"], 7, 5)
        antenna = "Antenna_L" if side < 0 else "Antenna_R"
        geo.tapered((side * .07, 1.04, -.39), (side * .16, 1.26, -.43), .025, .013, 4, b[antenna], 6)
        geo.tapered((side * .16, 1.26, -.43), (side * .27, 1.31, -.38), .014, .006, 4, b[antenna], 6)
        for wing, tip, start_x, end_x, z0, z1 in [
            ("ForeWing_L" if side < 0 else "ForeWing_R", "ForeWingTip_L" if side < 0 else "ForeWingTip_R", .10, .78, -.18, .08),
            ("HindWing_L" if side < 0 else "HindWing_R", "HindWingTip_L" if side < 0 else "HindWingTip_R", .10, .65, .23, .48),
        ]:
            s = float(side)
            bone = b[wing]
            tipbone = b[tip]
            geo.ellipsoid((s * .36, .83, z0), (.35, .055, .37 if z0 < 0 else .27), 0, bone, 10, 5)
            geo.tapered((s * .42, .84, z0), (s * end_x, .82, z1), .09, .014, 0, tipbone, 6)
            # Paired eye-spots and pale scallops make the wing silhouette legible at distance.
            geo.ellipsoid((s * .48, .89, z0 - .04), (.085, .018, .095), 3, bone, 7, 4)
            geo.ellipsoid((s * .49, .904, z0 - .04), (.043, .014, .052), 4, bone, 7, 4)
            for feather in range(3):
                geo.tapered((s * (.43 + feather * .06), .82, z0 + feather * .06), (s * (.67 + feather * .045), .80, z1 + feather * .065), .04, .005, 2, tipbone, 5)
        for name, x, z in [("LegFL_L" if side < 0 else "LegFL_R", .12, -.19), ("LegML_L" if side < 0 else "LegML_R", .14, .04), ("LegHL_L" if side < 0 else "LegHL_R", .13, .26)]:
            geo.tapered((side * x, .72, z), (side * (x + .05), .44, z + .06), .035, .022, 4, b[name], 5)
    return bones


def blackpine_marten(geo):
    bones = [
        ("Root", -1, (0, 0, 0)), ("Pelvis", 0, (0, .48, .20)), ("Spine", 1, (0, .08, -.28)),
        ("Shoulder", 2, (0, .07, -.26)), ("Neck", 3, (0, .09, -.30)), ("Head", 4, (0, .10, -.18)),
        ("TailBase", 1, (0, .02, .38)), ("TailMid", 6, (0, .06, .34)), ("TailTip", 7, (0, .04, .34)),
        ("Ear_L", 5, (-.10, .10, -.02)), ("Ear_R", 5, (.10, .10, -.02)),
        ("Fore_L", 3, (-.18, -.12, -.17)), ("Fore_R", 3, (.18, -.12, -.17)),
        ("Hind_L", 1, (-.20, -.12, .18)), ("Hind_R", 1, (.20, -.12, .18)),
        ("ForeLower_L", 11, (0, -.16, -.02)), ("ForeLower_R", 12, (0, -.16, -.02)),
        ("HindLower_L", 13, (0, -.18, -.02)), ("HindLower_R", 14, (0, -.18, -.02)),
    ]
    b = _bone_index(bones)
    geo.ellipsoid((0, .57, .10), (.30, .26, .62), 0, b["Spine"], 12, 7)
    geo.ellipsoid((0, .50, .40), (.27, .23, .34), 0, b["Pelvis"], 10, 6)
    geo.ellipsoid((0, .44, -.13), (.20, .12, .40), 1, b["Spine"], 9, 5)
    geo.tapered((0, .64, -.34), (0, .80, -.59), .17, .12, 0, b["Neck"], 8)
    geo.ellipsoid((0, .87, -.69), (.18, .17, .22), 0, b["Head"], 9, 6)
    geo.tapered((0, .80, -.84), (0, .71, -1.04), .11, .055, 2, b["Head"], 7)
    geo.ellipsoid((0, .69, -1.04), (.065, .05, .075), 2, b["Head"], 6, 4)
    for side in (-1, 1):
        geo.ellipsoid((side * .155, .92, -.76), (.022, .025, .02), 3, b["Head"], 6, 4)
        geo.ellipsoid((side * .13, 1.01, -.59), (.075, .12, .065), 2, b["Ear_L"] if side < 0 else b["Ear_R"], 7, 5)
        geo.ellipsoid((side * .19, .76, -.66), (.06, .10, .13), 1, b["Head"], 7, 5)
        for upper, lower, x, z in [("Fore_L" if side < 0 else "Fore_R", "ForeLower_L" if side < 0 else "ForeLower_R", .19, -.39), ("Hind_L" if side < 0 else "Hind_R", "HindLower_L" if side < 0 else "HindLower_R", .21, .41)]:
            xx = side * x
            geo.tapered((xx, .48, z), (xx, .26, z - .02), .09, .065, 0, b[upper], 6)
            geo.tapered((xx, .26, z - .02), (xx, .09, z - .12), .065, .045, 2, b[lower], 6)
            for toe in (-1, 0, 1):
                geo.tapered((xx + toe * .04, .10, z - .12), (xx + toe * .06, .06, z - .23), .024, .005, 2, b[lower], 5)
    geo.tapered((0, .51, .55), (0, .61, .91), .13, .20, 0, b["TailBase"], 8)
    geo.ellipsoid((0, .65, 1.10), (.21, .20, .25), 1, b["TailMid"], 8, 5)
    geo.ellipsoid((0, .70, 1.29), (.17, .16, .22), 2, b["TailTip"], 8, 5)
    for side in (-1, 1):
        geo.tapered((side * .12, .58, .98), (side * .19, .64, 1.22), .06, .02, 2, b["TailMid"], 6)
    return bones


def westreach_skink(geo):
    bones = [
        ("Root", -1, (0, 0, 0)), ("Body", 0, (0, .32, .04)), ("Neck", 1, (0, .03, -.32)),
        ("Head", 2, (0, .04, -.18)), ("TailBase", 1, (0, 0, .34)), ("TailMid", 4, (0, 0, .34)), ("TailTip", 5, (0, 0, .34)),
        ("ForeUpper_L", 1, (-.24, -.05, -.21)), ("ForeLower_L", 7, (0, -.12, -.02)),
        ("ForeUpper_R", 1, (.24, -.05, -.21)), ("ForeLower_R", 9, (0, -.12, -.02)),
        ("HindUpper_L", 1, (-.24, -.05, .22)), ("HindLower_L", 11, (0, -.13, .02)),
        ("HindUpper_R", 1, (.24, -.05, .22)), ("HindLower_R", 13, (0, -.13, .02)),
        ("Crest", 3, (0, .10, -.05)),
    ]
    b = _bone_index(bones)
    geo.ellipsoid((0, .43, .06), (.37, .23, .60), 0, b["Body"], 12, 7)
    geo.ellipsoid((0, .34, .08), (.29, .11, .45), 1, b["Body"], 10, 5)
    # Raised overlapping osteoderms and a serrated throat fan make it a cliff reptile, not a generic lizard.
    for row in range(7):
        z = -.46 + row * .15
        for side in (-1, 0, 1):
            x = side * (.22 if side else 0.0)
            y = .62 - abs(x) * .18 - abs(z) * .06
            geo.ellipsoid((x, y, z), (.095 if side else .11, .065, .10), 2 if row % 2 else 1, b["Body"], 7, 4)
    geo.tapered((0, .45, -.43), (0, .53, -.68), .16, .11, 0, b["Neck"], 8)
    geo.ellipsoid((0, .57, -.77), (.22, .14, .23), 0, b["Head"], 9, 5)
    geo.tapered((0, .51, -.89), (0, .44, -1.10), .12, .04, 2, b["Head"], 7)
    geo.ellipsoid((0, .43, -1.10), (.055, .035, .075), 3, b["Head"], 6, 4)
    for side in (-1, 1):
        geo.ellipsoid((side * .19, .63, -.84), (.03, .035, .025), 3, b["Head"], 6, 4)
        geo.ellipsoid((side * .13, .54, -.92), (.055, .045, .11), 4, b["Head"], 6, 4)
        geo.tapered((side * .09, .62, -.68), (side * .08, .82, -.73), .08, .012, 1, b["Crest"], 6)
    for side, upper, lower, x, z in [
        (-1, "ForeUpper_L", "ForeLower_L", -.28, -.39), (1, "ForeUpper_R", "ForeLower_R", .28, -.39),
        (-1, "HindUpper_L", "HindLower_L", -.29, .38), (1, "HindUpper_R", "HindLower_R", .29, .38),
    ]:
        geo.tapered((x * .70, .45, z * .75), (x, .27, z), .10, .07, 0, b[upper], 6)
        geo.tapered((x, .27, z), (x * 1.08, .13, z - .06), .07, .045, 2, b[lower], 6)
        for toe in (-1, 0, 1):
            geo.tapered((x * 1.08 + toe * .055, .13, z - .06), (x * 1.08 + toe * .10, .08, z - .18), .034, .004, 3, b[lower], 5)
    for seg, start, end, radius_a, radius_b, bone, material in [
        (0, .51, .76, .15, .12, "TailBase", 0), (1, .76, 1.02, .12, .085, "TailMid", 1), (2, 1.02, 1.30, .085, .015, "TailTip", 2),
    ]:
        geo.tapered((0, .37, start), (0, .32, end), radius_a, radius_b, material, b[bone], 7)
    return bones


def sunmere_badger(geo):
    bones = [
        ("Root", -1, (0, 0, 0)), ("Pelvis", 0, (0, .48, .20)), ("Spine", 1, (0, .08, -.26)),
        ("Shoulder", 2, (0, .06, -.24)), ("Neck", 3, (0, .04, -.28)), ("Head", 4, (0, .05, -.17)),
        ("Tail", 1, (0, .00, .35)), ("ForeUpper_L", 3, (-.22, -.12, -.17)), ("ForeLower_L", 7, (0, -.17, -.02)),
        ("ForeUpper_R", 3, (.22, -.12, -.17)), ("ForeLower_R", 9, (0, -.17, -.02)),
        ("HindUpper_L", 1, (-.23, -.12, .18)), ("HindLower_L", 11, (0, -.17, .02)),
        ("HindUpper_R", 1, (.23, -.12, .18)), ("HindLower_R", 13, (0, -.17, .02)),
    ]
    b = _bone_index(bones)
    geo.ellipsoid((0, .59, .11), (.43, .36, .61), 0, b["Spine"], 12, 7)
    geo.ellipsoid((0, .49, .41), (.39, .31, .36), 0, b["Pelvis"], 10, 6)
    geo.ellipsoid((0, .52, -.23), (.35, .27, .37), 0, b["Shoulder"], 10, 6)
    geo.ellipsoid((0, .48, .01), (.31, .20, .45), 1, b["Spine"], 10, 5)
    geo.tapered((0, .57, -.39), (0, .65, -.61), .24, .18, 0, b["Neck"], 8)
    geo.ellipsoid((0, .70, -.72), (.26, .21, .27), 0, b["Head"], 10, 6)
    geo.tapered((0, .63, -.89), (0, .55, -1.13), .17, .09, 2, b["Head"], 7)
    geo.ellipsoid((0, .54, -1.13), (.085, .065, .08), 2, b["Head"], 7, 4)
    # The paired pale crown stripes continue down the muzzle, the species' strong field mark.
    for side in (-1, 1):
        geo.ellipsoid((side * .21, .77, -.77), (.055, .04, .07), 3, b["Head"], 7, 4)
        geo.tapered((side * .10, .89, -.61), (side * .08, .81, -.81), .055, .045, 3, b["Head"], 6)
        geo.tapered((side * .08, .81, -.81), (side * .035, .68, -1.05), .045, .022, 3, b["Head"], 6)
        geo.ellipsoid((side * .18, .74, -.82), (.025, .028, .022), 4, b["Head"], 6, 4)
    for upper, lower, x, z in [
        ("ForeUpper_L", "ForeLower_L", -.24, -.39), ("ForeUpper_R", "ForeLower_R", .24, -.39),
        ("HindUpper_L", "HindLower_L", -.25, .41), ("HindUpper_R", "HindLower_R", .25, .41),
    ]:
        geo.tapered((x, .48, z), (x, .25, z - .03), .15, .11, 0, b[upper], 7)
        geo.tapered((x, .25, z - .03), (x, .09, z - .13), .11, .08, 2, b[lower], 7)
        for claw in (-1, 0, 1):
            geo.tapered((x + claw * .06, .11, z - .13), (x + claw * .09, .06, z - .31), .043, .005, 3, b[lower], 5)
    geo.ellipsoid((0, .48, .65), (.10, .11, .18), 2, b["Tail"], 7, 5)
    return bones


def southwatch_crab(geo):
    bones = [("Root", -1, (0, 0, 0)), ("Carapace", 0, (0, .38, 0)), ("EyeLeft", 1, (-.24, .16, -.32)), ("EyeRight", 1, (.24, .16, -.32)),
             ("ClawLarge", 0, (-.42, -.04, -.27)), ("ClawSmall", 0, (.42, -.04, -.27))]
    for i, side in enumerate((-1, 1)):
        for leg in range(4):
            parent = 0
            x = side * (.33 + leg * .045)
            z = -.16 + leg * .13
            name = f"Walk_{'L' if side < 0 else 'R'}{leg + 1}"
            foot = name + "Tip"
            bones.append((name, parent, (side * .27, -.02, z)))
            bones.append((foot, len(bones) - 1, (side * .12, -.02, .02)))
    b = _bone_index(bones)
    geo.ellipsoid((0, .50, .02), (.70, .28, .55), 0, b["Carapace"], 12, 7)
    geo.ellipsoid((0, .34, .02), (.54, .15, .47), 1, b["Root"], 10, 5)
    # Scalloped rim, raised center keel, and asymmetrical claws give the shell a tide-sculpted profile.
    for side in (-1, 1):
        for i in range(4):
            geo.ellipsoid((side * (.50 + .02 * (i % 2)), .39, -.28 + i * .18), (.17, .10, .12), 2 if i % 2 else 0, b["Carapace"], 7, 4)
    geo.ellipsoid((0, .73, .02), (.12, .035, .44), 3, b["Carapace"], 8, 4)
    for side, eye in [(-1, "EyeLeft"), (1, "EyeRight")]:
        geo.tapered((side * .24, .52, -.34), (side * .27, .83, -.39), .055, .04, 1, b[eye], 6)
        geo.ellipsoid((side * .27, .88, -.40), (.07, .07, .075), 4, b[eye], 7, 5)
        geo.ellipsoid((side * .27, .89, -.46), (.03, .031, .028), 4, b[eye], 6, 4)
    geo.tapered((-.44, .48, -.20), (-.73, .40, -.40), .13, .12, 1, b["ClawLarge"], 7)
    geo.ellipsoid((-.78, .37, -.45), (.20, .15, .20), 2, b["ClawLarge"], 8, 5)
    geo.tapered((-.89, .35, -.55), (-.94, .31, -.70), .075, .01, 3, b["ClawLarge"], 6)
    geo.tapered((-.70, .35, -.56), (-.66, .31, -.72), .07, .01, 3, b["ClawLarge"], 6)
    geo.tapered((.43, .48, -.20), (.69, .42, -.39), .10, .075, 1, b["ClawSmall"], 7)
    geo.ellipsoid((.72, .40, -.44), (.13, .105, .14), 2, b["ClawSmall"], 7, 5)
    geo.tapered((.75, .37, -.54), (.80, .33, -.67), .045, .008, 3, b["ClawSmall"], 5)
    for side in (-1, 1):
        for leg in range(4):
            name = f"Walk_{'L' if side < 0 else 'R'}{leg + 1}"
            foot = name + "Tip"
            x = side * (.38 + .035 * leg)
            z = -.22 + leg * .14
            hip = (side * .45, .43, z)
            knee = (side * (.72 + .035 * leg), .34, z + .05)
            toe = (side * (1.02 + .035 * leg), .13, z + .10)
            geo.tapered(hip, knee, .085, .055, 1, b[name], 6)
            geo.tapered(knee, toe, .055, .022, 3, b[foot], 6)
    return bones


def highcrown_grouse(geo):
    bones = [
        ("Root", -1, (0, 0, 0)), ("Body", 0, (0, .90, .08)), ("Breast", 1, (0, -.02, -.25)),
        ("Neck", 2, (0, .10, -.24)), ("Head", 3, (0, .14, -.16)),
        ("Wing_L", 1, (-.23, .05, 0)), ("WingTip_L", 5, (-.34, -.03, .04)),
        ("Wing_R", 1, (.23, .05, 0)), ("WingTip_R", 7, (.34, -.03, .04)),
        ("Tail", 1, (0, 0, .39)), ("Leg_L", 0, (-.14, .50, .13)), ("Foot_L", 10, (0, -.39, .02)),
        ("Leg_R", 0, (.14, .50, .13)), ("Foot_R", 12, (0, -.39, .02)),
    ]
    b = _bone_index(bones)
    geo.ellipsoid((0, 1.00, .08), (.39, .33, .55), 0, b["Body"], 12, 7)
    geo.ellipsoid((0, .90, -.20), (.34, .29, .36), 1, b["Breast"], 10, 6)
    geo.tapered((0, 1.05, -.36), (0, 1.19, -.49), .15, .12, 0, b["Neck"], 7)
    geo.ellipsoid((0, 1.32, -.58), (.19, .17, .20), 0, b["Head"], 9, 6)
    geo.tapered((0, 1.28, -.70), (0, 1.25, -.92), .08, .018, 2, b["Head"], 6)
    geo.ellipsoid((0, 1.13, -.42), (.19, .06, .13), 2, b["Head"], 8, 4)
    for side in (-1, 1):
        geo.ellipsoid((side * .16, 1.36, -.65), (.024, .026, .02), 3, b["Head"], 6, 4)
        # Short rounded feather crest and red brow wattle signal a grouse silhouette.
        geo.ellipsoid((side * .06, 1.48, -.53), (.07, .12, .075), 2, b["Head"], 7, 5)
        geo.ellipsoid((side * .15, 1.25, -.66), (.035, .06, .045), 4, b["Head"], 7, 4)
        wing = "Wing_L" if side < 0 else "Wing_R"
        tip = "WingTip_L" if side < 0 else "WingTip_R"
        geo.ellipsoid((side * .32, 1.03, .05), (.29, .15, .41), 0, b[wing], 9, 5)
        for feather in range(4):
            geo.tapered((side * (.37 + feather * .025), 1.00, .12 + feather * .08), (side * (.62 + feather * .035), .86, .35 + feather * .10), .075, .008, 2 if feather % 2 else 0, b[tip], 5)
        leg = "Leg_L" if side < 0 else "Leg_R"
        foot = "Foot_L" if side < 0 else "Foot_R"
        geo.tapered((side * .14, .52, .13), (side * .14, .19, .10), .055, .045, 4, b[leg], 6)
        for toe in (-1, 0, 1):
            geo.tapered((side * .14, .16, .10), (side * .14 + toe * .10, .10, -.02 + abs(toe) * .08), .04, .008, 4, b[foot], 5)
            # Feather trousers cover the leg joint without hiding the articulated ankle.
            geo.ellipsoid((side * .14, .34, .12 + toe * .04), (.085, .16, .10), 1, b[leg], 7, 4)
    for feather in (-1, 0, 1):
        geo.tapered((feather * .08, .95, .46), (feather * .12, .89, .77), .09, .018, 2, b["Tail"], 6)
    return bones


def valdris_crow(geo):
    bones = [
        ("Root", -1, (0, 0, 0)), ("Body", 0, (0, .93, .08)), ("Neck", 1, (0, .10, -.30)),
        ("Head", 2, (0, .16, -.18)), ("Wing_L", 1, (-.24, .05, 0)), ("WingTip_L", 4, (-.38, -.04, .02)),
        ("Wing_R", 1, (.24, .05, 0)), ("WingTip_R", 6, (.38, -.04, .02)),
        ("TailBase", 1, (0, .00, .38)), ("TailTip", 8, (0, .00, .38)),
        ("Leg_L", 0, (-.13, .51, .13)), ("Foot_L", 10, (0, -.39, -.02)),
        ("Leg_R", 0, (.13, .51, .13)), ("Foot_R", 12, (0, -.39, -.02)),
    ]
    b = _bone_index(bones)
    geo.ellipsoid((0, .99, .07), (.35, .27, .56), 0, b["Body"], 12, 7)
    geo.ellipsoid((0, .91, -.18), (.28, .22, .37), 1, b["Body"], 10, 6)
    geo.tapered((0, 1.04, -.33), (0, 1.19, -.55), .14, .11, 0, b["Neck"], 8)
    geo.ellipsoid((0, 1.32, -.64), (.18, .16, .20), 0, b["Head"], 9, 6)
    geo.tapered((0, 1.27, -.76), (0, 1.20, -1.04), .085, .018, 2, b["Head"], 7)
    geo.tapered((0, 1.20, -1.01), (0, 1.12, -.98), .04, .01, 2, b["Head"], 6)
    for side in (-1, 1):
        geo.ellipsoid((side * .15, 1.36, -.71), (.025, .027, .02), 3, b["Head"], 6, 4)
        geo.ellipsoid((side * .25, .99, -.20), (.14, .055, .35), 4, b["Body"], 9, 4)
        wing = "Wing_L" if side < 0 else "Wing_R"
        tip = "WingTip_L" if side < 0 else "WingTip_R"
        geo.ellipsoid((side * .34, 1.00, .04), (.34, .105, .43), 0, b[wing], 10, 5)
        geo.tapered((side * .39, .98, .02), (side * .82, .86, .34), .13, .025, 1, b[tip], 7)
        for feather in range(5):
            start_x = side * (.39 + feather * .075)
            end_x = side * (.70 + feather * .07)
            geo.tapered((start_x, .95, .18 + feather * .035), (end_x, .86 - feather * .015, .39 + feather * .085), .07, .006, 1 if feather < 3 else 2, b[tip], 5)
        leg = "Leg_L" if side < 0 else "Leg_R"
        foot = "Foot_L" if side < 0 else "Foot_R"
        geo.tapered((side * .13, .55, .12), (side * .14, .18, .12), .05, .038, 2, b[leg], 6)
        for toe in (-1, 0, 1):
            geo.tapered((side * .14, .15, .12), (side * .14 + toe * .10, .09, -.10 + abs(toe) * .07), .03, .005, 2, b[foot], 5)
    for fan, x in enumerate((-.17, -.085, 0, .085, .17)):
        geo.tapered((x, .96, .42), (x * 1.4, .91, .97 + (0.10 if fan == 2 else 0)), .075, .008, 2 if fan % 2 else 0, b["TailTip"], 6)
    # Ash-white scapular bars form the Valley Crow's unique field mark.
    for side in (-1, 1):
        geo.tapered((side * .18, 1.10, -.20), (side * .47, 1.08, .12), .042, .028, 4, b["Wing_L"] if side < 0 else b["Wing_R"], 6)
    return bones


def species():
    return [
        ("valdris_millstream_otter", "ValdrisMillstreamOtter", "otter", ["River-dark guard coat", "Water-pale throat and belly", "Dark webbed feet", "Amber eyes", "Silver whiskers"], [(.87,.88,.86),(.80,.75,.60),(.18,.23,.22),(.76,.40,.09),(.66,.69,.67)], millstream_otter, [
            ("idle", 2.4, [("Head","x",[.02,0,-.02,0,.02]),("TailMid","x",[0,.025,0,-.025,0]),("TailTip","y",[-.04,0,.04,0,-.04])]),
            ("walk", .86, [("Fore_L","x",[-.28,0,.28,0,-.28]),("Fore_R","x",[.28,0,-.28,0,.28]),("Hind_L","x",[.24,0,-.24,0,.24]),("Hind_R","x",[-.24,0,.24,0,-.24]),("TailMid","x",[0,.08,0,-.08,0])]),
            ("run", .52, [("Fore_L","x",[-.62,.18,.62,-.18,-.62]),("Fore_R","x",[.62,-.18,-.62,.18,.62]),("Hind_L","x",[.56,-.16,-.56,.16,.56]),("Hind_R","x",[-.56,.16,.56,-.16,-.56]),("Spine","z",[0,-.09,.12,-.09,0]),("TailBase","x",[0,.16,.22,.10,0]),("TailTip","y",[0,-.18,0,.18,0])]),
        ]),
        ("crownscar_soot_moth", "CrownscarSootMoth", "sootmoth", ["Soot-grey forewing scales", "Cinder-red hindwing panels", "Pale ash wing margins", "Lantern-gold eye spots", "Fine dark body"], [(.94,.94,.94),(.68,.54,.48),(.96,.80,.58),(.83,.39,.10),(.24,.21,.20)], crownscar_moth, [
            ("idle", 2.8, [("Abdomen","x",[0,.025,0,-.025,0]),("Antenna_L","z",[-.08,0,.08,0,-.08]),("Antenna_R","z",[.08,0,-.08,0,.08]),("ForeWing_L","z",[0,.035,0,-.035,0]),("ForeWing_R","z",[0,-.035,0,.035,0])]),
            ("walk", .75, [("LegFL_L","x",[-.25,0,.25,0,-.25]),("LegFL_R","x",[.25,0,-.25,0,.25]),("LegML_L","x",[-.22,0,.22,0,-.22]),("LegML_R","x",[.22,0,-.22,0,.22]),("LegHL_L","x",[-.20,0,.20,0,-.20]),("LegHL_R","x",[.20,0,-.20,0,.20]),("ForeWing_L","z",[0,.20,.32,.20,0]),("ForeWing_R","z",[0,-.20,-.32,-.20,0])]),
            ("run", .40, [("ForeWing_L","z",[0,.62,.92,.62,0]),("ForeWing_R","z",[0,-.62,-.92,-.62,0]),("HindWing_L","z",[0,-.48,-.74,-.48,0]),("HindWing_R","z",[0,.48,.74,.48,0]),("ForeWingTip_L","z",[0,.38,.52,.38,0]),("ForeWingTip_R","z",[0,-.38,-.52,-.38,0]),("Abdomen","x",[0,.08,0,-.08,0])]),
        ]),
        ("blackpine_pine_marten", "BlackpinePineMarten", "pinemarten", ["Russet canopy coat", "Cream throat bib", "Dark mask and paws", "Ringed brush tail", "Bright amber eyes"], [(.94,.94,.94),(.78,.66,.49),(.18,.15,.13),(.48,.32,.21),(.78,.39,.05)], blackpine_marten, [
            ("idle", 2.5, [("Head","x",[0,-.025,0,.025,0]),("Ear_L","z",[0,.06,0,-.06,0]),("Ear_R","z",[0,-.06,0,.06,0]),("TailMid","x",[0,-.06,0,.06,0]),("TailTip","z",[0,.06,0,-.06,0])]),
            ("walk", .78, [("Fore_L","x",[-.30,0,.30,0,-.30]),("Fore_R","x",[.30,0,-.30,0,.30]),("Hind_L","x",[.25,0,-.25,0,.25]),("Hind_R","x",[-.25,0,.25,0,-.25]),("TailBase","x",[0,.07,.10,.06,0])]),
            ("run", .48, [("Fore_L","x",[-.68,.16,.68,-.16,-.68]),("Fore_R","x",[.68,-.16,-.68,.16,.68]),("Hind_L","x",[.62,-.14,-.62,.14,.62]),("Hind_R","x",[-.62,.14,.62,-.14,-.62]),("Spine","z",[0,-.10,.13,-.10,0]),("TailMid","x",[0,-.16,-.22,-.12,0]),("TailTip","z",[0,.14,.22,.14,0])]),
        ]),
        ("westreach_scree_skink", "WestreachScreeSkink", "screeskink", ["Slate scree scales", "Sand-gold throat", "Dark plated osteoderms", "Copper ridge eyes", "Rust tail bands"], [(.94,.94,.94),(.72,.62,.45),(.21,.23,.24),(.72,.32,.12),(.50,.30,.21)], westreach_skink, [
            ("idle", 2.2, [("Head","x",[0,-.018,0,.018,0]),("TailMid","z",[0,.025,0,-.025,0]),("Crest","x",[0,.03,0,-.03,0])]),
            ("walk", .70, [("ForeUpper_L","z",[-.20,0,.20,0,-.20]),("ForeUpper_R","z",[.20,0,-.20,0,.20]),("HindUpper_L","z",[-.20,0,.20,0,-.20]),("HindUpper_R","z",[.20,0,-.20,0,.20]),("TailBase","y",[0,.08,0,-.08,0]),("TailMid","y",[.04,0,-.04,0,.04])]),
            ("run", .44, [("ForeUpper_L","z",[-.40,.10,.40,-.10,-.40]),("ForeUpper_R","z",[.40,-.10,-.40,.10,.40]),("HindUpper_L","z",[-.38,.10,.38,-.10,-.38]),("HindUpper_R","z",[.38,-.10,-.38,.10,.38]),("TailBase","y",[0,.17,.24,.12,0]),("TailMid","y",[.08,0,-.08,0,.08]),("Body","z",[0,-.07,.08,-.07,0])]),
        ]),
        ("sunmere_harvest_badger", "SunmereHarvestBadger", "harvestbadger", ["Earth-brown guard coat", "Pale muzzle and crown stripes", "Dark shovel claws", "Wheat-gold eyes", "Thick digging shoulders"], [(.94,.94,.94),(.81,.70,.48),(.15,.13,.12),(.68,.35,.06),(.39,.28,.18)], sunmere_badger, [
            ("idle", 2.6, [("Head","x",[0,-.02,0,.02,0]),("Tail","y",[0,.05,0,-.05,0]),("Shoulder","z",[0,.01,0,-.01,0])]),
            ("walk", .96, [("ForeUpper_L","x",[-.22,0,.22,0,-.22]),("ForeUpper_R","x",[.22,0,-.22,0,.22]),("HindUpper_L","x",[.18,0,-.18,0,.18]),("HindUpper_R","x",[-.18,0,.18,0,-.18]),("Head","x",[.04,0,-.04,0,.04])]),
            ("run", .62, [("ForeUpper_L","x",[-.45,.12,.45,-.12,-.45]),("ForeUpper_R","x",[.45,-.12,-.45,.12,.45]),("HindUpper_L","x",[.38,-.10,-.38,.10,.38]),("HindUpper_R","x",[-.38,.10,.38,-.10,-.38]),("Spine","z",[0,-.05,.08,-.05,0]),("Shoulder","x",[.04,0,-.04,0,.04])]),
        ]),
        ("southwatch_keel_crab", "SouthwatchKeelCrab", "keelcrab", ["Tide-red shell", "Limestone underplate", "Green-black joint armor", "Pale claw tips", "Brassy eye beads"], [(.94,.94,.94),(.75,.66,.51),(.26,.37,.34),(.84,.77,.58),(.67,.37,.06)], southwatch_crab, [
            ("idle", 2.1, [("EyeLeft","x",[0,.04,0,-.04,0]),("EyeRight","x",[0,-.04,0,.04,0]),("ClawLarge","z",[0,.04,0,-.04,0]),("ClawSmall","z",[0,-.06,0,.06,0])]),
            ("walk", .86, [("Walk_L1","z",[-.20,0,.20,0,-.20]),("Walk_R1","z",[.20,0,-.20,0,.20]),("Walk_L2","z",[.15,0,-.15,0,.15]),("Walk_R2","z",[-.15,0,.15,0,-.15]),("Walk_L3","z",[-.15,0,.15,0,-.15]),("Walk_R3","z",[.15,0,-.15,0,.15]),("Walk_L4","z",[.20,0,-.20,0,.20]),("Walk_R4","z",[-.20,0,.20,0,-.20]),("ClawSmall","y",[0,.12,0,-.12,0])]),
            ("run", .55, [("Walk_L1","z",[-.37,.12,.37,-.12,-.37]),("Walk_R1","z",[.37,-.12,-.37,.12,.37]),("Walk_L2","z",[.28,-.10,-.28,.10,.28]),("Walk_R2","z",[-.28,.10,.28,-.10,-.28]),("Walk_L3","z",[-.28,.10,.28,-.10,-.28]),("Walk_R3","z",[.28,-.10,-.28,.10,.28]),("Walk_L4","z",[.37,-.12,-.37,.12,.37]),("Walk_R4","z",[-.37,.12,.37,-.12,-.37]),("ClawLarge","x",[0,.15,.22,.12,0]),("ClawSmall","y",[0,.22,0,-.22,0])]),
        ]),
        ("highcrown_snow_grouse", "HighcrownSnowGrouse", "snowgrouse", ["Snow-pale feather atlas", "Slate tail and primaries", "Rust brow and wattle", "Dark beak and feet", "Warm watchful eyes"], [(.94,.94,.94),(.64,.70,.73),(.72,.31,.14),(.20,.23,.24),(.83,.49,.08)], highcrown_grouse, [
            ("idle", 2.5, [("Head","x",[0,-.02,0,.02,0]),("Tail","x",[0,.04,0,-.04,0]),("Wing_L","z",[0,.02,0,-.02,0]),("Wing_R","z",[0,-.02,0,.02,0])]),
            ("walk", .82, [("Leg_L","x",[-.26,0,.26,0,-.26]),("Leg_R","x",[.26,0,-.26,0,.26]),("Wing_L","z",[0,.04,.08,.04,0]),("Wing_R","z",[0,-.04,-.08,-.04,0]),("Head","x",[.03,0,-.03,0,.03])]),
            ("run", .50, [("Leg_L","x",[-.50,.15,.50,-.15,-.50]),("Leg_R","x",[.50,-.15,-.50,.15,.50]),("Wing_L","z",[0,.28,.46,.28,0]),("Wing_R","z",[0,-.28,-.46,-.28,0]),("WingTip_L","z",[0,.18,.29,.18,0]),("WingTip_R","z",[0,-.18,-.29,-.18,0]),("Tail","x",[0,-.12,-.18,-.10,0])]),
        ]),
        ("valdris_ash_shouldered_crow", "ValdrisAshShoulderedCrow", "ashcrow", ["Black-blue feather atlas", "Ash-white shoulder bars", "Raven-black flight feathers", "Ivory hooked beak", "Candle-gold eyes"], [(.94,.94,.94),(.77,.74,.64),(.13,.16,.20),(.65,.56,.40),(.86,.48,.08)], valdris_crow, [
            ("idle", 2.3, [("Head","x",[0,-.04,0,.04,0]),("TailTip","y",[-.035,0,.035,0,-.035]),("Wing_L","z",[0,.018,0,-.018,0]),("Wing_R","z",[0,-.018,0,.018,0])]),
            ("walk", .78, [("Leg_L","x",[-.27,0,.27,0,-.27]),("Leg_R","x",[.27,0,-.27,0,.27]),("TailBase","x",[0,.05,.08,.05,0]),("Head","x",[.04,0,-.04,0,.04])]),
            ("run", .46, [("Leg_L","x",[-.56,.17,.56,-.17,-.56]),("Leg_R","x",[.56,-.17,-.56,.17,.56]),("Wing_L","z",[0,.50,.82,.50,0]),("Wing_R","z",[0,-.50,-.82,-.50,0]),("WingTip_L","z",[0,.35,.56,.35,0]),("WingTip_R","z",[0,-.35,-.56,-.35,0]),("TailTip","y",[0,.12,.18,.12,0])]),
        ]),
    ]


def build():
    out = ROOT / "characters"
    out.mkdir(exist_ok=True)
    for slug, name, coat, labels, colors, geometry_fn, animations in species():
        materials = [mat(label, color, roughness=.91) for label, color in zip(labels, colors)]
        geometry = riglib.Geometry(len(materials))
        bones = geometry_fn(geometry)
        data = riglib.encode_gltf(name, materials, bones, geometry, animations)
        data = coats.embed_texture(data, coats.make_coat_png(coat, 1310 + sum(map(ord, slug))))
        path = out / (slug + ".glb")
        path.write_bytes(data)
        vertices = sum(len(group["p"]) // 3 for group in geometry.groups.values())
        print(f"Wrote {path.name}: {len(data):,} bytes, {len(bones)} bones, {vertices:,} vertices, embedded 128px coat, idle/walk/run")


if __name__ == "__main__":
    build()
