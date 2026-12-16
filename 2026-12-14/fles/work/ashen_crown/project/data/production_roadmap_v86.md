# The Ashen Crown — Production Roadmap v86

## Design target
A dense, handcrafted open-world dark-fantasy RPG with the sense of place, activity variety and narrative continuity of a major early-2000s open-world game. Do not clone GTA's setting or scale. Prioritize a compact, coherent world where every region has memorable landmarks, local life, traversal choices, secrets, dungeons and story relevance.

## v86 — NPC and creature identity (source implemented; engine review pending)
- Profession-specific resident costume layers.
- Species anatomy additions for quadrupeds, wraiths and armored brutes.
- Secondary motion for spectral shards and brute shoulder plates.
- Preserve rig, combat and save contracts.

## v87 — World navigation and regional identity
- Replace purely abstract objective guidance with an in-world map/journal layer and clearer regional landmarks.
- Add navigation regions/links for settlement streets, bridges, walk-in interiors and dungeon entrances; use baked/authored navigation rather than expensive runtime rebuilding.
- Improve route readability with signposts, road dressing, silhouettes and distinct approach vistas.
- Audit region boundaries, spawn positions and traversal blockers.

## v88 — World ecology and living settlements
- Expand resident schedules with role-specific work loops and contextual reactions.
- Add ambient wildlife routines, flee/territorial responses and regional spawn rules.
- Add settlement activity pockets: markets, work yards, shrines, docks and guard posts.
- Ensure population and creature density are budgeted for Compatibility renderer performance.

## v89 — Regional art production
- Replace repeated building shapes with modular authored kits and district-specific variants.
- Add biome-specific vegetation, ground materials, rock formations, weather response and landmark dressing.
- Build bespoke boss arenas and visual storytelling for the seven regional guardians and Vaelor.

## v90 — Integration and quality gate
- Godot 4.3 import, parser and runtime verification.
- Combat, quest, dialogue, save/load and chapter progression regression.
- Controller/accessibility, collision/traversal, frame-time and memory profiling.
- Capture in-engine screenshots for visual review before calling the art milestones complete.

Milestones remain provisional until the engine acceptance checks pass. The project should grow in quality and density, not simply in raw map size or enemy count.
