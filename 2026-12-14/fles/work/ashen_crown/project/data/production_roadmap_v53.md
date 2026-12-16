# Production roadmap — v53 onward

## v53: Retro world feel, movement and rig pass (this archive)
- Establish responsive early-2000s third-person action-RPG movement: direct acceleration, deliberate deceleration, grounded slope handling, and restrained air control.
- Improve the shared segmented character rigs and their idle/walk/run motion; preserve Kael's separate combat-action posing.
- Make NPC travel, fleeing, terrain following, turning, and footstep cadence read more clearly.
- Refine the island terrain sampling and muted matte material treatment without raising the visual target to modern realism.

## v54: World traversal and authored environment
- Audit all roads, bridges, stairs, doorways, settlement entrances, cliffs and regional transitions for actual collision and walkability.
- Add authored low-poly modular kits for Valdris, Greyfen, Cinderwatch and Blackpine, plus recognizable silhouettes and interior spaces.
- Improve terrain drainage, road grades, ridge passes, ravines and river crossings; add simple LOD and distant silhouettes.
- Add traversal affordances only where the world needs them: short climbs, ladders, narrow ledges and contextual jumps.

## v55: Campaign and cinematic language
- Convert story-bible missions into objective graphs with non-combat alternatives, companion scenes, branching outcomes and regional aftermath.
- Add a reusable cutscene director with camera rails, shot timing, actor blocking, subtitles, animation cues, music stingers and skip handling.
- Add dialogue choices, quest journal, codex and subtitle accessibility settings.

## v56+: Combat, magic, sound and world events
- Expand weapon-specific move sets, hit reactions, stagger, poise, blocks/parries, enemy archetypes, spell synergies, telegraphs and boss phases.
- Add staged spell effects, biome ambience, weather layers, surface footsteps, creature calls, interior reverbs, adaptive score and persistent regional events.

## Quality gates
- No feature is called complete until it is playable and save/load safe.
- Every traversable route must be checked for collision, slopes, headroom and navigation.
- Every rig must support idle and locomotion without expensive per-frame node searches; combat poses must not fight locomotion.
- Keep the retro art direction: readable silhouettes, compact texture palettes, matte surfaces, strong landmarks and deliberate animation timing.
- Do not claim runtime validation unless the project has actually been imported and played in Godot.

## v54: Retro interface and presentation (implemented in this archive)
- Establish one global serif typography and dark iron / aged brass UI language.
- Add a pause menu with resume, save, load and journal access.
- Keep the HUD and inventory compatible while inheriting the global theme.
- Future polish: scalable layouts, rebinding screen, audio/video settings, controller navigation audit and authored bitmap font option.


## v55: Field compendium and input-flow refinement (implemented in this archive)
- Replace the single inventory readout with a four-page compendium: character record, equipment, supplies and active journal.
- Display live player vitals, actual equipped gear, spell attunement, purse balance and quest/side-story progress from existing game state.
- Consolidate Escape routing: close the compendium first, open the unified pause menu during play, and allow Escape to resume while the scene tree is paused.
- Preserve the early-2000s dark-fantasy visual language and existing save schema; do not create parallel inventory values.

## v56: Quest journal, dialogue and map presentation
- Separate main-quest chapters from regional side stories, with objective history and clear completion states.
- Add dialogue choice panels and subtitle presentation using the global theme.
- Build a diegetic world map and regional legend before adding waypoint automation.

## v57: World traversal and authored environment audit
- Verify roads, bridges, stairs, doorways, settlement entrances and regional transitions for collision and walkability.
- Add low-poly modular settlement kits and practical interior spaces; improve terrain transitions and distant silhouettes.

## v58+: Combat, magic, cinematics and sound
- Expand weapon moves, enemy reactions, spell synergies, boss telegraphs and staged effects.
- Add a reusable cutscene director, subtitles, music cues, biome ambience and persistent regional events.
