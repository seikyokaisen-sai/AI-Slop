# Production roadmap — v58 onward

## v58: Consequential narrative (implemented; runtime verification pending)
- [x] Add authored dialogue response choices at two Chapter I decision points.
- [x] Persist choices through the existing world-state save structure without invalidating v16 saves.
- [x] Reflect choices in later dialogue and the Field Codex/Chronicle.
- [ ] Godot editor import, both branch playthroughs, save/load regression and UI focus verification.
- [ ] Add additional character-specific choices only where they create a clear consequence; avoid choice spam.

## v59: Combat, magic and enemy encounters
- Expand weapon-specific move sets, hit reactions, stagger, poise, blocks/parries, enemy archetypes, spell synergies, telegraphs and boss phases.
- Give each major encounter a distinct mechanic and narrative purpose rather than adding enemy quantity alone.
- Add staged spell effects with readable silhouettes and modest performance cost.

## v60: Compact world and traversal audit
- Verify roads, bridges, stairs, doorways, settlement entrances and regional transitions for collision, slopes, headroom and walkability.
- Prioritize a small number of distinct, authored hubs and wilderness routes over map expansion.
- Add practical interiors and memorable landmarks where they support quests or character stories.
- Improve terrain transitions, road grades, river crossings and landmark readability.

## v61: Cinematics, sound and world events
- Add a reusable cutscene director with camera rails, actor blocking, subtitle timing, animation cues, music stingers and skip handling.
- Add biome ambience, surface-specific footsteps, creature calls, interior reverbs, adaptive score and persistent regional events.

## Quality gates
- No feature is complete until it is playable and save/load safe.
- Preserve compatibility with existing v16 saves unless a deliberate migration is added.
- Every traversable route must be checked for collision, slopes, headroom and navigation.
- Keep the retro art direction: readable silhouettes, compact texture palettes, matte surfaces, strong landmarks and deliberate animation timing.
- Do not claim runtime validation unless the project has actually been imported and played in Godot.
