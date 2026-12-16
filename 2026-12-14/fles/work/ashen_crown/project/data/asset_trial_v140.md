# Kenney harbor-prop trial — v140

## Decision

An isolated scene was added at `scenes/asset_trials/kenney_valdris_dock_trial.tscn`. It stages a small Westreach dock-side cluster for scale, palette, and layout review. It is **not used by the main world** and does not replace authored buildings, landmarks, or characters. Keep it isolated until a normal-camera visual review accepts the silhouettes and contact with terrain.

The source kit's complete castle-and-town assemblies look too modular when composed as finished city blocks. The trial uses only secondary harbor/storage/traversal props and darkens their original textures with Ashen Crown tints. The kit's source PNG textures are preserved and remain small; tint multipliers are applied in the preview scene, not baked into the licensed source files.

## Provenance

- Creator/source: [Kenney Retro Fantasy Kit](https://kenney.nl/assets/retro-fantasy-kit), version 2.0.
- License: included `License.txt`, Creative Commons Zero (CC0 1.0). The exact source license is preserved beside the selected runtime meshes at `world_assets/kenney_retro_trial/License.txt`.
- Project assets: eight selected GLBs (about 159 KiB combined), five required PNG maps (about 22 KiB), and one license file. One dock-side model is instanced twice in the scene, for nine visible prop instances.
- No geometry was modified. The scene applies per-instance material multipliers and roughness floors while retaining the source textures. No collisions or gameplay interaction have been assigned.

| GLB | Unscaled AABB in Godot | SHA-256 |
| --- | --- | --- |
| `barrels.glb` | 0.592 × 0.492 × 0.300 | `C5E86E2415BF194F011E9CA85875DCA7869D163CCA1B93780BBB0AAAEFAC0660` |
| `detail-crate-ropes.glb` | 0.300 × 0.300 × 0.300 | `88408437F365A77E9A3DCD287893F2EBD16D1A5719FBF4309F9B6F53FBC8E31F` |
| `dock-corner.glb` | 1.100 × 0.500 × 1.100 | `37B8BB82051194606B5CA5D827BFF89EC007875A43A260DFC02A0871AEEDA8FF` |
| `dock-side.glb` | 1.000 × 0.500 × 1.100 | `BAF9A847F8CF539CC2E37F756FCB5F0FE4E025E0C07BA132FF1ACE112614A8AE` |
| `ladder.glb` | 0.300 × 1.000 × 0.050 | `0E3C2F0083EDF66D7A56F61FE2F2F8538BC37223E51028B9E27EBE616BAC9E79` |
| `pulley-crate.glb` | 0.367 × 1.000 × 0.734 | `63A6F00BF6EBD39A70B1E79BDFEBDB4A1849D87826A4F0F516B9A55063B92870` |
| `pulley.glb` | 0.100 × 1.000 × 0.600 | `FCAC7EC8DB844C666DE8D31C420AD5710B29536A6B0B620F318FAB514A173708` |
| `stairs-wood.glb` | 0.500 × 1.000 × 1.000 | `F72D2BD76D2CB5431B97D3D1BBFBD547798685FEB24A34F336EF57B0A8BCDB01` |

## Checks

- Godot 4.8 imported all eight GLBs and all five referenced textures without missing-dependency warnings after staging the required PNG maps.
- A Godot headless scene probe instantiated the preview scene, confirmed its region sign and all nine prop instances, and passed.
- A second headless inspection passed on each model and measured each AABB listed above. Most pieces are roughly one Godot unit high, so the preview scales the modular scenery by 2.0 where appropriate; the pulley-crate uses 1.6.
- This is import/scale verification, not a visual approval. Review the scene from its included camera beside the player model before deciding whether to add any pieces to the runtime world. Add simple collision proxies only when a specific location uses them.
