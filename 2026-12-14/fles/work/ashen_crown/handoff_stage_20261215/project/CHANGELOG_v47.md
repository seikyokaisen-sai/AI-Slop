# The Ashen Crown — v47 Living World Foundation

## Implemented
- Added a local rain emitter that follows the player, avoiding island-wide precipitation simulation.
- Added three weather states: Clear, Overcast, and Rain.
- Weather changes on a timer and transitions smoothly through intensity blending.
- Rain affects particle density, fog density, directional-light energy, and ambient-light energy.
- Added weather and day-phase text to the compass/status line.
- Save metadata advanced from version 12 to version 13.
- Time of day, weather state, and remaining weather transition time now persist across save/load.
- Older saves default to the existing starting time and Clear weather; unsupported weather strings are sanitized.

## Validation limits
- Source-level implementation and archive checks only.
- Godot 4.3+ editor import, GDScript parsing, particle rendering, weather transitions, lighting, save migration, and runtime performance still require in-engine testing.
- This is a foundation pass, not the completed character-model milestone. Authored skinned characters and production animation sets remain on the roadmap.
