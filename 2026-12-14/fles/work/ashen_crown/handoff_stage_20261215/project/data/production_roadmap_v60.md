# Production roadmap — v60 onward

## v60: Combat readability and counterplay (implemented in this pass)
- [x] Give regional guardians a telegraphed lunge attack with a readable wind-up and dodgeable strike radius.
- [x] Make guardian second phases more dangerous through stronger lunge pressure.
- [x] Give Winterbind a reliable boss-interrupt role in addition to its movement slow.
- [x] Preserve ordinary hostile behavior and existing save-state fields.

## v61: Full regional dungeons
- Replace each guardian entrance landmark with a short, hand-authored multi-room dungeon.
- Give each dungeon one regional traversal/puzzle mechanic, one optional reward route, an escalation encounter and a distinct boss arena.
- Tie each guardian's seal and environmental clues to the island's central mystery; avoid seven disconnected boss errands.
- Persist puzzle state, opened shortcuts and optional treasure using save-safe world flags.

## v62: Main campaign, cinematics and world events
- Build a reusable cutscene director with camera rails, actor blocking, subtitle timing, animation cues, music stingers and skip handling.
- Connect regional seal victories to campaign chapters and consequential dialogue.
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
