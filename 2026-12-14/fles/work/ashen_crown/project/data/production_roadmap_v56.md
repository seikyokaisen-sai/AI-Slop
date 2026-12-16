# Production roadmap — v56 onward

## v56: Chronicle, dialogue and map presentation (partially implemented)
- [x] Separate Chapter I status from regional side-story status in the Field Compendium.
- [x] Display the current objective and objective progress alongside regional quest states.
- [x] Persist a bounded record of major quest events without duplicating the authoritative quest-state variables.
- [x] Improve interaction subtitle readability and duration for longer dialogue.
- [x] Expand the island chart with active-chronicle context, route notes and a legend.
- [ ] Add authored player response choices with meaningful branch outcomes and save/load persistence.
- [ ] Add a separate codex for people, places, factions and discovered lore.
- [ ] Add subtitle size/background accessibility controls.
- [ ] Replace the text-only chart presentation with an illustrated regional map.

## v57: World traversal and authored environment audit
- Verify roads, bridges, stairs, doorways, settlement entrances and regional transitions for collision, slopes, headroom and walkability.
- Add low-poly modular settlement kits and practical interiors for Valdris, Greyfen, Cinderwatch and Blackpine.
- Improve terrain transitions, distant silhouettes, road grades, river crossings and landmark readability.

## v58: Combat, magic and enemy encounters
- Expand weapon-specific move sets, hit reactions, stagger, poise, blocks/parries, enemy archetypes, spell synergies, telegraphs and boss phases.
- Add staged spell effects with readable silhouettes and modest performance cost.

## v59: Cinematics, sound and world events
- Add a reusable cutscene director with camera rails, actor blocking, subtitle timing, animation cues, music stingers and skip handling.
- Add biome ambience, surface-specific footsteps, creature calls, interior reverbs, adaptive score and persistent regional events.

## Quality gates
- No feature is complete until it is playable and save/load safe.
- Preserve compatibility with existing v16 saves unless a deliberate migration is added.
- Every traversable route must be checked for collision, slopes, headroom and navigation.
- Keep the retro art direction: readable silhouettes, compact texture palettes, matte surfaces, strong landmarks and deliberate animation timing.
- Do not claim runtime validation unless the project has actually been imported and played in Godot.
