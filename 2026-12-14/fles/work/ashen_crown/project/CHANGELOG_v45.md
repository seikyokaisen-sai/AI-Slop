# The Ashen Crown v45 — Camera, Combat & Control Polish

## Implemented in this source pass
- Replaced the fixed third-person camera offset with a collision-aware `SpringArm3D`. The arm excludes the player body and uses the world collision layer to shorten the camera distance around obstructions.
- Added a readable three-step sword combo cadence. The third hit has increased base damage; the follow-up window expires cleanly and resets the chain.
- Fixed stamina recovery logic so merely holding sprint while stationary does not suppress regeneration.
- Mounted sprint no longer drains Kael's personal stamina pool; horse stamina remains a separate future system.
- Kept save metadata at version 12 because no serialized fields changed; v44 saves remain load-compatible.

## Validation status
- Source-level edits and archive integrity checks are performed.
- Godot 4.3+ editor import, parser, and runtime gameplay tests were not available in this environment. This build is not certified bug-free.
