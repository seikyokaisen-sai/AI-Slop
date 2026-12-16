# Production roadmap — v72 onward

## v72: Bestiary silhouettes and articulated character rigs
- [x] Extend the 20-bone modular rig with forearm, hand, calf and foot attachments.
- [x] Keep occupation props attached to hand bones.
- [x] Give all existing hostile mobs, dungeon sentinels and seven regional guardians bespoke low-poly silhouette details.
- [x] Add a rig-ready Prince Vaelor design hook from the story bible.
- [x] Add readable hostile attack wind-up poses and boss idle variation.
- [ ] Inspect all attachment transforms, prop grips and animation poses in Godot 4.3.

## v73: Environment density and regional kits
- [ ] Expand each biome with cohesive modular architecture, vegetation, rock formations, street props and distinct settlement silhouettes.
- [ ] Add small ambient loops at existing workstations and settlement hubs without expensive global simulation.
- [ ] Add more discoverable routes, cave mouths, overlooks and regional encounter staging.

## v74: Combat and campaign villains
- [ ] Add enemy-specific attack sets, telegraphs and movement profiles rather than relying on one shared melee behavior.
- [ ] Build Prince Vaelor's final encounter, story dependencies, multi-phase behavior and campaign consequences.
- [ ] Complete the remaining campaign missions and integrate the seven regional guardians into the main narrative.

## v75: Imported skinned character pipeline
- [ ] Author or import low-poly GLB hero/guardian meshes with skin weights, skeleton mapping and animation retargeting.
- [ ] Retain the modular rig for background residents where it is cheaper and visually appropriate.
- [ ] Add facial/upper-body expression only where it materially improves story scenes.

## v76: Production candidate and regression
- [ ] Godot 4.3 editor import and parser validation.
- [ ] Playable route, combat, dungeon, boss, quest and save/load regression.
- [ ] Performance profiling across all eight biomes and high-density settlements.
- [ ] Final art consistency, UI, audio and packaging review.

## Quality gates
- Never call a feature complete until it has been inspected in Godot and remains save/load safe.
- Target PS2-era low-poly readability and density, not photorealism.
- Never claim engine runtime validation unless it was actually run.
