# The Ashen Crown v25 — The Forest Keeps Names

## Static error-risk audit
- Kept `_box()` explicitly typed as `MeshInstance3D` and made `_build_town_house()` explicitly return `Node3D`.
- Added explicit `Dictionary` types to physics ray-query results in world and player scripts.
- Added explicit `void` return types to world-construction helpers that do not return values.
- Removed a duplicate `return house` statement found during source review.
- Checked all `res://` paths referenced by GDScript against files in the project; no missing referenced paths were found.

## World density
- Added two hostile forest encounters: an Ashbound Stalker and a Wailer.
- Added a one-time Rootbound Shrine blessing with a small restorative reward.
- Added an unmarked grave and a watchpost signal-rope lore discovery.
- Retained the existing Blackpine tracker, brother, memory shard, camp, boundary stone and cache.
- Kept new content built from primitive meshes and existing interaction systems to limit rendering cost.

## Validation
- ZIP integrity and referenced-resource path checks are performed for this package.
- Godot is not installed in the build environment, so this is not a substitute for opening the project in Godot and running its parser/runtime.
