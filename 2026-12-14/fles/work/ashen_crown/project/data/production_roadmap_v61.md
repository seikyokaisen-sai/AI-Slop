# Production roadmap — v61 onward

## v61: The Seven Great Dungeons (implemented in this pass)
- [x] Build a connected three-chamber structure for each regional guardian site.
- [x] Give each region its own environmental puzzle clue and three-step interaction sequence.
- [x] Add an escalation sentinel before the regional guardian.
- [x] Tie each guardian and reliquary to a distinct witness account of the Crown's memory harvest.
- [x] Add optional reliquary rewards and a return passage.
- [x] Persist puzzle progress, solved seals and reward claims using existing world flags.
- [x] Restore rune, sentinel and guardian progression correctly after loading a save.
- [ ] In-Godot traversal, lighting and collision tuning.
- [ ] Add more bespoke room dressing after the first in-Godot traversal review.

## v62: Main campaign, cinematics and world events
- Build a reusable cutscene director with camera rails, actor blocking, subtitle timing, animation cues, music stingers and skip handling.
- Connect regional seal victories to campaign chapters and consequential dialogue.
- Expand each dungeon's witness account into a fully voiced or subtitled story beat, with consequences in later chapters.
- Add authored regional events that change after key story milestones.

## v63: World, collision and release-quality pass
- Audit roads, bridges, stairs, doorways, settlement entrances, dungeon passages and regional transitions for collision, slopes, headroom and walkability.
- Review player/enemy animation transitions, hitboxes, camera clipping and combat readability.
- Profile weather, particles, lights, NPC routines and enemy AI across the island.
- Run Godot editor import, parser checks, save/load regression, traversal checks and representative combat playtests.

## Quality gates
- No feature is complete until it is playable and save/load safe.
- Preserve compatibility with existing saves unless a deliberate migration is added.
- Every traversable route must be checked for collision, slopes, headroom and navigation.
- Keep the retro art direction: readable silhouettes, compact texture palettes, matte surfaces, strong landmarks and deliberate animation timing.
- Never claim runtime validation unless the project has actually been imported and played in Godot.
