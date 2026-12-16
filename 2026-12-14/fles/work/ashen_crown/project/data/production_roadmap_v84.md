# The Ashen Crown — Production Roadmap v84

## v84 — Visual quality and architectural language

### Implemented in source
- Reusable settlement architecture finish pass applied to starter-village and frontier-town houses.
- Roof silhouette detailing: exposed rafters, eaves, ridge caps.
- Facade depth: stone corner quoins, lintels, thresholds, window glazing and cross-rails.
- Existing shared texture pipeline reused for timber and stone.
- Added geometry is static and non-colliding; interiors and navigation remain unchanged.

### Acceptance still pending
- Import and inspect every settlement in Godot 4.3 at the actual gameplay camera distance.
- Check facade alignment on all house size variants and rotations.
- Confirm the warm glazing reads subtly at daytime and clearly at dusk without looking emissive/plastic.
- Measure draw-call and frame-time impact on the Compatibility renderer.
- Review the full scene for remaining placeholder-looking models.

## Next production priorities

### v85 — Hero character art production
- Rebuild Kael as a coherent hero asset: distinctive uncovered face, layered white hair, scarf, tailored coat, believable hands, boots, weapon grip and material separation.
- Preserve named rig pivots and existing gameplay animation contracts.
- Replace primitive-looking pieces only after checking silhouette and animation deformation in-engine.

### v86 — NPC, creature and boss art production
- Distinct faction silhouettes, clothing sets, facial variation and props.
- Creature-family silhouettes and rig-specific locomotion, attack, hit and death animations.
- Seven regional guardians and Vaelor receive bespoke visual identities and arena presentation.

### v87 — World navigation and environmental production
- Authored navigation regions and links for roads, bridges, settlements, interiors and dungeons.
- Improve environmental storytelling, modular architecture kits, region-specific material palettes and landmark readability.

### v88 — Integration and QA
- Connect progression systems and verify save/load compatibility.
- Godot 4.3 parser/import/runtime tests, collision and traversal regression, performance profiling, controller/accessibility and release-candidate checks.

Milestones are not considered complete until their in-engine acceptance checks pass.
