# The Ashen Crown — v50 Protagonist & Combat Pass

## Implemented
- Established Kael's signature appearance: youthful slender male silhouette, pale skin, silver-white layered hair, long side locks, a tapered rear fall, pale brows, cool blue eyes, dark tailored coat, silver trim, and moonstone clasp.
- Removed Kael's generic hood treatment and gave him a distinct readable head silhouette.
- Added secondary motion to the protagonist's long hair pieces and slightly narrowed the player model silhouette for a more agile read.
- Added stamina costs to light sword attacks and preserved the existing three-step combo cadence.
- Added a heavier sword attack (F) with a slower swing, stronger damage, larger knockback and distinct upper-body animation.
- Added frontal guard (hold R), reduced guard movement speed, guard stamina drain, and damage mitigation.
- Added a short perfect-parry window on guard press. Successful parries negate the hit, stagger the attacker, restore stamina, and play a new authored metallic parry SFX.
- Corrected stamina recovery so it does not replenish while guard is held.
- Added held guard and heavy-attack pose support to the procedural player animation layer.

## Controls
- Left mouse: light attack / combo
- F: heavy attack
- Hold R: guard
- Tap R just before an incoming strike: perfect parry

## Scope and limitations
- The protagonist is still built from a procedural low-poly mesh-part hierarchy. This pass improves authored identity and silhouette but does not claim a weighted Skeleton3D rig, facial blendshapes, or a full mocap-quality animation library.
- Combat hit detection and enemy AI remain based on the existing prototype systems; this update adds meaningful player defense and attack commitment without claiming a full soulslike combat rewrite.
- Godot runtime/editor validation is not available in this build environment. Import, GDScript parsing, input mapping, and gameplay regression testing must be completed in Godot 4.3+.
