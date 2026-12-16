# The Ashen Crown — v49 Living World & Story Pass

## Implemented in this archive
- Added **The Last Watch**, a persistent Blackpine side story: speak to Brother Cael, recover three individually authored watch sigils, then return to complete the story and receive the Watchkeeper's Mantle, Aether, armor improvement, and 35 coins.
- Added three world-placed quest objects with distinct descriptions, persistent collection flags, progress tracking, and save/load support.
- Added contextual dialogue for Brother Cael and Sable the Tracker, including time-of-day and weather variations.
- Added repeat-conversation memory counters for named NPC interactions and persisted those counters.
- Added schedule destinations for Sable and Brother Cael; their existing low-cost awareness, gaze, flee, and movement behavior remains active.
- Added a dedicated Blackpine regional music loop and two-second fade-in when regional music changes.
- Added procedural gravel footstep SFX while the player moves on the ground, with speed-sensitive cadence and small pitch variation.
- Updated the region display to identify Blackpine while inside its actual woodland bounds.
- Advanced save metadata to v14. Older v13 and earlier saves load with defaults for the new quest and social-memory fields.

## Scope and limitations
- This is a real playable side-quest and presentation pass, not a claim that the full 25-mission campaign is implemented.
- NPC behavior remains lightweight authored-point simulation. It is not yet full navmesh pathfinding, voiced conversation trees, persistent schedules for every resident, or a crowd simulation.
- Cutscenes, full dialogue-choice UI, complete skeletal animation libraries, and bespoke production character/environment meshes remain future production work.
- Godot runtime/editor validation is not available in this build environment; import, GDScript parsing, and gameplay regression tests must be run in Godot 4.3+.
