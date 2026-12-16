# The Ashen Crown — v64

## Combat readability and target-lock feedback

### Implemented
- Added a persistent, pulsing target-lock reticle attached to the selected hostile.
- Used a cool blue-green reticle for ordinary hostiles and a warm amber reticle for regional guardians, preserving the established material language.
- Added explicit reticle cleanup when lock-on is released, the target dies, the target becomes invalid, or the player moves beyond lock range.
- Kept the existing lock-on selection, melee hit query, damage values, enemy AI, and save format unchanged.

### Compatibility and scope
- No save schema changes or new external dependencies.
- Uses a small procedural TorusMesh and unshaded material; no imported art or texture dependency.
- This is a combat readability increment, not a claim that final character rigs, bespoke guardian animation sets, or full combat balance are complete.

### Validation performed
- Source-level lexical delimiter/string scan and duplicate-function scan.
- Explicit `res://` resource-path audit.
- ZIP integrity test.

### Validation not performed
- Godot 4.3 parser/import, runtime launch, and guardian combat playtests remain outstanding because the Godot executable is unavailable in the build environment.
