"""Build four original, lightweight skinned regional wildlife GLBs.

Deterministic geometry, embedded 128px coats, and loop-ready idle/walk/run clips.
Run with the project Python interpreter; no external art or runtime dependency.
"""
from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(Path(__file__).resolve().parent))
import make_boss_models as riglib
import make_wildlife_models as coats


def mat(name, color, roughness=0.9, metallic=0.0, emission=None):
    pbr = {"baseColorFactor": [*color, 1.0], "metallicFactor": metallic, "roughnessFactor": roughness}
    result = {"name": name, "pbrMetallicRoughness": pbr}
    if emission:
        result["emissiveFactor"] = list(emission)
    return result


def gull(geo):
    bones = [("Root", -1, (0, 0, 0)), ("Body", 0, (0, .82, .08)), ("Neck", 1, (0, .08, -.30)),
             ("Head", 2, (0, .15, -.12)), ("Wing_L", 1, (-.22, .05, 0)), ("WingTip_L", 4, (-.42, 0, .03)),
             ("Wing_R", 1, (.22, .05, 0)), ("WingTip_R", 6, (.42, 0, .03)), ("Tail", 1, (0, -.02, .40)),
             ("Leg_L", 0, (-.13, .48, .10)), ("Foot_L", 9, (0, -.37, -.03)),
             ("Leg_R", 0, (.13, .48, .10)), ("Foot_R", 11, (0, -.37, -.03))]
    b = {n: i for i, (n, _, _) in enumerate(bones)}
    geo.ellipsoid((0, .92, .08), (.38, .28, .58), 0, b["Body"], 12, 7)
    geo.ellipsoid((0, .84, .35), (.31, .20, .34), 1, b["Body"], 10, 6)
    geo.tapered((0, 1.03, -.32), (0, 1.22, -.53), .13, .10, 0, b["Neck"], 8)
    geo.ellipsoid((0, 1.31, -.58), (.18, .16, .20), 1, b["Head"], 9, 6)
    geo.tapered((0, 1.28, -.72), (0, 1.22, -.98), .09, .015, 3, b["Head"], 7)
    for side in (-1, 1):
        geo.ellipsoid((side * .15, 1.34, -.66), (.024, .027, .02), 4, b["Head"], 6, 4)
        wing = "Wing_L" if side < 0 else "Wing_R"
        tip = "WingTip_L" if side < 0 else "WingTip_R"
        geo.ellipsoid((side * .32, .99, .02), (.34, .12, .42), 0, b[wing], 9, 5)
        geo.tapered((side * .48, .94, .08), (side * .83, .82, .43), .13, .025, 2, b[tip], 7)
        # Four overlapping primary feathers give the wing its gull-like swept profile.
        for i in range(4):
            x = side * (.48 + i * .085)
            geo.tapered((x, .95, .16 + i * .05), (side * (.74 + i * .06), .87, .47 + i * .11), .075, .008, 2 if i > 1 else 0, b[tip], 5)
        geo.tapered((side * .13, .49, .12), (side * .14, .16, .09), .055, .04, 3, b["Leg_L"] if side < 0 else b["Leg_R"], 6)
        foot = "Foot_L" if side < 0 else "Foot_R"
        for toe in (-1, 0, 1):
            geo.tapered((side * .14, .14, .09), (side * .14 + toe * .10, .07, -.10 + abs(toe) * .07), .027, .006, 3, b[foot], 5)
    for side in (-1, 0, 1):
        geo.tapered((side * .10, .84, .51), (side * .13, .79, .78), .08, .012, 2, b["Tail"], 5)
    return bones


def hare(geo):
    bones = [("Root", -1, (0, 0, 0)), ("Pelvis", 0, (0, .40, .18)), ("Spine", 1, (0, .10, -.20)),
             ("Shoulder", 2, (0, .08, -.25)), ("Neck", 3, (0, .09, -.22)), ("Head", 4, (0, .10, -.17)),
             ("Ear_L", 5, (-.10, .11, -.02)), ("EarTip_L", 6, (0, .20, -.02)), ("Ear_R", 5, (.10, .11, -.02)),
             ("EarTip_R", 8, (0, .20, -.02)), ("Tail", 1, (0, .02, .30)),
             ("ForeUpper_L", 3, (-.14, -.10, -.12)), ("ForeLower_L", 11, (0, -.17, -.03)),
             ("ForeUpper_R", 3, (.14, -.10, -.12)), ("ForeLower_R", 13, (0, -.17, -.03)),
             ("HindUpper_L", 1, (-.20, -.09, .16)), ("HindLower_L", 15, (0, -.20, -.04)),
             ("HindUpper_R", 1, (.20, -.09, .16)), ("HindLower_R", 17, (0, -.20, -.04))]
    b = {n: i for i, (n, _, _) in enumerate(bones)}
    geo.ellipsoid((0, .53, .12), (.30, .27, .46), 0, b["Spine"], 11, 7)
    geo.ellipsoid((0, .50, .39), (.29, .29, .30), 0, b["Pelvis"], 10, 6)
    geo.ellipsoid((0, .42, -.16), (.23, .14, .36), 1, b["Spine"], 9, 5)
    geo.tapered((0, .63, -.30), (0, .78, -.49), .17, .13, 0, b["Neck"], 7)
    geo.ellipsoid((0, .85, -.59), (.18, .17, .22), 0, b["Head"], 9, 6)
    geo.ellipsoid((0, .77, -.78), (.13, .09, .18), 1, b["Head"], 8, 5)
    geo.ellipsoid((0, .75, -.91), (.047, .038, .06), 2, b["Head"], 6, 4)
    for side in (-1, 1):
        geo.ellipsoid((side * .145, .88, -.68), (.022, .025, .02), 3, b["Head"], 6, 4)
        ear = "Ear_L" if side < 0 else "Ear_R"
        tip = "EarTip_L" if side < 0 else "EarTip_R"
        # Long, tapered, swept-back ears make this a hare rather than a generic rabbit.
        geo.tapered((side * .08, .93, -.58), (side * .13, 1.32, -.56), .075, .048, 0, b[ear], 7)
        geo.tapered((side * .13, 1.32, -.56), (side * .18, 1.62, -.52), .048, .012, 1, b[tip], 7)
    geo.ellipsoid((0, .52, .70), (.15, .15, .16), 1, b["Tail"], 8, 5)
    for side, upper, lower, x, z, knee in [
        (-1, "ForeUpper_L", "ForeLower_L", -.16, -.37, .31), (1, "ForeUpper_R", "ForeLower_R", .16, -.37, .31),
        (-1, "HindUpper_L", "HindLower_L", -.21, .48, .29), (1, "HindUpper_R", "HindLower_R", .21, .48, .29)]:
        if z < 0:
            geo.tapered((x, .43, z), (x, knee, z), .085, .065, 0, b[upper], 6)
            geo.tapered((x, knee, z), (x, .09, z - .06), .06, .042, 2, b[lower], 6)
            geo.ellipsoid((x, .075, z - .14), (.08, .055, .17), 2, b[lower], 7, 4)
        else:
            geo.ellipsoid((x, .41, z), (.16, .20, .22), 0, b[upper], 8, 5)
            geo.tapered((x, .40, z), (x, knee, z - .05), .105, .07, 0, b[upper], 7)
            geo.tapered((x, knee, z - .05), (x, .09, z - .15), .07, .045, 2, b[lower], 7)
            geo.ellipsoid((x, .075, z - .22), (.09, .055, .18), 2, b[lower], 7, 4)
    return bones


def tortoise(geo):
    bones = [("Root", -1, (0, 0, 0)), ("Shell", 0, (0, .35, .04)), ("Neck", 0, (0, .16, -.31)),
             ("Head", 2, (0, .06, -.20)), ("Tail", 0, (0, .02, .38)),
             ("Leg_FL", 0, (-.31, -.04, -.28)), ("Foot_FL", 5, (0, -.20, -.02)),
             ("Leg_FR", 0, (.31, -.04, -.28)), ("Foot_FR", 7, (0, -.20, -.02)),
             ("Leg_BL", 0, (-.31, -.04, .28)), ("Foot_BL", 9, (0, -.20, .02)),
             ("Leg_BR", 0, (.31, -.04, .28)), ("Foot_BR", 11, (0, -.20, .02))]
    b = {n: i for i, (n, _, _) in enumerate(bones)}
    geo.ellipsoid((0, .61, .03), (.58, .43, .72), 0, b["Shell"], 12, 7)
    # Raised segmented scutes, dark lower lip and broad plastron create the distinct domed shell.
    geo.ellipsoid((0, .40, .02), (.59, .15, .73), 2, b["Shell"], 12, 5)
    geo.ellipsoid((0, .29, .01), (.43, .10, .53), 1, b["Root"], 10, 5)
    for row, z in enumerate((-.40, -.12, .17, .43)):
        for col, x in enumerate((-0.28, 0, 0.28)):
            if (row in (0, 3) and col != 1) or (row in (1, 2) and col == 1):
                continue
            geo.ellipsoid((x, .86 - abs(x) * .26 - abs(z) * .08, z), (.18, .10, .21), 3 if (row + col) % 3 == 0 else 1, b["Shell"], 7, 4)
    geo.tapered((0, .52, -.52), (0, .56, -.79), .19, .14, 0, b["Neck"], 8)
    geo.ellipsoid((0, .59, -.86), (.22, .18, .22), 1, b["Head"], 8, 5)
    geo.tapered((0, .54, -1.01), (0, .50, -1.15), .11, .065, 2, b["Head"], 6)
    for side in (-1, 1):
        geo.ellipsoid((side * .18, .65, -.91), (.025, .027, .02), 4, b["Head"], 6, 4)
    geo.tapered((0, .42, .69), (0, .37, .88), .09, .01, 3, b["Tail"], 6)
    for name, x, z in [("FL", -.38, -.40), ("FR", .38, -.40), ("BL", -.38, .40), ("BR", .38, .40)]:
        leg, foot = "Leg_" + name, "Foot_" + name
        geo.tapered((x * .72, .50, z * .78), (x, .28, z), .14, .18, 1, b[leg], 7)
        geo.ellipsoid((x, .17, z - (.05 if z < 0 else -.05)), (.17, .17, .20), 0, b[foot], 8, 5)
        for toe in (-1, 0, 1):
            geo.tapered((x + toe * .07, .13, z - (.10 if z < 0 else -.08)), (x + toe * .09, .08, z - (.20 if z < 0 else -.17)), .04, .01, 3, b[foot], 5)
    return bones


def snowfox(geo):
    bones = [("Root", -1, (0, 0, 0)), ("Pelvis", 0, (0, .58, .18)), ("Spine", 1, (0, .12, -.25)),
             ("Shoulder", 2, (0, .11, -.25)), ("Neck", 3, (0, .13, -.29)), ("Head", 4, (0, .12, -.20)),
             ("Ear_L", 5, (-.12, .10, 0)), ("Ear_R", 5, (.12, .10, 0)), ("TailBase", 1, (0, .02, .36)),
             ("TailMid", 8, (0, .01, .32)), ("TailTip", 9, (0, .02, .30)),
             ("ForeUpper_L", 3, (-.19, -.13, -.17)), ("ForeLower_L", 11, (0, -.24, -.02)),
             ("ForeUpper_R", 3, (.19, -.13, -.17)), ("ForeLower_R", 13, (0, -.24, -.02)),
             ("HindUpper_L", 1, (-.20, -.14, .18)), ("HindLower_L", 15, (0, -.24, -.02)),
             ("HindUpper_R", 1, (.20, -.14, .18)), ("HindLower_R", 17, (0, -.24, -.02))]
    b = {n: i for i, (n, _, _) in enumerate(bones)}
    geo.ellipsoid((0, .73, .10), (.34, .30, .56), 0, b["Spine"], 11, 7)
    geo.ellipsoid((0, .66, .39), (.31, .26, .34), 0, b["Pelvis"], 9, 6)
    geo.ellipsoid((0, .63, -.16), (.28, .20, .40), 1, b["Shoulder"], 9, 5)
    geo.tapered((0, .80, -.34), (0, .96, -.56), .18, .13, 0, b["Neck"], 7)
    geo.ellipsoid((0, 1.02, -.66), (.20, .18, .22), 0, b["Head"], 9, 6)
    geo.tapered((0, .99, -.81), (0, .91, -1.10), .12, .015, 2, b["Head"], 7)
    geo.ellipsoid((0, .91, -1.07), (.06, .05, .075), 3, b["Head"], 6, 4)
    for side in (-1, 1):
        geo.ellipsoid((side * .17, 1.08, -.72), (.025, .028, .02), 3, b["Head"], 6, 4)
        geo.tapered((side * .11, 1.14, -.57), (side * .17, 1.50, -.50), .10, .008, 0, b["Ear_L"] if side < 0 else b["Ear_R"], 6)
        geo.tapered((side * .25, .86, -.47), (side * .36, .81, -.27), .09, .018, 1, b["Neck"], 6)
    # A broad snowy brush tail is segmented for a readable idle sway and running counterbalance.
    geo.tapered((0, .69, .52), (0, .81, .83), .18, .22, 0, b["TailBase"], 8)
    geo.ellipsoid((0, .83, 1.00), (.24, .24, .30), 1, b["TailMid"], 8, 5)
    geo.ellipsoid((0, .86, 1.23), (.19, .20, .23), 1, b["TailTip"], 7, 4)
    for side, upper, lower, x, z in [
        (-1, "ForeUpper_L", "ForeLower_L", -.20, -.39), (1, "ForeUpper_R", "ForeLower_R", .20, -.39),
        (-1, "HindUpper_L", "HindLower_L", -.21, .43), (1, "HindUpper_R", "HindLower_R", .21, .43)]:
        geo.tapered((x, .66, z), (x, .37, z - .03), .12, .075, 0, b[upper], 7)
        geo.tapered((x, .37, z - .03), (x, .12, z - .11), .075, .052, 2, b[lower], 7)
        geo.ellipsoid((x, .09, z - .17), (.10, .07, .15), 2, b[lower], 7, 4)
    return bones


def specs():
    idle = [
        ("cliff_gull", "WestreachCliffGull", "gull", ["Feathered storm-grey gull coat", "Pale breast and head", "Charcoal flight feathers", "Ochre beak and legs", "Bright gull eyes"], [(.87,.88,.86),(.88,.84,.70),(.18,.23,.26),(.72,.41,.12),(.86,.58,.18)], gull, [
            ("idle", 2.5, [("Neck","x",[.01,-.02,.01,.03,.01]),("Head","z",[-.02,0,.02,0,-.02]),("Wing_L","z",[0,.015,0,-.015,0]),("Wing_R","z",[0,-.015,0,.015,0])]),
            ("walk", .9, [("Leg_L","x",[-.24,0,.24,0,-.24]),("Leg_R","x",[.24,0,-.24,0,.24]),("Head","x",[.02,0,-.02,0,.02])]),
            ("run", .62, [("Leg_L","x",[-.46,.18,.46,-.18,-.46]),("Leg_R","x",[.46,-.18,-.46,.18,.46]),("Wing_L","z",[.02,.15,.20,.15,.02]),("Wing_R","z",[-.02,-.15,-.20,-.15,-.02]),("WingTip_L","z",[0,.12,.16,.12,0]),("WingTip_R","z",[0,-.12,-.16,-.12,0])])]),
        ("sunmere_burrow_hare", "SunmereBurrowHare", "hare", ["Oat-gold hare coat", "Cream throat and ear interiors", "Dark paws and nose", "Warm eyes"], [(.94,.90,.80),(.83,.67,.43),(.24,.17,.11),(.72,.34,.08)], hare, [
            ("idle", 2.2, [("Head","x",[.02,-.02,.02,.035,.02]),("Ear_L","z",[-.06,.04,.08,-.02,-.06]),("Ear_R","z",[.06,-.04,-.08,.02,.06]),("Tail","x",[0,.04,0,-.04,0])]),
            ("walk", .8, [("ForeUpper_L","x",[-.34,0,.34,0,-.34]),("ForeUpper_R","x",[.34,0,-.34,0,.34]),("HindUpper_L","x",[.32,0,-.32,0,.32]),("HindUpper_R","x",[-.32,0,.32,0,-.32]),("Ear_L","x",[0,-.08,0,.08,0]),("Ear_R","x",[0,-.08,0,.08,0])]),
            ("run", .48, [("ForeUpper_L","x",[-.72,.18,.72,-.18,-.72]),("ForeUpper_R","x",[.72,-.18,-.72,.18,.72]),("HindUpper_L","x",[.68,-.16,-.68,.16,.68]),("HindUpper_R","x",[-.68,.16,.68,-.16,-.68]),("Spine","z",[0,-.08,.12,-.08,0]),("Ear_L","x",[0,-.18,-.12,.02,0]),("Ear_R","x",[0,-.18,-.12,.02,0])])]),
        ("southwatch_tideback_tortoise", "SouthwatchTidebackTortoise", "tortoise", ["Salt-moss carapace", "Sand-worn plastron", "Olive scute facets", "Soft green shell rim", "Dark shell seams"], [(.89,.90,.80),(.55,.45,.31),(.76,.70,.44),(.27,.36,.20),(.15,.20,.12)], tortoise, [
            ("idle", 3.0, [("Neck","x",[0,-.025,0,.035,0]),("Head","z",[-.02,0,.02,0,-.02]),("Leg_FL","x",[0,.015,0,-.015,0]),("Leg_BR","x",[0,-.015,0,.015,0])]),
            ("walk", 1.45, [("Leg_FL","x",[-.15,0,.15,0,-.15]),("Leg_FR","x",[.15,0,-.15,0,.15]),("Leg_BL","x",[.14,0,-.14,0,.14]),("Leg_BR","x",[-.14,0,.14,0,-.14]),("Neck","x",[0,.04,0,-.04,0])]),
            ("run", .95, [("Leg_FL","x",[-.24,.08,.24,-.08,-.24]),("Leg_FR","x",[.24,-.08,-.24,.08,.24]),("Leg_BL","x",[.22,-.07,-.22,.07,.22]),("Leg_BR","x",[-.22,.07,.22,-.07,-.22]),("Neck","x",[0,.08,-.04,-.08,0]),("Head","x",[0,-.08,.04,.08,0])])]),
        ("high_crown_snow_fox", "HighCrownSnowFox", "snowfox", ["Frost-pale fox pelt", "Snow-white throat and brush", "Slate paw and nose tips", "Amber eyes"], [(.91,.94,.93),(.96,.95,.88),(.20,.26,.31),(.83,.43,.08)], snowfox, [
            ("idle", 2.6, [("Neck","x",[0,-.02,0,.02,0]),("Head","z",[-.02,0,.02,0,-.02]),("TailMid","x",[0,-.08,0,.08,0]),("TailTip","z",[-.08,0,.08,0,-.08])]),
            ("walk", .88, [("ForeUpper_L","x",[-.27,0,.27,0,-.27]),("ForeUpper_R","x",[.27,0,-.27,0,.27]),("HindUpper_L","x",[.23,0,-.23,0,.23]),("HindUpper_R","x",[-.23,0,.23,0,-.23]),("TailBase","x",[0,-.04,-.08,-.04,0])]),
            ("run", .56, [("ForeUpper_L","x",[-.60,.18,.60,-.18,-.60]),("ForeUpper_R","x",[.60,-.18,-.60,.18,.60]),("HindUpper_L","x",[.56,-.16,-.56,.16,.56]),("HindUpper_R","x",[-.56,.16,.56,-.16,-.56]),("Spine","z",[0,-.07,.10,-.07,0]),("TailBase","x",[0,-.12,-.20,-.12,0]),("TailTip","z",[0,.12,.18,.12,0])])]),
    ]
    return idle


def build():
    out = ROOT / "characters"
    out.mkdir(exist_ok=True)
    for slug, name, coat, labels, colors, geometry_fn, animations in specs():
        materials = [mat(label, color) for label, color in zip(labels, colors)]
        geo = riglib.Geometry(len(materials))
        bones = geometry_fn(geo)
        data = riglib.encode_gltf(name, materials, bones, geo, animations)
        data = coats.embed_texture(data, coats.make_coat_png(coat, 911 + sum(map(ord, slug))))
        path = out / (slug + ".glb")
        path.write_bytes(data)
        vertices = sum(len(group["p"]) // 3 for group in geo.groups.values())
        print(f"Wrote {path.name}: {len(data):,} bytes, {len(bones)} bones, {vertices:,} vertices, embedded 128px coat, idle/walk/run")


if __name__ == "__main__":
    build()
