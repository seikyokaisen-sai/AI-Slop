# The Ashen Crown v26 — The Three Echoes of Blackpine

## Parser and safety fixes
- Explicitly typed the lantern flag array and indexed `lit_flag` as `String`.
- Added bounds checks before accessing the parallel lantern-light and flame arrays.
- Explicitly typed the loaded quest objective list as `Array[String]`.
- Fixed save restoration so Blackpine's memory shard and tracker cache are not deleted when loading.
- Fixed enemy restoration so the Ashbound Stalker and Wailer return after loading unless defeated; both combat timer dictionaries are cleared.

## New optional discovery chain
- Added three Blackpine memory echoes: Echo Watchman, Echo Root Choir, and Echo Bell Hollow.
- Finding all three completes a hidden environmental story and restores a small amount of health and aether.
- Discovery state is stored in the existing `world_flags` save data, preserving compatibility with earlier saves.

## Validation
- Checked GDScript source for obvious untyped array-index inference patterns and suspicious duplicate/missing resource references.
- Verified project resource paths and ZIP integrity.
- Godot executable was unavailable in the build environment; engine parsing and gameplay still require an in-editor test.
