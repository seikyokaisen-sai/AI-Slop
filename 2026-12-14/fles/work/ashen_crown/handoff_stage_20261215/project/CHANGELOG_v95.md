# The Ashen Crown — v95

## Regional quest consequences
- Dungeon hidden testimonies and regional reliquary records now trigger a persistent regional testimony event.
- The evidence is recorded in the chronicle and grants a trusting disposition to the relevant survivor/contact.
- Seven regional survivor contacts have authored one-time follow-up dialogue, unlocked only after their region's testimony is preserved.
- The Journal now tracks how many of the seven regional testimonies have been shared.
- Event flags use the existing `world_flags` save array; no new save schema or save-version bump is required.

## Compatibility and QA
- Existing v1–v16 save compatibility retained.
- No new required assets or project settings.
- Godot 4.3 engine import/runtime QA remains required; this environment does not have Godot installed.
