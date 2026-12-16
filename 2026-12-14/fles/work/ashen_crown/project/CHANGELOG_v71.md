# The Ashen Crown — v71

## Full humanoid skeletal hierarchy
- Added a 20-bone Skeleton3D hierarchy for Kael and generated NPCs.
- Added BoneAttachment3D bindings for arm and leg assemblies and torso, neck and head geometry while preserving the existing authored low-poly geometry and occupation props.
- Updated AnimationPlayer track paths and recursive rig lookups to work with the new attachment structure.
- Corrected player foot-lift offsets for the new bone-relative pivot origin.
- No save schema changes or new external dependencies.

## Scope note
This is a modular rigid-segment skeletal rig: each limb assembly is attached to a named bone. It is not yet a deforming, skin-weighted character mesh. Imported GLB/Blender hero models, skin weights, facial rigs and authored motion-capture-quality clips remain future production work.

## Validation
Static source checks and archive integrity checks are performed during packaging. Godot 4.3 is not installed in the packaging environment; parser, import, animation, visual and gameplay validation must be run in Godot.
