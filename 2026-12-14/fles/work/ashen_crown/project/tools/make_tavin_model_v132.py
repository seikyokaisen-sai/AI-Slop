"""Generate Tavin, Mira's route-running younger brother, as an original rigged GLB."""
from __future__ import annotations
import math, random, struct, zlib
from pathlib import Path
import sys
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(Path(__file__).resolve().parent))
import make_boss_models as rig
from make_story_npc_models import HumanGeometry

BONES = [
    ("Root", -1, (0,0,0)),
    ("Pelvis",0,(0,.82,0)), ("Spine",1,(0,.28,0)), ("Chest",2,(0,.33,0)),
    ("Neck",3,(0,.20,0)), ("Head",4,(0,.17,0)),
    ("HairCap",5,(0,.025,.015)), ("Fringe_L",5,(-.045,.01,-.045)), ("Fringe_R",5,(.045,.005,-.045)),
    ("Shoulder_L",3,(-.30,.01,0)), ("Arm_L",9,(0,0,0)), ("Forearm_L",10,(0,-.32,0)), ("Hand_L",11,(0,-.29,0)),
    ("Shoulder_R",3,(.30,.01,0)), ("Arm_R",13,(0,0,0)), ("Forearm_R",14,(0,-.32,0)), ("Hand_R",15,(0,-.29,0)),
    ("Thigh_L",1,(-.15,-.015,0)), ("Calf_L",17,(0,-.37,0)), ("Foot_L",18,(0,-.33,-.025)),
    ("Thigh_R",1,(.15,-.015,0)), ("Calf_R",20,(0,-.37,0)), ("Foot_R",21,(0,-.33,-.025)),
    ("CoatTail_L",1,(-.095,-.08,.10)), ("CoatTail_R",1,(.095,-.08,.10)),
    ("Case",1,(.22,.00,.10)), ("CaseFlap",24,(0,.11,-.015)),
    ("RouteCord",3,(-.18,.10,-.10)),
]


def mat(name, color, rough=.9, metallic=0.0, emission=None):
    pbr={"baseColorFactor":[*color,1.0],"metallicFactor":metallic,"roughnessFactor":rough}
    v={"name":name,"pbrMetallicRoughness":pbr}
    if emission is not None: v["emissiveFactor"]=list(emission)
    return v


def png_chunk(kind:bytes,payload:bytes)->bytes:
    return struct.pack(">I",len(payload))+kind+payload+struct.pack(">I",zlib.crc32(kind+payload)&0xffffffff)


def cloth_atlas()->bytes:
    # Small woven, route-worn russet/lichen/ink pattern. It is deliberately
    # quieter than Mira's thread palette so the case and hair silhouette read.
    w=h=96; rng=random.Random(30717); pixels=bytearray()
    colors=((99,78,55),(112,88,61),(76,82,61),(61,69,55))
    for y in range(h):
        for x in range(w):
            weave=math.sin(math.tau*(x/6.0+y*.055))*math.sin(math.tau*(y/7.0-x*.03))
            stripe=math.sin(math.tau*(y/24.0+math.sin(math.tau*x/48.0)*.035))
            noise=rng.randrange(-3,4); q=weave*.30+stripe*.21+noise*.035
            c=colors[0 if q<-.3 else 1 if q<.03 else 2 if q<.38 else 3]
            pixels.extend(max(0,min(255,k+noise)) for k in c); pixels.append(255)
    raw=b"".join(b"\0"+pixels[y*w*4:(y+1)*w*4] for y in range(h))
    return b"\x89PNG\r\n\x1a\n"+png_chunk(b"IHDR",struct.pack(">IIBBBBB",w,h,8,6,0,0,0))+png_chunk(b"IDAT",zlib.compress(raw,9))+png_chunk(b"IEND",b"")


def face(g,b,skin,eyes,hair,brow,ink):
    # Narrow cheekbones, small nose, tired but alert hazel eyes.
    g.ellipsoid((0,1.91,-.005),(.205,.257,.174),skin,b["Head"],11,7)
    g.ellipsoid((0,1.78,-.024),(.154,.115,.142),skin,b["Head"],9,5)
    for side in (-1,1):
        g.ellipsoid((side*.195,1.92,.005),(.043,.067,.05),skin,b["Head"],7,4)
        g.ellipsoid((side*.078,1.945,-.163),(.045,.024,.014),brow,b["Head"],7,4)
        g.ellipsoid((side*.078,1.938,-.176),(.018,.018,.008),eyes,b["Head"],7,4)
    g.tapered((0,1.91,-.172),(0,1.815,-.194),.026,.017,skin,b["Head"],5)
    g.ellipsoid((0,1.805,-.185),(.024,.015,.018),skin,b["Head"],6,4)
    g.tapered((-.05,1.72,-.158),(.05,1.72,-.158),.006,.005,brow,b["Head"],4)


def build_tavin():
    materials=[
        mat("Tavin · road-worn lichen weave",(1,1,1),.96),
        mat("Warm oat shirt",(.68,.58,.42),.96),
        mat("Weathered russet leather",(.28,.15,.09),.94),
        mat("Dark repaired case leather",(.18,.105,.066),.92),
        mat("Old dispatch brass",(.56,.40,.22),.66,.34),
        mat("Muted river-blue route cord",(.20,.32,.37),.91),
        mat("Chestnut hair",(.21,.083,.043),.93),
        mat("Sun-warmed skin",(.68,.46,.34),.89),
        mat("Hazel eyes",(.42,.23,.08),.39,0,(.08,.026,.004)),
        mat("Ink on two fingers",(.045,.075,.10),.78),
        mat("Worn trouser charcoal",(.16,.19,.18),.97),
        mat("Boot-dark iron",(.12,.13,.12),.64,.28),
        mat("Uneven hem thread",(.69,.48,.25),.8),
        mat("Soft mouth",(.39,.20,.16),.93),
    ]
    g=HumanGeometry(len(materials)); b={x[0]:i for i,x in enumerate(BONES)}
    # Lean courier frame, shorter and lighter than Mira; no armor or weapon silhouette.
    g.ellipsoid((0,1.405,.008),(.245,.312,.17),0,b["Chest"],11,7)
    g.ellipsoid((0,1.405,-.167),(.177,.26,.035),1,b["Chest"],9,5)
    g.tapered((0,1.18,.014),(0,.91,.03),.195,.205,0,b["Pelvis"],9)
    # The short split road-coat has an uneven self-repaired hem.
    g.ribbon([(-.045,1.29,.045),(-.22,1.03,.105),(-.25,.71,.14),(-.08,.67,.14)],.27,0,b["CoatTail_L"])
    g.ribbon([(.045,1.29,.045),(.20,1.03,.11),(.18,.77,.13),(.07,.70,.13)],.25,0,b["CoatTail_R"])
    g.ribbon([(-.22,.75,.15),(-.14,.72,.15),(-.07,.73,.15)],.018,12,b["CoatTail_L"])
    g.ribbon([(.08,.76,.14),(.16,.75,.14),(.20,.77,.14)],.016,12,b["CoatTail_R"])
    # Underlayer, collar, short uneven shoulder wrap and waist belt.
    g.ellipsoid((0,1.54,-.185),(.14,.18,.025),1,b["Chest"],9,5)
    g.ribbon([(-.28,1.72,.08),(-.18,1.83,.18),(.12,1.78,.18),(.29,1.56,.07)],.12,2,b["Chest"])
    g.tapered((-.23,1.04,-.005),(.23,1.04,-.005),.035,.035,2,b["Pelvis"],7)
    g.box((-.02,1.04,-.17),(.105,.105,.035),4,b["Pelvis"])
    # Harness crosses the chest and fastens to a repaired dispatch case at the hip.
    g.tapered((-.235,1.72,-.115),(.235,1.05,-.12),.045,.042,2,b["Chest"],6)
    g.tapered((-.235,1.72,-.145),(.235,1.05,-.15),.012,.012,4,b["Chest"],5)
    g.ellipsoid((-.20,1.68,-.16),(.055,.06,.025),4,b["Chest"],7,4)
    # Cross-body case: squared silhouette with brass corner repairs, visible patch and stamp.
    g.box((.255,1.02,-.125),(.34,.34,.16),3,b["Case"])
    g.box((.255,1.105,-.215),(.31,.15,.025),2,b["CaseFlap"])
    g.box((.255,1.105,-.232),(.19,.032,.012),4,b["CaseFlap"])
    g.box((.105,.875,-.22),(.072,.09,.025),2,b["Case"])
    for sx in (.105,.405):
        for sy in (.875,1.165):
            g.box((sx,sy,-.213),(.035,.045,.018),4,b["Case"])
    # A deliberately mismatched repair stitch makes the case recognizable at range.
    for i in range(4):
        x=.17+i*.055; y=.91+i*.045
        g.tapered((x,y,-.235),(x+.025,y+.025,-.236),.008,.007,12,b["Case"],4)
    # Two paired route loops and a lone knot are family code, not ornamental jewelry.
    g.tapered((-.20,1.05,-.205),(-.12,.97,-.22),.018,.018,5,b["RouteCord"],5)
    g.tapered((-.12,.97,-.22),(-.015,1.00,-.22),.018,.018,5,b["RouteCord"],5)
    g.tapered((-.19,1.015,-.225),(-.115,.94,-.225),.010,.010,12,b["RouteCord"],4)
    for pos in [(-.18,1.045,-.235),(-.12,.98,-.238),(.05,1.085,-.20)]:
        g.ellipsoid(pos,(.035,.032,.025),4,b["RouteCord"],7,4)
    # Head: chestnut cap and irregular fringe, one side visibly cut shorter.
    face(g,b,7,8,6,9,6)
    g.ellipsoid((0,2.115,.02),(.205,.135,.184),6,b["HairCap"],10,6)
    # Swept uneven fringe, ending at different heights like a self-cut edge.
    g.tapered((-.18,2.19,-.095),(-.14,2.03,-.155),.073,.038,6,b["Fringe_L"],6)
    g.tapered((-.10,2.22,-.12),(-.045,2.07,-.173),.070,.028,6,b["Fringe_L"],6)
    g.tapered((-.02,2.22,-.13),(.035,2.02,-.173),.067,.025,6,b["Fringe_R"],6)
    g.tapered((.065,2.20,-.12),(.14,2.11,-.157),.062,.03,6,b["Fringe_R"],6)
    g.tapered((.12,2.17,-.08),(.20,2.08,-.11),.055,.024,6,b["Head"],6)
    # Two small ink stains on index/middle fingertips of the writing hand.
    g.ellipsoid((.34,.805,-.092),(.022,.045,.018),9,b["Hand_R"],6,4)
    g.ellipsoid((.385,.795,-.092),(.022,.041,.018),9,b["Hand_R"],6,4)
    # Hands and arms: narrow sleeves, one rolled cuff and a repair-tool loop.
    for side,shoulder,arm,fore,hand in [(-1,"Shoulder_L","Arm_L","Forearm_L","Hand_L"),(1,"Shoulder_R","Arm_R","Forearm_R","Hand_R")]:
        g.ellipsoid((side*.30,1.72,.0),(.145,.135,.14),2,b[shoulder],8,5)
        g.tapered((side*.30,1.70,.005),(side*.33,1.37,.005),.105,.088,0,b[arm],7)
        g.tapered((side*.33,1.37,.005),(side*.34,1.045,-.005),.084,.069,1,b[fore],7)
        g.ellipsoid((side*.34,.99,-.015),(.068,.09,.065),7,b[hand],7,4)
        g.tapered((side*.35,1.09,-.01),(side*.35,1.035,-.01),.09,.076,2,b[fore],6)
        for finger in range(3):
            fx=side*(.29+.045*finger)
            g.tapered((fx,.97,-.045),(fx,.89,-.072),.018,.011,7,b[hand],5)
    # Narrow road trousers, stitched knee panels and practical boots.
    for side,thigh,calf,foot in [(-1,"Thigh_L","Calf_L","Foot_L"),(1,"Thigh_R","Calf_R","Foot_R")]:
        x=side*.15
        g.tapered((x,.90,.015),(x,.53,.015),.112,.092,10,b[thigh],7)
        g.ellipsoid((x,.54,-.015),(.096,.086,.09),2,b[calf],7,4)
        g.tapered((x,.50,.018),(x,.17,.018),.084,.065,10,b[calf],7)
        g.box((x,.12,-.09),(.16,.14,.24),11,b[foot])
        g.box((x,.18,-.19),(.17,.045,.14),2,b[foot])
        g.tapered((x-.065,.34,-.07),(x+.065,.34,-.07),.012,.012,12,b[calf],5)
    anim=[
        ("idle",2.35,[("Spine","x",[0,-.012,-.018,-.005,0]),("Head","z",[0,.022,-.018,-.008,0]),("Fringe_L","z",[0,.012,.018,.006,0]),("CaseFlap","x",[0,.018,.008,-.008,0]),("RouteCord","z",[0,.012,.020,.008,0])]),
        ("walk",.78,[("Thigh_L","x",[-.39,0,.39,0,-.39]),("Thigh_R","x",[.39,0,-.39,0,.39]),("Calf_L","x",[.04,-.15,-.02,.14,.04]),("Calf_R","x",[-.02,.14,.04,-.15,-.02]),("Arm_L","x",[.22,0,-.22,0,.22]),("Arm_R","x",[-.20,0,.20,0,-.20]),("Case","x",[0,.025,0,-.025,0]),("CoatTail_L","x",[0,.045,.015,-.045,0]),("CoatTail_R","x",[0,-.04,-.012,.04,0])]),
        ("run",.55,[("Thigh_L","x",[-.64,0,.64,0,-.64]),("Thigh_R","x",[.64,0,-.64,0,.64]),("Arm_L","x",[.36,0,-.36,0,.36]),("Arm_R","x",[-.35,0,.35,0,-.35]),("Spine","x",[-.065,-.08,-.07,-.055,-.065]),("Case","x",[0,.05,.015,-.045,0]),("CoatTail_L","x",[.04,-.08,.01,.07,.04]),("CoatTail_R","x",[-.035,.075,-.01,-.065,-.035])]),
        ("talk",1.55,[("Spine","z",[0,-.025,.018,.01,0]),("Head","z",[0,.035,-.045,.018,0]),("Arm_R","z",[0,.10,.17,.05,0]),("Forearm_R","x",[0,-.08,-.16,-.04,0]),("Hand_R","z",[0,.07,.12,.025,0])]),
        ("gesture",1.20,[("Spine","x",[0,-.035,-.055,-.01,0]),("Head","z",[0,-.02,.065,.025,0]),("Shoulder_R","z",[0,-.08,-.15,-.06,0]),("Arm_R","z",[0,-.14,-.38,-.18,0]),("Forearm_R","x",[0,-.10,-.25,-.12,0]),("Hand_R","z",[0,.11,.16,.04,0])]),
        ("inspect_case",1.05,[("Head","x",[0,.06,.12,.035,0]),("Spine","x",[0,-.045,-.08,-.025,0]),("Arm_R","z",[0,-.12,-.34,-.15,0]),("Forearm_R","x",[0,-.16,-.28,-.12,0]),("Hand_R","z",[0,.05,.11,.04,0]),("CaseFlap","x",[0,.045,.08,.025,0])]),
    ]
    return materials,BONES,g,anim,cloth_atlas()


def main():
    materials,bones,geo,animations,texture=build_tavin()
    data=rig.encode_gltf("TavinRouteRunner",materials,bones,geo,animations)
    data=__import__("make_wildlife_models").embed_texture(data,texture,0)
    out=ROOT/"characters"/"tavin_route_runner.glb"
    out.write_bytes(data)
    vertices=sum(len(group["p"])//3 for group in geo.groups.values())
    print(f"Wrote {out.name}: {len(data):,} bytes, {len(bones)} bones, {vertices:,} vertices, {len(animations)} clips, authored cloth atlas")

if __name__ == "__main__":
    main()
