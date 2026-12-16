# The Ashen Crown — v52 Town Life & Legacy Rig Pass

## Implemented
- Replaced the handful of special-case daily NPC movement branches with a shared schedule planner for sleep, breakfast, work, supper, leisure, and home hours.
- Added occupation metadata for named residents and schedule-state metadata for inspection and future dialogue/service hooks.
- Added persistent NPC disposition and routine-state dictionaries, with backward-compatible defaults for existing saves. Repeated conversations gradually move residents from neutral to familiar to friendly, and those dispositions survive loading.
- Added simple idle, walk, and run AnimationPlayer clips to the segmented low-poly character rigs. The clips animate the existing limb pivots and are intentionally lightweight and old-console in style.
- Added the same clip set to Kael's model while leaving his existing combat/locomotion controller in charge, avoiding conflicting animation playback.
- Advanced save metadata to v16 and corrected the load guard so v16 saves are accepted. v15 and older saves retain default values for the new social fields.

## Rigging scope (important)
- This is a rigid-pivot / segmented mesh rig suitable for a restrained PS2-era visual target. Limbs, arms, and legs are separate mesh groups attached to articulated pivots.
- It is not a weighted deforming Skeleton3D character, motion-captured animation set, facial rig, or modern retargetable production rig. Those are deliberately out of scope for the requested GTA: San Andreas / older-game level of detail.

## Validation and limitations
- Static source checks cover save-version consistency, function declarations, animation clip construction, and referenced resource paths.
- Godot is not installed in this environment, so engine import, GDScript parsing, animation playback, physics, and a full playthrough remain unverified.
