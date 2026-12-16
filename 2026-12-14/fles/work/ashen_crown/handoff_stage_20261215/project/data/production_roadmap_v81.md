# The Ashen Crown — Production Roadmap v81

## Milestone v81 — Creature identity and readable combat

### Implemented in this source pass
- Hostile actors now receive an explicit creature profile instead of all being treated as generic humanoids.
- Initial profile families: quadruped, wraith, armored brute, aquatic (quadruped-derived prototype), and hostile humanoid.
- Distinct low-poly silhouettes are assembled for non-humanoid profiles: elongated bodies and four legs for quadrupeds, floating core/mask/veil/wings for wraiths, and broad armored mass/pauldrons for brutes.
- Humanoid head/torso/limb meshes are hidden on these prototype creature silhouettes to avoid visibly stacking a human body inside them.
- Procedural secondary motion gives quadrupeds a body gait, leg cycles, head dip and tail sway; wraiths hover and flex their wings; brutes have heavy chest/idle motion.
- AI chase speeds and attack reach/wind-up are profile-aware. Quadrupeds close distance faster; brutes move more slowly and commit to heavier attacks; wraiths threaten from farther away.
- Existing action animation locks, boss phase multipliers, frost slow, and player damage flow are retained.

### Known limitations / not yet complete
- These are procedural blockout creatures, not final authored art. Their meshes still need bespoke proportions, materials, UV textures, facial detail, sound, and proper skin-weighted or authored rigs.
- Aquatic is currently a profile branch of the quadruped prototype, not a complete swimming locomotion system.
- Burrowing, climbing, flying navigation, pack tactics, prey/predator ecology, ranged spells, unique drops, and species-specific death sequences remain planned.
- No Godot executable is available in this environment, so the project cannot be launched for parser, import, physics, or visual verification here.

## Next milestones
- v82: replace prototype silhouettes with authored modular low-poly creatures and improve Kael's face, hair, cloth, armor and equipment silhouettes.
- v83: audit terrain mesh/collision, navigation, slopes, bridges, roads, biome transitions, and interior traversal in-engine.
- v84: complete NPC schedules, role interactions, settlement services, guards, patrols, and local events.
- v85: connect combat, magic, progression, crafting, faction reputation, companion systems, and campaign quest flags.
- v86: grow the bestiary toward 50+ genuinely distinct enemy types, with wildlife and regional ecology; finish the eight-region content plan and dungeon roster.
- v87: audio, accessibility, controller support, performance profiling, save/load regression, and release-candidate QA.

## Acceptance criteria for v81
- Each hostile profile can be identified by silhouette at gameplay camera distance.
- Movement cadence and approach speed communicate creature weight and intent.
- Attack wind-ups are readable and allow player response.
- Existing resident humanoids and quest actors retain their current rig and schedule behaviour.
- No claims of engine verification are made until the project has been run in Godot 4.3.
