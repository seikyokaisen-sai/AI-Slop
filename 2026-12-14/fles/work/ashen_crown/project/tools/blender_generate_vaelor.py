"""Build an inspectable Prince Vaelor rig in Blender from the shared asset spec.

Run with Blender's bundled Python:
  blender --background --python tools/blender_generate_vaelor.py

The in-game GLB is also generated directly by tools/make_vaelor_model.py, so the
asset can be built and validated without Blender. This script gives artists a
native Blender scene with the same geometry groups, skin weights, texture, rig,
and keyed actions for further art direction.
"""
from __future__ import annotations

import math
import os
import sys
import tempfile
from pathlib import Path

import bpy
from mathutils import Quaternion, Vector

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(Path(__file__).resolve().parent))
import make_vaelor_model as spec

EXPORT_GLB = True
SAVE_BLEND = True


def to_blender(point):
    x, y, z = point
    return (x, -z, y)


def make_materials(material_data, texture_bytes):
    materials = []
    for index, entry in enumerate(material_data):
        material = bpy.data.materials.new(entry["name"])
        material.diffuse_color = tuple(entry["pbrMetallicRoughness"]["baseColorFactor"])
        material.use_nodes = True
        principled = material.node_tree.nodes.get("Principled BSDF")
        pbr = entry["pbrMetallicRoughness"]
        principled.inputs["Metallic"].default_value = pbr.get("metallicFactor", 0.0)
        principled.inputs["Roughness"].default_value = pbr.get("roughnessFactor", 0.8)
        if "emissiveFactor" in entry:
            principled.inputs["Emission Color"].default_value = (*entry["emissiveFactor"], 1.0)
            principled.inputs["Emission Strength"].default_value = 0.45
        if index == 0:
            handle, temp_path = tempfile.mkstemp(suffix="_vaelor_damask.png")
            os.close(handle)
            Path(temp_path).write_bytes(texture_bytes)
            image = bpy.data.images.load(temp_path, check_existing=False)
            image.name = "Vaelor winter damask · original procedural texture"
            image.pack()
            tex = material.node_tree.nodes.new("ShaderNodeTexImage")
            tex.image = image
            material.node_tree.links.new(tex.outputs["Color"], principled.inputs["Base Color"])
            Path(temp_path).unlink(missing_ok=True)
        materials.append(material)
    return materials


def build_armature(bones):
    data = bpy.data.armatures.new("Prince Vaelor · rig")
    armature = bpy.data.objects.new("Prince Vaelor · 25 bone rig", data)
    bpy.context.collection.objects.link(armature)
    bpy.context.view_layer.objects.active = armature
    armature.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    global_positions = []
    for name, parent_index, local_position in bones:
        if parent_index < 0:
            global_positions.append(local_position)
        else:
            parent_position = global_positions[parent_index]
            global_positions.append(tuple(parent_position[i] + local_position[i] for i in range(3)))
    edit_bones = []
    for index, (name, parent_index, _local) in enumerate(bones):
        bone = data.edit_bones.new(name)
        head = Vector(to_blender(global_positions[index]))
        bone.head = head
        # Short readable bone stubs; follow the first child for the main limb chain.
        child_index = next((i for i, (_n, parent, _p) in enumerate(bones) if parent == index), None)
        if child_index is not None:
            tail = Vector(to_blender(global_positions[child_index]))
            if (tail - head).length < 0.045:
                tail = head + Vector((0, 0, 0.07))
        else:
            tail = head + Vector((0, 0, 0.08))
        bone.tail = tail
        if parent_index >= 0:
            bone.parent = edit_bones[parent_index]
            bone.use_connect = False
        edit_bones.append(bone)
    bpy.ops.object.mode_set(mode="OBJECT")
    armature.show_in_front = True
    armature.display_type = "WIRE"
    return armature


def build_skinned_mesh(geo, bones, materials, armature):
    vertices, faces, uv_by_loop, polygon_mats, vertex_bones = [], [], [], [], []
    for material_index, group in geo.groups.items():
        if not group["idx"]:
            continue
        base = len(vertices)
        point_count = len(group["p"]) // 3
        for i in range(point_count):
            vertices.append(to_blender(group["p"][3*i:3*i+3]))
            vertex_bones.append(int(group["j"][4*i]))
        uv = group["uv"]
        indices = group["idx"]
        for i in range(0, len(indices), 3):
            tri = tuple(base + int(indices[i+j]) for j in range(3))
            faces.append(tri)
            uv_by_loop.append([tuple(uv[2*(indices[i+j]):2*(indices[i+j])+2]) for j in range(3)])
            polygon_mats.append(material_index)
    mesh = bpy.data.meshes.new("Vaelor winter regalia · faceted skinned mesh")
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    for material in materials:
        mesh.materials.append(material)
    uv_layer = mesh.uv_layers.new(name="Winter damask and armor")
    for polygon_index, polygon in enumerate(mesh.polygons):
        polygon.material_index = polygon_mats[polygon_index]
        for loop_index, uv in zip(polygon.loop_indices, uv_by_loop[polygon_index]):
            uv_layer.data[loop_index].uv = uv
    obj = bpy.data.objects.new("Prince Vaelor · winter court regalia", mesh)
    bpy.context.collection.objects.link(obj)
    groups = [obj.vertex_groups.new(name=bone[0]) for bone in bones]
    for index, bone_index in enumerate(vertex_bones):
        groups[bone_index].add([index], 1.0, "REPLACE")
    obj.parent = armature
    modifier = obj.modifiers.new("Vaelor skin", "ARMATURE")
    modifier.object = armature
    obj.parent_type = "OBJECT"
    return obj


def quaternion_for(axis, angle):
    gltf_rotation = Quaternion(Vector((1,0,0)) if axis == "x" else (Vector((0,1,0)) if axis == "y" else Vector((0,0,1))), angle)
    basis = Quaternion(Vector((1,0,0)), math.radians(90.0))
    return basis @ gltf_rotation @ basis.inverted()


def build_actions(armature, animation_specs):
    scene = bpy.context.scene
    scene.render.fps = 30
    armature.animation_data_create()
    track = armature.animation_data.nla_tracks.new()
    track.name = "Vaelor | four authored motions"
    frame_cursor = 1
    for clip_name, duration, tracks in animation_specs:
        action = bpy.data.actions.new("Vaelor | " + clip_name.title())
        armature.animation_data.action = action
        for bone_name, axis, values in tracks:
            pose_bone = armature.pose.bones.get(bone_name)
            if pose_bone is None:
                continue
            pose_bone.rotation_mode = "QUATERNION"
            for sample_index, angle in enumerate(values):
                frame = 1 + round((duration * sample_index / (len(values)-1)) * scene.render.fps)
                pose_bone.rotation_quaternion = quaternion_for(axis, angle)
                pose_bone.keyframe_insert(data_path="rotation_quaternion", frame=frame, group=bone_name)
        if action.fcurves:
            for curve in action.fcurves:
                for key in curve.keyframe_points:
                    key.interpolation = "BEZIER" if clip_name in ["idle", "gesture"] else "LINEAR"
        start, end = 1, 1 + round(duration * scene.render.fps)
        action.use_fake_user = True
        # Store clips sequentially on one NLA track: the scene can be previewed
        # normally, while glTF export sees one independent named strip per move.
        strip = track.strips.new(clip_name, frame_cursor, action)
        strip.action_frame_start = start
        strip.action_frame_end = end
        frame_cursor += end - start + 2
    armature.animation_data.action = None
    scene.frame_start = 1
    scene.frame_end = frame_cursor


def main():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for collection in (bpy.data.meshes, bpy.data.armatures, bpy.data.materials, bpy.data.actions):
        for item in list(collection):
            collection.remove(item)
    materials_data, bones, geo, animation_specs, texture_bytes = spec.build_asset()
    materials = make_materials(materials_data, texture_bytes)
    armature = build_armature(bones)
    mesh = build_skinned_mesh(geo, bones, materials, armature)
    build_actions(armature, animation_specs)
    bpy.ops.object.select_all(action="DESELECT")
    armature.select_set(True)
    mesh.select_set(True)
    bpy.context.view_layer.objects.active = armature
    if SAVE_BLEND:
        blend_path = ROOT / "characters" / "prince_vaelor_source.blend"
        bpy.ops.wm.save_as_mainfile(filepath=str(blend_path))
        print("Saved Blender source:", blend_path)
    if EXPORT_GLB:
        glb_path = ROOT / "characters" / "prince_vaelor_blender_export.glb"
        bpy.ops.export_scene.gltf(filepath=str(glb_path), export_format="GLB", export_animations=True,
                                  export_skins=True, export_materials="EXPORT", export_nla_strips=True,
                                  export_apply=True)
        print("Exported Blender GLB:", glb_path)


if __name__ == "__main__":
    main()
