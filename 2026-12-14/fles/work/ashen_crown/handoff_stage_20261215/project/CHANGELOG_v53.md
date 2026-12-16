# The Ashen Crown — v53 Retro World & Character Motion Pass

## Direction
This pass deliberately targets an early-2000s third-person action RPG: compact readable silhouettes, quick responsive controls, simple articulated limbs, matte materials, strong terrain landmarks, and animation with clear poses. It does not pursue photorealism, modern motion capture, cloth simulation, or high-detail deformation.

## Implemented
- Refined the procedural island terrain grid to a consistent 256 × 192 sampling layout, removing redundant grid assignments and slightly improving terrain silhouette continuity.
- Retuned the ground material toward a muted matte earth palette suitable for the established ash-and-moss art direction.
- Improved player ground handling with grounded CharacterBody3D mode, longer floor snapping, constant-speed slope movement, and a defined slide budget.
- Adjusted player acceleration and deceleration for quick, readable early-2000s action-RPG handling, while reducing air-control strength.
- Expanded player locomotion posing with speed-scaled stride, sprint emphasis, airborne leg/arm poses, and subtle body lean.
- Improved NPC terrain following and facing interpolation to reduce abrupt vertical changes and robotic turning.
- NPCs now use the existing run clip while fleeing, with a faster animation playback rate; ordinary travel remains walk and stationary NPCs idle.
- Footstep cadence now responds to walking, jogging, and sprinting speed.

## Rigging status
- Reuses the existing segmented low-poly character models and named shoulder/hip pivots.
- Kael retains dedicated action posing for attacks, guard, casting, dodge, and hit reactions.
- NPCs use shared idle/walk/run AnimationPlayer clips; fleeing now selects run.
- This remains a deliberately simple rigid-pivot rig in the style of older console games. It is not a weighted Skeleton3D rig, and no new detailed mesh or mocap dependency was introduced.

## Not yet completed
- Full terrain collision and traversal QA in the Godot editor.
- Dedicated climb, ledge, ladder, swimming, and slope-specific movement sets.
- Expanded campaign/cutscene content from the v52 roadmap.
- Final art pass for all region-specific modular architecture and props.

## Validation
- Static checks verify duplicate function declarations, project resource paths, and key movement/rigging hooks.
- Godot is not installed in this environment; GDScript parser/import, physics, animation playback, and actual playtesting remain unverified.
