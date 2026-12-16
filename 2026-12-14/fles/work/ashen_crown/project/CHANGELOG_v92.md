# The Ashen Crown — v92

## Regional dungeon exploration pass
- Added an optional side chamber branching from the middle room of each of the seven regional dungeons.
- Opened a clear side doorway while preserving the main route to the final chamber and boss encounter.
- Added a region-tinted relic and memorial focal point in each hidden chamber.
- Added seven distinct hidden testimonies that deepen the Heartfire, memory-harvest and regional history narrative.
- Added a `dungeon_secret` interaction that records each discovery in the existing codex and persists a unique discovery flag through the existing world_flags save system.
- No new save schema, navigation server, physics system or expensive renderer feature was introduced.

## Validation
- Source delimiter counts match for parentheses, brackets and braces.
- Targeted checks confirm the new chamber builder is called once from dungeon construction and the new interaction handler is connected.
- Godot 4.3 is not available in this environment; engine parsing, imports, collision traversal and visual QA remain outstanding.
