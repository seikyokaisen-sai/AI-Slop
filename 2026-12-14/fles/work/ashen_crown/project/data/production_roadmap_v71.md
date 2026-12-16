# Production roadmap — v71

## Completed in v71
- Full named 20-bone humanoid hierarchy on player and generated NPC models.
- Modular arm and leg assemblies attached through BoneAttachment3D.
- Existing low-poly pivot animations and hand-held occupation props preserved.

## Next: v72 character production
1. Validate all skeleton attachments and animation paths in Godot 4.3.
2. Extend the modular rig to elbow, wrist, knee and ankle articulation where the existing mesh construction supports it.
3. Add distinct enemy/boss proportions and equipment silhouettes.
4. Prepare a skinned GLB hero-model pipeline with Blender export conventions, material slots, skeleton naming and animation retargeting.
5. Keep modular background NPCs for performance; reserve higher-detail skinned models for Kael, companions and major story characters.

## Following milestones
- World density and settlement art pass.
- Enemy combat telegraphs, locomotion and boss animation.
- Biome-specific architecture, vegetation, props, lighting and sound.
- Full Godot regression, performance and release-candidate gates.

## Quality gate
Do not call the game production-ready until it opens and plays in Godot 4.3, imported assets resolve, save/load works, collisions and animations are visually checked, and representative areas from all eight regions have been traversed.
