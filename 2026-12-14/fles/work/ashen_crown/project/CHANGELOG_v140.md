# v140 — UI polish, regional atmosphere, asset trials, and story continuity

This is a broad polish batch across UI, progression, story continuity, combat feedback, asset provenance, and regional atmosphere.

## Changes

- Restored-save reconciliation now awards `first_level` when a legacy save already has the player at level 2 or above. This brings existing saves into line with the achievement registry instead of requiring an extra level-up.
- Character animation now caches common rig node references when each NPC/hostile rig is built, avoiding repeated recursive scene-tree searches for torso/head/arms/animation player on every frame. Animation poses and timing are unchanged.
- Calibration's two settings columns now sit in a vertical scroll area so lower controls remain reachable in short windows; the title/header and Back action remain outside the scroll region.
- The gameplay HUD now prioritizes the main objective and one side thread; other active stories are counted in the Field Journal. Journal text, pause actions, and calibration controls now scroll or size to fit smaller viewports. The text-scale control changes the actual UI font scale. Geometry checks passed at 1280×720 and 640×360; visual review remains open. See `data/ui_hierarchy_review_v140.md`.
- Spell casts now flash a spell-tinted witness sigil; combat hit/stagger reactions use a short broken-crown shard flash. The only new runtime texture is a single CC0 Kenney `magic_01` mask, preserved with its license. Both effects self-clean and avoid particle simulation.
- Vanguard's Follow Through bonus is now restricted to the third light strike. Heavy input had been encoded as combo step 3, so it previously received the light-finisher bonus too.
- Gullwatch Corsair Coat now fulfills its dodge-distance perk: during the existing 0.28-second dodge, movement speed increases from 12.0 to 14.4 while wearing it. The dodge window and invulnerability duration are unchanged.
- Added a playable pre-finale Vaelor encounter at Frostspine after High Crown testimony. The player can ask him to answer before the witnesses or request the winter readings; the choice enters the Chronicle/codex, saves, and changes the finale introduction. The focused probe covers gate, authored model, idempotence, readings branch, serialized choice, and repeat dialogue. Accountability branch, full Continue restore, and visual review remain open.
- Generated and exported nine original regional music candidates through FlowMusic, complementing the existing Valdris cue. The WAV masters are staged outside the Godot project at `../music_sources/FlowMusic/`; their cue IDs, intended region, and review status are recorded in `data/flowmusic_candidate_manifest_v140.md`.
- Added three isolated asset preview scenes: a Westreach dock/storage cluster (eight selected meshes), a Frostspine signal-keep silhouette (seven props), and a Blackpine trail clearing (ten foliage/rock instances). Selected assets are tinted where appropriate and their original CC0 license files are preserved. The fortress and foliage read too toy-like up close; all remain outside the gameplay world pending visual review. See `data/asset_trial_v140.md` and `data/asset_trials_v140_addendum.md`.
- Also staged Kenney's CC0 Particle Pack and RPG Audio pack, each with the original license file preserved, to broaden the VFX/SFX candidate pool without inflating the runtime build. A GitHub/asset-source scout now tracks Poly Haven, ambientCG, RPicster's particle textures, and SFX/model indexes with license/style guardrails.

## Verification

- Godot 4.8 editor import/script parse and bounded 300-frame headless startup passed for the combined v140 code (`validation_logs/godot_validation_20261215_205708.txt`). Earlier isolated logs remain as intermediate records. This confirms startup stability, not measured FPS improvement on the user's laptop.
- The calibration edit also passed Godot 4.8 import and bounded startup (`validation_logs/godot_validation_20261215_205910.txt`). Its 640×360 layout has not been confirmed visually yet.
- A focused combat harness confirmed Follow Through gives the third light hit 6 damage and heavy hit 6 damage under the tested Vanguard setup; the helper and stub remain in excluded `work/` QA material.
- A focused Godot harness verified the cast texture, five-shard MultiMesh setup, and self-cleanup of both VFX. First run exposed a 2D MultiMesh default; explicitly setting 3D transform format fixed it. VFX silhouette and slope/camera readability still need visual review.
- A focused Godot probe confirmed dodge travel speed is 12.0 with Traveler's Coat and 14.4 with Gullwatch Corsair Coat; the test file remains in excluded `work/` QA material.
- The responsive UI geometry harness passed at 1280×720 and 640×360. The later full Godot import and bounded 300-frame startup passed at `validation_logs/godot_validation_20261215_211941.txt`; direct visual and readability review remains open.
- A final Godot 4.8 editor import/script parse and bounded 300-frame headless startup passed after the asset preview scenes were added: `validation_logs/godot_validation_20261215_212513.txt`.
- Headless import/scene probes passed for the Frostspine (7 props) and Blackpine (10 instances) previews. Source bounds, palette assessment, and included licenses are recorded in `data/asset_trials_v140_addendum.md`.
- Voice review confirms there are no voiced cast dialogue lines in the current build; eight brief regional memory echoes total about 51 seconds. A low-cost offline scratch-VO workflow and voice/model-license caveats are documented in `data/voice_pipeline_review_v140.md`. No voice model or engine was installed.
- The regional masters are PCM WAV, 48 kHz stereo, approximately 71–77 seconds each. They have not received listening review, loudness checks, loop-seam checks, or runtime integration, so existing game music remains in place.
- Kenney archive and its `License.txt` are staged outside the runtime project. Any chosen model/prop still needs scale, topology, material, silhouette, and performance review before integration.

## Open work

- Play through all achievement paths and confirm persistence on disk; expand achievement coverage only where it rewards meaningful play.
- Test both Vaelor choice branches through full Continue restoration and visual scene framing.
- Listen through each candidate at low volume and on laptop speakers, inspect loop/crossfade points, and check FlowMusic's applicable use terms before selecting tracks for a release build.
- Review the Kenney candidates in Ashen Crown lighting and palette, recolor/retouch selected props, preserve license provenance, and keep unique character/boss/place silhouettes original.
- Visually tune the new cast/hit VFX at gameplay distance and on snow, ash, and indoor floor materials.
- Review all prop, tower, and foliage trials at normal player camera distance before placing them in any live biome.
- Record and listen-test emotional cast dialogue; the voice pipeline recommendation is a proposal, not generated final performance.
- The full campaign, large map, runtime terrain streaming, release art review, and production QA remain unfinished. The 100-hour and 40–42 km² figures are planning targets, not current delivered scope.
