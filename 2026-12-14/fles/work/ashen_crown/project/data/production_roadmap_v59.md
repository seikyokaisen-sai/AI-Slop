# Production roadmap — v59 onward

## World scale and design target
- Target a connected island region in the broad scale class of Grand Theft Auto: Vice City, not a direct recreation or a promise of exact dimensions.
- Preserve the existing eight-region layout and make travel between regions legible through roads, bridges, ferries/coastal paths and strong skyline landmarks.
- Each biome must have a signature visual palette, weather/ambience, local activity, one memorable landmark, a regional story and a distinct optional challenge.
- Density beats acreage: avoid large stretches without a discovery, useful route, character, encounter or environmental story.

## v59: Regional identity and guardian sites (implemented; runtime verification pending)
- [x] Add seven optional regional guardian sites across Greyfen, Cinderwatch, Blackpine, High Crown, Westreach, Sunmere and Southwatch.
- [x] Give each site a named guardian, authored lore, a distinct regional color identity and a two-phase encounter.
- [x] Persist opened sites and defeated guardians using existing world flags/defeated-enemy save fields.
- [x] Reward first victories with currency, healing and Chronicle entries.
- [ ] Build each guardian site into a multi-room dungeon with traversal puzzles, traps, keys and a final arena. The current build is the landmark/guardian encounter foundation, not a complete dungeon interior.
- [ ] Verify all boss fights, enemy restoration, save/load, collision and rewards in Godot.

## v60: Combat and character feel
- Improve weapon-specific combos, hit reactions, stagger, guard/parry windows, dodge recovery and enemy telegraphs.
- Add distinct enemy archetypes and boss-specific attacks instead of relying on shared melee behavior.
- Add readable spell impacts and limited spell/environment interactions.

## v61: World traversal and biome systems
- Audit roads, bridges, stairs, shorelines, slopes, headroom and collision.
- Add region-specific traversal hooks: marsh causeways, quarry lifts, forest paths, mountain passes, cliff routes, farm lanes and tidal crossings.
- Add regional ambient layers, wildlife, resource nodes and local events.

## v62: Story, cinematics and release quality
- Complete the main campaign and character arcs, with choices that alter later scenes and regional outcomes.
- Add a reusable cutscene director, subtitle timing, music stingers and skip handling.
- Run full playthroughs, save/load regression, performance checks and release packaging.

## Quality gates
- No feature is complete until playable and save/load safe.
- Preserve compatibility with existing v16 saves unless a deliberate migration is added.
- Keep the PS2-era art direction: readable silhouettes, compact texture palettes, matte surfaces, strong landmarks and deliberate animation timing.
- Do not claim runtime validation unless the project has actually been imported and played in Godot.
