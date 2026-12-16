# v139 — audio calibration, skill clarity, quest reward consistency

## Changes

- **Audio calibration:** the volume helper now maps a zero slider value to -80 dB true silence and applies the setting to music, combat music, weather/biome ambience, world SFX, footsteps, memory voice, bell, and player combat sounds.
- **Vanguard Heavy Hand:** the skill now adds its promised +1 damage to heavy attacks; the class-wide Vanguard bonus remains separate. The skill text now states the effect clearly.
- **Lanterns for the Lost:** Nessa's completion reward now grants the existing keepsake `keepsake_03` (Nessa's Kitchen Spoon), and dialogue explains why she calls it the Bellkeeper's Token.
- **Continue safety:** loading a saved class no longer records a new Chronicle choice or triggers a silent partial save before the remaining save fields are restored. User-driven class changes retain their normal Chronicle/save behavior.
- Added `data/music_production_brief_v139.md`, a region-by-region original soundtrack prompt brief with loop, mix, and review guidance for the Flow Music workflow. Generated-track integration is recorded separately once exports and playback are verified.

## Verification

- Audio slider mapping focused check: 0 → -80 dB, 1 → 0 dB, and 0.5 → the expected linear amplitude conversion.
- Vanguard Heavy Hand focused runtime probe: heavy damage rose from 6 to 7 after learning the skill.
- Nessa reward source check confirmed the reward catalog ID, displayed keepsake, and completion dialogue agree.
- Save audit confirmed the manual and silent save paths retain matching 51-key schemas; class restoration uses the side-effect-suppressed path.
- Godot 4.8 editor parse/import and 300-frame headless startup passed after the code changes.
- Full class balance, menu/audio listening review, longer interactive sessions, Flow Music asset licensing/export format, and live mix/listening review remain open.
