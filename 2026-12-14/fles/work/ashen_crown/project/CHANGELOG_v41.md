# The Ashen Crown v41 — Open-World Systems Pass

- Added a mountable horse near the Valdris road with mounted travel and gallop speed.
- Added mounted camera and player-visual offsets, dismount handling, and disabled foot dodge / sword / spell actions while mounted.
- Added a persistent coin display and repeat-safe bounty rewards for first-time enemy defeats.
- Added coin rewards for completing the Greyfen ledger, Cinderwatch wage, Bellkeeper, and memory-fragment side quests.
- Fixed merchant purchase checks to use horizontal distance, enforce potion pouch capacity, update the HUD, and save purchases.
- Prevented shop purchases while the world map is open or while mounted.
- Anchored the minimap to the bottom-left corner for more consistent window resizing.
- Bumped save metadata to version 11 and retained compatibility with v40 currency data.

## Validation
- Static resource-path checks and lightweight source checks are recorded in `data/static_review_v41.txt`.
- Godot 4.3 runtime/editor validation remains outstanding because no Godot executable is available in the build environment.
