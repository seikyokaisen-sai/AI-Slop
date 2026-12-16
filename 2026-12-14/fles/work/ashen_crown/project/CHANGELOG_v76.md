# The Ashen Crown — v76

## Rig integration and weapon attachment repair

- Verified the shared `_make_character_model()` pipeline invokes `_build_skeletal_character_rig()` for Kael and NPCs, including hostile NPCs.
- Verified the rig contains 20 named bones and modular `BoneAttachment3D` groups for torso, head, upper limbs, forearms, hands, thighs, calves and feet.
- Fixed a stale player weapon mount path in `scripts/player.gd`. The former `KaelModel/ArmRight` path no longer existed after rig construction reparented the arm under `RigSkeleton`, causing the sword to fall back to the player root. The sword now mounts to `RigSkeleton/Attach_HandRight/HandPivot_Right`, with a safe fallback.
- Preserved the low-poly rigid-segment visual style and existing combat animation behavior.

## Important limitation

The current rig is a 20-bone modular rigid-segment rig, not a skin-weighted deforming mesh. Runtime visual confirmation, animation retargeting and imported GLB skinned character work remain future production tasks.
