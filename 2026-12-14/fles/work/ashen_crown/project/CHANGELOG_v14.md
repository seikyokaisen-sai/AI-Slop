# v14 change log

## Field Supplies Update
- Added health potion and aether vial inventory counters.
- Added 1/2 hotkeys for consumable use.
- Added interactable supply pickups in Valdris.
- Added a randomized consumable drop after defeating the Hollowborn.
- Added HUD inventory counts.
- Persisted consumable counts and collected pickup IDs in save format v3.
- Retained compatibility with v12/v13 save files by defaulting missing inventory fields.

## Known limitations
- Procedural placeholder art and direct enemy pursuit remain.
- The dropped item is not recreated after loading a save made after the Hollowborn is defeated unless it was already collected; this will be addressed alongside a fuller world-state save system.
- Godot runtime validation was not available during packaging.
