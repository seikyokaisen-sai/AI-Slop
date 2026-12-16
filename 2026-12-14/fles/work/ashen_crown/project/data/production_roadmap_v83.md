# The Ashen Crown — Production Roadmap v83

## Milestone v83 — Terrain traversal and actor movement

### Implemented
- Tuned player grounded movement for the island's rolling terrain and ridgelines, including floor snap, constant slope speed, floor-angle tolerance, wall blocking, and collision safety margin.
- Added terrain-safe incremental movement for overworld NPCs and hostiles. Movement checks the island boundary and local height change, then attempts a small lateral detour around abrupt terrain changes.
- Preserved the separate dungeon-floor movement path and existing combat, schedules, quests, and save compatibility.

### Limitations / next validation
- The world still uses a procedurally generated static concave terrain collision mesh rather than streamed navigation tiles.
- NPC and hostile movement is terrain-aware steering, not full NavigationServer pathfinding; bridges, narrow passages, and complex building interiors need authored navigation coverage.
- Godot 4.3 import, parser, physics, and runtime tests have not been run in this environment.

## Next milestones
- v84: authored navigation regions and links for roads, bridges, settlements, dungeon corridors, and walk-in interiors; improve actor pathfinding and stuck recovery.
- v85: connect combat, magic, progression, crafting, faction reputation, companions, and campaign quest flags into one tested progression loop.
- v86: expand toward 50+ genuinely distinct enemies, wildlife ecology, eight-region content, and dungeon roster.
- v87: audio, accessibility, controller support, performance, save/load regression, and release-candidate QA.
