# Production roadmap — v57 onward

## v57: Chronicle and presentation (current development build)
- [x] Separate journal and discovered-lore codex.
- [x] Add persistent subtitle size and background-opacity preferences.
- [x] Replace text-only regional chart with illustrated island map, route network and discovery state.
- [x] Resolve F-key conflict between heavy attack and horse mounting (H now mounts).
- [ ] Add authored dialogue response choices with meaningful branch outcomes and save/load persistence.
- [ ] Add codex detail pages, portraits and illustrated lore entries.

## v58: Combat, magic and enemy encounters
- Expand weapon-specific move sets, hit reactions, stagger, poise, blocks/parries, enemy archetypes, spell synergies, telegraphs and boss phases.
- Add staged spell effects with readable silhouettes and modest performance cost.

## v59: World traversal and authored environment audit
- Verify roads, bridges, stairs, doorways, settlement entrances and regional transitions for collision, slopes, headroom and walkability.
- Add low-poly modular settlement kits and practical interiors for Valdris, Greyfen, Cinderwatch and Blackpine.
- Improve terrain transitions, distant silhouettes, road grades, river crossings and landmark readability.

## v60: Cinematics, sound and world events
- Add a reusable cutscene director with camera rails, actor blocking, subtitle timing, animation cues, music stingers and skip handling.
- Add biome ambience, surface-specific footsteps, creature calls, interior reverbs, adaptive score and persistent regional events.

## Quality gates
- No feature is complete until it is playable and save/load safe.
- Preserve compatibility with existing v16 saves unless a deliberate migration is added.
- Every traversable route must be checked for collision, slopes, headroom and navigation.
- Keep the retro art direction: readable silhouettes, compact texture palettes, matte surfaces, strong landmarks and deliberate animation timing.
- Do not claim runtime validation unless the project has actually been imported and played in Godot.
