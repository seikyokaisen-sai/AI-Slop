# The Ashen Crown — v107

## First-ring travel spacing
- Moved Greyfen and Cinderwatch outward from Valdris by 55 world units each, with per-object terrain-height correction so homes, NPCs, doors, quest evidence, local wildlife, and dressing stay grounded on the new site. Moved Blackpine's first forest band 20 units farther up the ridge.
- Reworked the three first-ring road approaches into longer, curved routes that climb into Cinderwatch and wind through the Greyfen lowlands and northern pine rise.
- Shifted Greyfen and Cinderwatch dungeon approaches with their regions, expanded discovery/map anchors, and updated region transitions, music/ambience selection, encounter centers, merchant proximity, and Cinderwatch patrol routes to match.
- Added a save version 18 migration that relocates older player positions, interior returns, and dropped loot when they were in one of the moved areas. The whole island has not been expanded yet; this pass creates more breathing room in the first travel ring while preserving the future map-scale target.

## Validation
- Godot 4.8 editor import/script scan and 300-frame headless startup passed with no recognized script errors. Sandbox `user://` log/snapshot and safe-save warnings remain, as do forced-exit object/resource warnings. Interactive route, collision, save migration, and visual review remain to do.
- Current build remains a work-in-progress prototype.
