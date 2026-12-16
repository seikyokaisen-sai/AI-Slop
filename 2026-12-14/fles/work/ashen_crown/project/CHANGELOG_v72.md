# The Ashen Crown — v72

## Bestiary silhouettes and articulated character rigs
- Extended the 20-bone modular humanoid rig with independent forearm, hand, calf and foot BoneAttachment3D bindings.
- Moved occupation props onto the hand attachment so tools remain aligned with the grip while lower-arm poses animate.
- Added low-poly visual archetypes for the Hollowborn, Ashbound Stalker, Wailer, dungeon Seal Sentinels and all seven regional guardians.
- Added a rig-ready visual design for Prince Vaelor, the established campaign antagonist, without claiming his later campaign chapter is implemented.
- Added hostile attack wind-up elbow/hand poses and boss-specific idle weight.
- Preserved existing quest flags, save format, combat values, legacy animation clips and the early-2000s low-poly art direction.

## Scope and validation
- All generated actors continue to use the 20-bone Skeleton3D hierarchy. Meshes are independently attached rigid segments, not yet skin-weighted deforming meshes.
- Static source checks and ZIP integrity checks are performed during packaging. Godot 4.3 is not installed in the packaging environment; import, parser, rig transform, animation, visual and gameplay validation remain pending in Godot.
