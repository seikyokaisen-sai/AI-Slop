# Production roadmap — v52 onward

## v52: Town life and PS2-era character rig foundation (this archive)
- Added role-based daily routine beats for named residents: sleep, meals, work, leisure, and home return.
- Added occupation and schedule-state metadata, plus saved social disposition and routine state.
- Added lightweight idle/walk/run AnimationPlayer clips for the existing rigid-pivot character rigs. This is intentionally a low-poly, segmented, old-console style: separate mesh pieces follow articulated pivots; no expensive facial rig, cloth simulation, or film-quality skin deformation.
- Kept Kael's current procedural combat controller so sword, guard, dodge, and spell poses remain compatible. His rig now also carries the shared animation clip set for the next controller pass.
- Fixed save compatibility guard to accept v16 saves while retaining v15 and older migration behavior.

## v53: Campaign and cinematic language
- Convert remaining story-bible missions into playable objective graphs with non-combat alternatives, companion scenes, branching outcomes, and regional aftermath.
- Add reusable cutscene director: camera rails, shot timing, actor blocking, subtitles, animation cues, music stingers, and skip handling.
- Add dialogue presentation with speaker portraits, response choices, quest journal, codex, and subtitle accessibility settings.

## v54: World art and traversal
- Build modular low-poly architecture kits per region, hand-authored landmarks, interiors, roads, bridges, caves, and dungeon pieces.
- Improve terrain composition with authored heightmap/mesh regions, drainage basins, ridgelines, passes, river crossings, cliff walls, and road grades.
- Add streaming world cells and LOD tiers before expanding map size.

## v55+: Combat, magic, sound, and world events
- Expand weapon-specific move sets, hit reactions, stagger, poise, blocks/parries, enemy archetypes, spell synergies, telegraphs, and boss phases.
- Add staged spell VFX, biome ambience, weather layers, surface footsteps, creature calls, interior reverbs, adaptive score, and persistent regional events.

## Quality gates
- Every quest objective must be completable and save/load safe.
- Every named NPC needs identity, occupation, schedule, dialogue, readable threat response, and post-quest reaction.
- Every rig must support idle and locomotion without expensive per-frame node searches; combat animation must not fight locomotion animation.
- Every road, bridge, stair, doorway, and terrain transition must be traversable.
- Do not claim runtime validation unless the project has actually been imported and played in Godot.
