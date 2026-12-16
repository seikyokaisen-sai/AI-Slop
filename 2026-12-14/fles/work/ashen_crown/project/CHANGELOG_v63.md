# The Ashen Crown — v63

## Campaign director and consequential world events

### Implemented
- Added a lightweight campaign event director with a retro-styled subtitle panel, timed progression, Enter-to-advance and Escape-to-skip behavior.
- Connected all seven regional guardian victories to distinct authored campaign event beats.
- Persisted each event and chapter milestone through the existing `world_flags` save field; no save schema migration is required.
- Added each regional event account to the existing Chronicle/codex system.
- Added a graceful fallback if the campaign director script cannot load, so the main game can still initialize.

### Compatibility
- Existing guardian reward, defeated-enemy, dungeon, and save/load flows remain authoritative.
- Campaign event handling is idempotent: re-entering the same guardian defeat path does not replay or duplicate its event.
- No new plugins, external dependencies, or renderer changes.

### Validation performed
- ZIP/archive integrity checked after packaging.
- All GDScript files passed a lexical delimiter/string scan and duplicate top-level function scan.
- All explicit `res://` references in scripts and scenes resolve to files in the project.
- New script is referenced by the world initialization path.

### Validation not performed
- Godot 4.3 executable/editor is unavailable in this environment. Actual GDScript parser validation, resource import, and in-engine gameplay/save regression remain outstanding. This build is not represented as runtime-verified.
