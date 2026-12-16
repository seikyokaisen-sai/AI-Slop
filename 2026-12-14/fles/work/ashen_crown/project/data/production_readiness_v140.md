# Production readiness snapshot — v140

## This batch

- Responsive HUD/menu work now limits the on-screen objective stack, makes Journal details and pause/calibration content scroll, and applies the user text-scale setting. Geometry checks passed at 1280×720 and 640×360; visual/readability review on the laptop remains open. See `data/ui_hierarchy_review_v140.md`.
- Backfilled the level 2 achievement when reconciling older saves. NPC/hostile animation now caches frequent rig-node lookups at construction instead of recursively searching each rig every frame. Combined Godot 4.8 import/script parse and bounded 300-frame startup passed (`validation_logs/godot_validation_20261215_205708.txt`). The other recently wired achievements still need end-to-end save/load and live UI review; no laptop FPS benchmark was run.
- Calibration now scrolls its settings columns on short screens while keeping the header and Back action visible. Script/import and bounded startup passed (`validation_logs/godot_validation_20261215_205910.txt`); the 640×360 layout still needs visual confirmation.
- A spell-cast floor glyph and five-shard hit/stagger flash now provide brief, spell-family/boss-tinted combat feedback. A single Kenney Particle Pack mask is preserved with its CC0 license; a Godot headless VFX lifecycle harness passed. Camera-distance, slope, snow/ash contrast, and interior visibility require visual review.
- Vanguard Follow Through now applies only to the third light strike, not heavy attacks. A focused Godot harness passed the tested 6-damage expectation for both cases; broad class/weapon balance remains unverified.
- Gullwatch Corsair Coat now adds 20% dodge travel distance without changing dodge duration or invulnerability. A focused helper probe passed; live combat feel/balance remains to be reviewed.
- Generated nine regional candidate cues through the user's FlowMusic session. Each unique WAV is 48 kHz stereo and about 71–77 seconds. Technical container metadata was checked; no listening pass occurred. The candidates remain outside `audio/` until loop quality, loudness, artifact, dialogue-masking, and current account rights are reviewed.
- Three Kenney CC0 asset trials are imported as isolated scenes: dock/storage (8 selected meshes), Frostspine tower/fort (7 props), and Blackpine foliage/rock cluster (10 instances). Godot import and scene probes passed. The latter silhouettes read too toy-like up close; all remain outside gameplay pending visual review. License files and source bounds are recorded alongside the assets and in `data/asset_trials_v140_addendum.md`.
- The voice audit found no voiced cast dialogue in the current build; eight short memory echoes total about 51 seconds. It recommends a scratch-VO generation and human direction/edit pass, with no generated dialogue or TTS engine installed yet. See `data/voice_pipeline_review_v140.md`.
- Final Godot 4.8 editor import/script parse and bounded 300-frame headless startup passed after all v140 scenes were present (`validation_logs/godot_validation_20261215_212513.txt`). This does not replace interactive play, laptop FPS measurement, or visual review.
- Vaelor now has a pre-finale Frostspine scene with a two-way persistent choice after High Crown testimony. The focused probe passed gate/model/Chronicle/idempotence/readings-choice/serialization/repeat-dialogue checks. Continue restore, the accountability branch, and visual review remain open. See `data/vaelor_frostspine_encounter_v140.md`.

## Current release state

This is still a playable prototype, not a production-ready game. The land footprint is about 0.375 km²; all four terrain sectors remain loaded, so runtime streaming and the 40–42 km² plan are not implemented. The roughly 100-hour scope is future planning, not current playtime. Full story/cast, broad quest coverage, expanded map, equipment breadth, final animations/cinematics, art review, audio review, and multi-device performance QA remain unfinished.

## Remaining gates

1. Run a focused achievements playthrough including old-save migration, disk save/load, idempotence, and visible achievement feedback.
2. Exercise both Vaelor choice branches through full Continue restoration and visual scene framing.
3. Human-listen and mix the candidate music, verify its applicable service terms, and only then choose any cue for runtime conversion.
4. Make one Kenney prop cluster with game palette/material reuse and simple collision, then judge it at the normal player camera distance before importing any more.
5. Keep expanding world/story in authored slices while establishing practical terrain/prop/actor budgets before growing map dimensions.
6. Review the revised UI and all three asset trial scenes at normal player camera distance; promote only assets that meet the Ashen Crown silhouette and readability bar.
