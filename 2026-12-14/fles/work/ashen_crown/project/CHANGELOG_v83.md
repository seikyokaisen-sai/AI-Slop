# The Ashen Crown — v83

## Terrain traversal and actor movement

- Tuned the player CharacterBody3D for the island's broad ridges and rolling terrain: grounded motion, 50-degree floor limit, 0.62 m floor snap, constant floor speed, slope stopping, wall blocking, a tighter safe margin, and additional slide iterations.
- Added a shared terrain-safe movement step for lightweight overworld actors. NPCs and overworld hostiles now sample terrain elevation before moving, reject steps that cross the irregular island boundary, and try a short lateral skirt around abrupt elevation changes rather than snapping through them.
- Dungeon hostiles retain their dungeon-floor movement handling.
- Kept existing movement speeds, combat timing, schedules, quests, save data, and low-poly presentation intact.

## Validation

- Source-level review and ZIP integrity checks completed.
- Godot 4.3 executable was not available in this environment; editor import, parser, physics, and gameplay runtime tests remain required.
