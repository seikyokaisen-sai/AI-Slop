# Prince Vaelor Character Asset — v130

`characters/prince_vaelor.glb` is an original human antagonist model for the Ashen Crown. Its design keeps him recognizably human and courtly: a lean frame, long swept ash-white hair, a narrow broken winter diadem, asymmetrical winter plate over dark blue woven regalia, a split back mantle and a visible, cold-lit staff called the Winter Ledger. A fine facial scar and one amber eye against one cold-blue eye give him a distinct face. The staff and its crescent/shard head are skinned to his right hand in the same model.

| Asset detail | Value |
| --- | --- |
| GLB | 953,516 bytes (under 1 MB) |
| Rig | 25 named bones: torso, head/hair, arms/hands, legs/feet, cape and coat tails |
| Mesh | 15,696 generated vertices across 12 PBR material surfaces |
| Texture | Embedded deterministic 128×128 winter-damask PNG, plus material color/metallic/roughness and restrained shard emission |
| Clips | `idle` (3.0 s), `walk` (1.05 s), `attack` (1.20 s), `gesture` (2.30 s) |
| Runtime dependencies | None beyond Godot's GLTF importer |

The source model generator is `tools/make_vaelor_model.py`. It uses the project's compact GLB skin encoder and creates all geometry, coat pixels, PBR surfaces, rig channels and clips locally. `tools/blender_generate_vaelor.py` uses that exact geometry/rig/animation specification to create an editable native Blender scene with a skinned mesh, packed texture, named actions and sequential NLA strips; it can also export a GLB. Blender is not installed in this environment, so the native Blender script was syntax-checked but not executed. The separate in-game GLB was generated and imported directly.

## Validation

- Generator completed and produced the 953,516-byte model.
- Python syntax compilation passed for both generator scripts.
- Godot 4.8 editor import completed.
- A temporary Godot runtime check instantiated the GLB and confirmed 25 bones, 12 material surfaces, a loaded coat texture, and all four named clips. The temporary check script was removed.
- A local preview was visually inspected for human proportions, white-haired/cold-regalia silhouette, face details and hand-held staff. It is deliberately a compact stylized game model; in-engine camera distance, brightness and animation timing still need to be checked after gameplay integration.

This asset has not yet been assigned to Vaelor's encounter, cinematic, or dialogue actor. Gameplay integration should preserve the correct scale beside Kael, play `gesture` during the winter offer, `attack` during combat, and ensure the staff's hand attachment and motion remain aligned with collision/weapon effects.
