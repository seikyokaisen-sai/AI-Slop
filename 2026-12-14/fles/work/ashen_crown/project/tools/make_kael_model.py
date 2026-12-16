"""Build an original low-poly, skinned glTF model and animation set for Kael."""
from __future__ import annotations

import json
import math
import struct
from pathlib import Path

OUT = Path(__file__).resolve().parents[1] / "characters" / "kael_whitewake.glb"

MATERIALS = [
    {"name":"Porcelain skin","pbrMetallicRoughness":{"baseColorFactor":[0.81,0.70,0.66,1],"metallicFactor":0,"roughnessFactor":0.84}},
    {"name":"Midnight courier coat","pbrMetallicRoughness":{"baseColorFactor":[0.075,0.11,0.17,1],"metallicFactor":0.05,"roughnessFactor":0.88}},
    {"name":"Storm-blue cloth","pbrMetallicRoughness":{"baseColorFactor":[0.13,0.22,0.30,1],"metallicFactor":0,"roughnessFactor":0.92}},
    {"name":"Aged silver","pbrMetallicRoughness":{"baseColorFactor":[0.48,0.53,0.58,1],"metallicFactor":0.52,"roughnessFactor":0.48}},
    {"name":"Warm leather","pbrMetallicRoughness":{"baseColorFactor":[0.25,0.13,0.095,1],"metallicFactor":0,"roughnessFactor":0.86}},
    {"name":"Burgundy scarf","pbrMetallicRoughness":{"baseColorFactor":[0.42,0.075,0.105,1],"metallicFactor":0,"roughnessFactor":0.9}},
    {"name":"Moonstone","pbrMetallicRoughness":{"baseColorFactor":[0.40,0.75,0.88,1],"metallicFactor":0.18,"roughnessFactor":0.28}},
    {"name":"Blue-grey eyes","pbrMetallicRoughness":{"baseColorFactor":[0.11,0.34,0.48,1],"metallicFactor":0,"roughnessFactor":0.34}},
    {"name":"Ivory shirt","pbrMetallicRoughness":{"baseColorFactor":[0.77,0.75,0.66,1],"metallicFactor":0,"roughnessFactor":0.92}},
    {"name":"Winter-silver hair","pbrMetallicRoughness":{"baseColorFactor":[0.80,0.85,0.88,1],"metallicFactor":0.035,"roughnessFactor":0.91}},
    {"name":"Soft rose lip","pbrMetallicRoughness":{"baseColorFactor":[0.52,0.25,0.27,1],"metallicFactor":0,"roughnessFactor":0.88}},
    {"name":"Courier brass","pbrMetallicRoughness":{"baseColorFactor":[0.64,0.43,0.20,1],"metallicFactor":0.48,"roughnessFactor":0.54}},
    {"name":"Ink-dark stitch","pbrMetallicRoughness":{"baseColorFactor":[0.035,0.048,0.063,1],"metallicFactor":0,"roughnessFactor":0.94}},
]
MAT = {"skin":0,"coat":1,"blue":2,"silver":3,"leather":4,"scarf":5,"moon":6,"eyes":7,"ivory":8,"hair":9,"lip":10,"brass":11,"ink":12}

# Rest-pose world positions. Animation bones are named and kept intentionally
# compact so the GLB can be used on the project's Compatibility renderer.
BONES = [
    ("Root",-1,(0,0,0)), ("Pelvis",0,(0,.91,0)), ("Spine",1,(0,.39,0)),
    ("Chest",2,(0,.35,0)), ("Neck",3,(0,.25,0)), ("Head",4,(0,.20,0)),
    ("Shoulder_L",3,(-.34,.02,0)), ("UpperArm_L",6,(0,0,0)), ("Forearm_L",7,(0,-.39,0)), ("Hand_L",8,(0,-.34,0)),
    ("Shoulder_R",3,(.34,.02,0)), ("UpperArm_R",10,(0,0,0)), ("Forearm_R",11,(0,-.39,0)), ("Hand_R",12,(0,-.34,0)),
    ("Thigh_L",1,(-.17,-.03,0)), ("Calf_L",14,(0,-.43,0)), ("Foot_L",15,(0,-.35,-.03)),
    ("Thigh_R",1,(.17,-.03,0)), ("Calf_R",17,(0,-.43,0)), ("Foot_R",18,(0,-.35,-.03)),
]
GLOBAL_BONES: list[tuple[float,float,float]] = []
for _name, _parent, _position in BONES:
    if _parent < 0:
        GLOBAL_BONES.append(_position)
    else:
        _p = GLOBAL_BONES[_parent]
        GLOBAL_BONES.append((_p[0]+_position[0],_p[1]+_position[1],_p[2]+_position[2]))


class Geometry:
    def __init__(self) -> None:
        self.groups: dict[int, dict[str,list]] = {i:{"p":[],"n":[],"uv":[],"j":[],"w":[],"idx":[]} for i in range(len(MATERIALS))}

    def triangle(self, material: int, bone: int, a, b, c, uv_a=(0,0), uv_b=(1,0), uv_c=(1,1), normals=None) -> None:
        cross = ((b[1]-a[1])*(c[2]-a[2])-(b[2]-a[2])*(c[1]-a[1]),
                 (b[2]-a[2])*(c[0]-a[0])-(b[0]-a[0])*(c[2]-a[2]),
                 (b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0]))
        mag = max(1e-8, math.sqrt(sum(v*v for v in cross)))
        normal = tuple(v/mag for v in cross)
        if normals is not None and sum(normal[i]*normals[i] for i in range(3)) < 0.0:
            b,c=c,b; uv_b,uv_c=uv_c,uv_b
        g = self.groups[material]
        for point, uv in zip((a,b,c),(uv_a,uv_b,uv_c)):
            g["p"].extend(point); g["n"].extend(normals if normals else normal); g["uv"].extend(uv)
            g["j"].extend((bone,0,0,0)); g["w"].extend((1.0,0.0,0.0,0.0))
            g["idx"].append(len(g["idx"]))

    def quad(self, material: int, bone: int, a, b, c, d, normal=None) -> None:
        self.triangle(material,bone,a,b,c,(0,0),(1,0),(1,1),normal)
        self.triangle(material,bone,a,c,d,(0,0),(1,1),(0,1),normal)

    def cap(self, material: int, bone: int, points, normal) -> None:
        center=tuple(sum(p[i] for p in points)/len(points) for i in range(3))
        for i in range(len(points)):
            self.triangle(material,bone,center,points[i],points[(i+1)%len(points)],normals=normal)

    def box(self, center, size, material: int, bone: int, bevel: float=0.0) -> None:
        cx,cy,cz=center; sx,sy,sz=(v*.5 for v in size)
        faces=[
            (((-sx,-sy,-sz),(sx,-sy,-sz),(sx,sy,-sz),(-sx,sy,-sz)),(0,0,-1)),
            (((sx,-sy,sz),(-sx,-sy,sz),(-sx,sy,sz),(sx,sy,sz)),(0,0,1)),
            (((-sx,-sy,sz),(-sx,-sy,-sz),(-sx,sy,-sz),(-sx,sy,sz)),(-1,0,0)),
            (((sx,-sy,-sz),(sx,-sy,sz),(sx,sy,sz),(sx,sy,-sz)),(1,0,0)),
            (((-sx,sy,-sz),(sx,sy,-sz),(sx,sy,sz),(-sx,sy,sz)),(0,1,0)),
            (((-sx,-sy,sz),(sx,-sy,sz),(sx,-sy,-sz),(-sx,-sy,-sz)),(0,-1,0)),
        ]
        for points, normal in faces:
            world=[(cx+x,cy+y,cz+z) for x,y,z in points]
            self.quad(material,bone,*world,normal)

    def ellipsoid(self, center, radii, material: int, bone: int, segments: int=10, rings: int=6) -> None:
        cx,cy,cz=center; rx,ry,rz=radii
        grid=[]
        for r in range(rings+1):
            phi=-math.pi*.5+math.pi*r/rings
            row=[]
            for s in range(segments+1):
                theta=2*math.pi*s/segments
                nx=math.cos(phi)*math.cos(theta); ny=math.sin(phi); nz=math.cos(phi)*math.sin(theta)
                row.append(((cx+rx*nx,cy+ry*ny,cz+rz*nz),(nx/rx,ny/ry,nz/rz)))
            grid.append(row)
        g=self.groups[material]
        for r in range(rings):
            for s in range(segments):
                for p in ((grid[r][s],grid[r+1][s],grid[r+1][s+1]),(grid[r][s],grid[r+1][s+1],grid[r][s+1])):
                    for (point,norm) in p:
                        mag=max(1e-8,math.sqrt(sum(v*v for v in norm))); n=tuple(v/mag for v in norm)
                        g["p"].extend(point); g["n"].extend(n); g["uv"].extend((s/segments,r/rings))
                        g["j"].extend((bone,0,0,0)); g["w"].extend((1.,0.,0.,0.)); g["idx"].append(len(g["idx"]))

    def tube(self, center_x: float, z: float, y_top: float, y_bottom: float, radius_x: float, radius_z: float, material: int, bone: int, sides: int=8, top_scale: float=.76) -> None:
        upper=[]; lower=[]
        for i in range(sides):
            a=2*math.pi*i/sides
            upper.append((center_x+math.cos(a)*radius_x*top_scale,y_top,z+math.sin(a)*radius_z*top_scale))
            lower.append((center_x+math.cos(a)*radius_x,y_bottom,z+math.sin(a)*radius_z))
        for i in range(sides):
            j=(i+1)%sides
            self.quad(material,bone,upper[i],upper[j],lower[j],lower[i])
        self.cap(material,bone,upper,(0,1,0))
        self.cap(material,bone,lower,(0,-1,0))


def build_geometry() -> Geometry:
    g=Geometry()
    # Fitted coat core: a segmented, narrow waist and a slightly broader chest.
    rings=[(.96,.22,.145,1), (1.12,.255,.16,1), (1.48,.29,.18,2), (1.70,.35,.195,3), (1.84,.30,.16,3)]
    sides=10
    ring_verts=[]
    for y,rx,rz,bone in rings:
        ring_verts.append([(math.cos(2*math.pi*i/sides)*rx,y,math.sin(2*math.pi*i/sides)*rz) for i in range(sides)])
    for r in range(len(rings)-1):
        bone=rings[r][3]
        for i in range(sides):
            j=(i+1)%sides
            g.quad(1,bone,ring_verts[r][i],ring_verts[r+1][i],ring_verts[r+1][j],ring_verts[r][j])
    g.cap(1,1,list(reversed(ring_verts[0])),(0,-1,0)); g.cap(1,3,ring_verts[-1],(0,1,0))
    # Ivory shirt inset and narrow silver piping.
    g.box((0,1.42,-.168),(.22,.52,.018),8,2)
    g.box((-.255,1.42,-.177),(.025,.56,.025),3,2)
    g.box((.255,1.42,-.177),(.025,.56,.025),3,2)
    g.box((0,1.70,-.189),(.42,.032,.027),3,3)
    # The coat's courier mark is an unfinished census line: three brass rules,
    # with one deliberate break to echo the missing household from the lore.
    # These few flat facets stay legible at the normal third-person distance.
    g.box((.015,1.555,-.218),(.018,.18,.012),11,3)
    g.box((.070,1.625,-.218),(.115,.016,.012),11,3)
    g.box((.048,1.555,-.218),(.073,.016,.012),11,3)
    g.box((.045,1.485,-.218),(.066,.016,.012),11,3)
    g.box((-.020,1.32,-.213),(.085,.025,.016),11,2)
    g.box((.020,1.19,-.199),(.078,.020,.014),11,2)
    # Two coat tails with beveled, asymmetric hems.
    for side in (-1,1):
        g.box((side*.18,.69,.13),(.29,.59,.10),1,1)
        g.box((side*.18,.395,.075),(.30,.035,.11),3,1)
        g.box((side*.28,.95,-.07),(.07,.16,.045),4,1)
    # Belt, moonstone clasp, courier satchel and buckle.
    g.box((0,.99,0),(.53,.075,.33),4,1)
    g.box((0,.99,-.18),(.12,.13,.035),3,1)
    g.ellipsoid((0,1.68,-.218),(.075,.09,.035),6,3,8,5)
    g.box((-.29,.93,.10),(.18,.23,.17),4,1)
    g.box((-.29,1.055,.10),(.19,.025,.18),3,1)
    # Limbs are distinct weighted sections to keep the PS2-era silhouette crisp.
    for side,bone_thigh,bone_calf,bone_foot,bone_arm,bone_forearm,bone_hand in [(-1,14,15,16,7,8,9),(1,17,18,19,11,12,13)]:
        x=side*.17
        g.tube(x,.005,.91,.49,.12,.125,1,bone_thigh,8,.86)
        g.tube(x,-.005,.49,.15,.095,.10,1,bone_calf,8,.82)
        g.box((x,.105,-.085),(.20,.17,.35),4,bone_foot)
        g.box((x,.18,-.235),(.205,.045,.16),3,bone_foot)
        # Arms have a soft cloth upper section, a leather glove and one light pauldron.
        g.tube(side*.365,-.005,1.72,1.31,.115,.12,2,bone_arm,8,.88)
        g.tube(side*.365,-.008,1.32,.98,.088,.095,4,bone_forearm,8,.84)
        g.ellipsoid((side*.365,.91,-.01),(.085,.105,.082),4,bone_hand,8,5)
        g.box((side*.365,.99,-.098),(.145,.026,.018),11,bone_forearm)
        if side < 0:
            g.ellipsoid((side*.37,1.68,.005),(.18,.12,.16),3,6,8,5)
    # Neck and low-poly face, with a calm blue-grey eye and sculpted ears.
    g.tube(0,0,2.00,1.82,.09,.09,0,4,8,.92)
    g.ellipsoid((0,2.145,-.006),(.235,.30,.205),0,5,12,8)
    for side in (-1,1):
        g.ellipsoid((side*.225,2.14,0),(.055,.085,.07),0,5,8,5)
        g.ellipsoid((side*.095,2.16,-.194),(.056,.035,.019),7,5,8,5)
        g.ellipsoid((side*.095,2.16,-.211),(.019,.022,.008),6,5,8,5)
        g.box((side*.095,2.212,-.20),(.11,.025,.03),3,5)
        # A restrained constellation of warm freckles makes the face less
        # mask-like without needing a high-resolution portrait texture.
        for freckle_index in range(3):
            fx = side * (0.122 + 0.032 * (freckle_index % 2))
            fy = 2.095 - 0.026 * freckle_index
            g.ellipsoid((fx,fy,-.181),(.009,.008,.006),10,5,6,4)
    g.ellipsoid((0,2.105,-.213),(.035,.065,.035),0,5,7,5)
    g.box((0,2.035,-.204),(.088,.014,.018),10,5)
    # Layered white hair: rounded crown, swept fringe, temple locks and back fall.
    g.ellipsoid((0,2.365,.018),(.245,.145,.22),9,5,10,6)
    g.ellipsoid((-.105,2.285,-.155),(.115,.205,.075),9,5,8,6)
    g.ellipsoid((.015,2.30,-.18),(.12,.18,.08),9,5,8,6)
    g.ellipsoid((.13,2.27,-.14),(.105,.16,.075),9,5,8,6)
    g.ellipsoid((-.25,2.01,.025),(.07,.24,.085),9,5,8,6)
    g.ellipsoid((.25,2.02,.035),(.07,.22,.085),9,5,8,6)
    g.ellipsoid((0,1.91,.12),(.135,.31,.10),9,5,8,6)
    # A wind-caught burgundy scarf with a separate, swinging long tail.
    g.ellipsoid((0,1.87,-.005),(.235,.085,.19),5,4,10,5)
    g.box((.12,1.70,-.235),(.14,.34,.055),5,3)
    g.box((.17,1.43,-.235),(.10,.24,.05),5,3)
    g.box((.12,1.30,-.236),(.09,.04,.05),3,3)
    # Light single-sided shoulder guard and stitched shoulder tab.
    g.ellipsoid((-.37,1.78,0),(.18,.13,.17),3,6,8,5)
    g.box((.35,1.70,.02),(.12,.24,.025),5,10)
    return g


def build_glb() -> bytes:
    geometry=build_geometry(); blob=bytearray(); views=[]; accessors=[]
    def add_accessor(data: bytes, component: int, count: int, kind: str, target: int|None=None, minimum=None, maximum=None):
        while len(blob)%4: blob.append(0)
        offset=len(blob); blob.extend(data)
        view={"buffer":0,"byteOffset":offset,"byteLength":len(data)}
        if target is not None: view["target"]=target
        views.append(view)
        acc={"bufferView":len(views)-1,"componentType":component,"count":count,"type":kind}
        if minimum is not None: acc["min"]=minimum
        if maximum is not None: acc["max"]=maximum
        accessors.append(acc); return len(accessors)-1
    primitives=[]
    for material, group in geometry.groups.items():
        if not group["idx"]: continue
        positions=group["p"]; normals=group["n"]; uvs=group["uv"]
        p_min=[min(positions[i::3]) for i in range(3)]; p_max=[max(positions[i::3]) for i in range(3)]
        pos_acc=add_accessor(struct.pack("<%sf"%len(positions),*positions),5126,len(positions)//3,"VEC3",34962,p_min,p_max)
        norm_acc=add_accessor(struct.pack("<%sf"%len(normals),*normals),5126,len(normals)//3,"VEC3",34962)
        uv_acc=add_accessor(struct.pack("<%sf"%len(uvs),*uvs),5126,len(uvs)//2,"VEC2",34962)
        joints=group["j"]
        joint_acc=add_accessor(struct.pack("<%sH"%len(joints),*joints),5123,len(joints)//4,"VEC4",34962)
        weights=group["w"]
        weight_acc=add_accessor(struct.pack("<%sf"%len(weights),*weights),5126,len(weights)//4,"VEC4",34962)
        indices=group["idx"]
        index_acc=add_accessor(struct.pack("<%sH"%len(indices),*indices),5123,len(indices),"SCALAR",34963,[min(indices)],[max(indices)])
        primitives.append({"attributes":{"POSITION":pos_acc,"NORMAL":norm_acc,"TEXCOORD_0":uv_acc,"JOINTS_0":joint_acc,"WEIGHTS_0":weight_acc},"indices":index_acc,"material":material,"mode":4})
    nodes=[{"name":"Kael_Whitewake","children":[1,2]}, {"name":"Kael_SkinnedMesh","mesh":0,"skin":0}, {"name":"Kael_Rig","children":[3]}]
    for idx,(name,parent,pos) in enumerate(BONES):
        node={"name":name,"translation":list(pos)}
        children=[i+3 for i,(_,par,_) in enumerate(BONES) if par==idx]
        if children: node["children"]=children
        nodes.append(node)
    inverse=[]
    for x,y,z in GLOBAL_BONES:
        inverse.extend((1.,0.,0.,0.,0.,1.,0.,0.,0.,0.,1.,0.,-x,-y,-z,1.))
    ibm_acc=add_accessor(struct.pack("<%sf"%len(inverse),*inverse),5126,len(BONES),"MAT4")
    animations=[]
    bone_index={name:i+3 for i,(name,_,_) in enumerate(BONES)}
    def qx(angle): return (math.sin(angle*.5),0.,0.,math.cos(angle*.5))
    def qz(angle): return (0.,0.,math.sin(angle*.5),math.cos(angle*.5))
    def animation(name, length, tracks):
        times=[0.,length*.25,length*.5,length*.75,length]
        input_acc=add_accessor(struct.pack("<5f",*times),5126,5,"SCALAR",None,[0.],[length])
        samplers=[]; channels=[]
        for bone, axis, values in tracks:
            quats=[qx(v) if axis=="x" else qz(v) for v in values]
            output_acc=add_accessor(struct.pack("<20f",*(x for quat in quats for x in quat)),5126,5,"VEC4")
            samplers.append({"input":input_acc,"output":output_acc,"interpolation":"LINEAR"})
            channels.append({"sampler":len(samplers)-1,"target":{"node":bone_index[bone],"path":"rotation"}})
        animations.append({"name":name,"samplers":samplers,"channels":channels})
    animation("idle",2.0,[("Spine","x",[0,.012,0,-.012,0]),("Head","z",[0,.008,0,-.008,0])])
    animation("walk",.78,[("Thigh_L","x",[-.42,0,.42,0,-.42]),("Thigh_R","x",[.42,0,-.42,0,.42]),("UpperArm_L","x",[.22,0,-.22,0,.22]),("UpperArm_R","x",[-.22,0,.22,0,-.22]),("Spine","z",[-.025,0,.025,0,-.025])])
    animation("run",.55,[("Thigh_L","x",[-.68,0,.68,0,-.68]),("Thigh_R","x",[.68,0,-.68,0,.68]),("UpperArm_L","x",[.35,0,-.35,0,.35]),("UpperArm_R","x",[-.35,0,.35,0,-.35]),("Spine","x",[-.09,-.08,-.09,-.08,-.09])])
    animation("jump",.72,[("Spine","x",[0,-.10,-.16,-.06,0]),("Thigh_L","x",[0,.32,.25,.10,0]),("Thigh_R","x",[0,-.28,-.22,-.08,0]),("UpperArm_L","x",[0,-.38,-.42,-.18,0]),("UpperArm_R","x",[0,-.38,-.42,-.18,0])])
    animation("climb",.82,[("Spine","x",[-.12,-.16,-.12,-.08,-.12]),("UpperArm_L","x",[-.48,-.92,-1.08,-.78,-.48]),("UpperArm_R","x",[-1.02,-.78,-.48,-.92,-1.02]),("Forearm_L","x",[-.36,-.48,-.34,-.42,-.36]),("Forearm_R","x",[-.34,-.42,-.36,-.48,-.34]),("Thigh_L","x",[.18,-.20,-.22,.12,.18]),("Thigh_R","x",[-.18,.12,.18,-.20,-.18])])
    animation("attack",.48,[("UpperArm_R","x",[0,-.55,-1.18,-.35,0]),("Spine","z",[0,-.08,-.17,-.06,0]),("Forearm_R","x",[0,-.18,-.22,-.08,0])])
    animation("heavy_attack",.78,[("UpperArm_R","x",[.48,.05,-1.35,-.72,0]),("Spine","z",[.06,-.12,-.27,-.10,0]),("Thigh_L","x",[0,-.1,-.18,-.06,0])])
    animation("block",.5,[("UpperArm_R","x",[-.95,-.95,-.95,-.95,-.95]),("UpperArm_L","x",[-.74,-.74,-.74,-.74,-.74]),("Spine","x",[0,-.035,-.04,-.025,0])])
    animation("dodge",.42,[("Spine","z",[0,.30,.12,-.12,0]),("Thigh_L","x",[0,.32,.22,-.1,0]),("Thigh_R","x",[0,-.28,-.18,.1,0])])
    animation("hit",.38,[("Spine","z",[0,.22,.08,0,0]),("Head","x",[0,.12,.04,0,0]),("UpperArm_L","x",[0,-.42,-.16,0,0])])
    animation("stagger",.58,[("Spine","z",[0,.18,.11,.05,0]),("Head","x",[0,.15,.08,0,0]),("Thigh_L","x",[0,.12,.08,0,0])])
    animation("cast",.62,[("UpperArm_R","x",[0,-.52,-.88,-.62,0]),("Hand_R","z",[0,.18,.32,.18,0]),("Spine","x",[0,-.04,-.08,-.04,0])])
    animation("death",1.0,[("Spine","z",[0,.18,.64,1.08,1.25]),("Thigh_L","x",[0,.18,.36,.42,.42]),("Thigh_R","x",[0,-.14,-.26,-.32,-.32]),("UpperArm_L","z",[0,.2,.55,.72,.72]),("UpperArm_R","z",[0,-.2,-.52,-.68,-.68])])
    gltf={"asset":{"version":"2.0","generator":"The Ashen Crown original character tool"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":nodes,"meshes":[{"name":"Kael_Whitewake_Mesh","primitives":primitives}],"materials":MATERIALS,"skins":[{"name":"Kael_Skin","inverseBindMatrices":ibm_acc,"skeleton":2,"joints":[i+3 for i in range(len(BONES))]}],"animations":animations,"buffers":[{"byteLength":len(blob)}],"bufferViews":views,"accessors":accessors}
    json_bytes=json.dumps(gltf,separators=(",",":"),ensure_ascii=False).encode("utf-8")
    json_bytes += b" " * ((4-len(json_bytes)%4)%4)
    binary=bytes(blob)+b"\0"*((4-len(blob)%4)%4)
    total=12+8+len(json_bytes)+8+len(binary)
    return struct.pack("<4sII",b"glTF",2,total)+struct.pack("<I4s",len(json_bytes),b"JSON")+json_bytes+struct.pack("<I4s",len(binary),b"BIN\0")+binary


def main() -> None:
    OUT.parent.mkdir(parents=True,exist_ok=True)
    OUT.write_bytes(build_glb())
    print("Wrote %s (%s bytes)" % (OUT,OUT.stat().st_size))


if __name__ == "__main__":
    main()
