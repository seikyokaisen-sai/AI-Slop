# The Ashen Crown — work-in-progress playtest

Double-click `The_Ashen_Crown_Playtest.bat` to launch the current project with Godot 4.8. The launcher opens a 1280×720 window and caps the frame rate at 60 for laptop-friendly play.

## Controls

- WASD: move; mouse: camera
- Shift: sprint; Space: jump
- E: interact; left mouse: weapon attack; right mouse: cast
- C: change spell; G: change weapon; Z / X: memory relics
- H: mount or dismount; M: regional chart/map
- I: journal, inventory, character and equipment pages; F1: dismiss a tutorial card
- Esc: pause, settings, and calibration; Help / Field Manual can replay system explanations

**Current build: v140.** Legacy saves now receive the level 2 achievement if eligible; NPC animation caches rig references; Vanguard Follow Through only enhances the third light strike; and the Corsair Coat improves dodge travel. HUD, Journal, pause, and calibration layouts now adapt better to small screens, and the text-scale option works (geometry checked at 1280×720 and 640×360; direct visual review remains open). Nine FlowMusic cues remain candidate WAVs outside runtime. Three Kenney CC0 dock, tower, and nature preview scenes are included with licenses, but remain isolated; the tower and close foliage look too toy-like for hero assets. Vaelor has a playable pre-finale encounter with a persisted readings choice. Spell/impact VFX have one CC0 mask integrated. The voice audit found no cast voice acting yet. See `CHANGELOG_v140.md`, `data/production_readiness_v140.md`, and the v140 asset/UI/voice documents. Hunted wildlife stays gone after Continue and returns after New Journey; the Field Bestiary records temperament/hunted status, and Help explains wildlife interaction. Only Hollowborn defeats spawn its one-time cache. Road Resonance is consumed only by an eligible spell. The full-release plan targets around 100 completionist hours; the current project remains a short prototype, not a 100-hour release. See `CHANGELOG_v138.md` and `data/playtime_scope_v138.md`.
The present land footprint is roughly 0.375 km². The working expanded-world target is 40–42 km², but that expansion is not in this playtest yet. It needs authored region layouts, biome-specific content, and terrain/detail streaming to stay laptop-friendly. Valdris, Greyfen, and Cinderwatch have more varied house spacing, silhouettes, and material palettes; broader regional architecture still needs a full art pass.

Godot 4.8 editor import/script scan and 300-frame startup pass on v140 after the NPC animation-cache change; the achievement backfill has its separate successful bounded-startup log. Focused checks passed 33 combat assertions, four Road Resonance cases, nine seeded New Journey reset assertions, fauna temperament/drop/persistence, 52-fauna Continue/New Journey reconciliation, three cache-eligibility cases, 173 ground-sampled props, 330 landward rocks, and four terrain-following tide pools. Audio teardown removed the prior four ObjectDB/two WAV references in a verbose bounded run; long interactive memory behavior remains unverified. These are primarily headless checks; visual water quality, walkability, UI layout, dialogue pacing, boss posing, and laptop performance still need review. Current world remains about 0.375 km² with no runtime streaming.
