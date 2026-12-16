# The Ashen Crown — Continuation Notes

Updated 15 December 2026. This note accompanies the current work-in-progress build and records the latest work for whoever continues development.

## Latest pass: v141 — first city slice, Tavin arc, forging, and saving roadmap

- Gullwatch gained a distinct Ropewalk hall, Net Loft, Salt Ledger Shed, three local harbor clues, and one additional enterable interior. Focused builder probe reported 23 collision shapes and 45 mesh instances; it does not establish live terrain contact or walkability.
- Mira and Tavin's optional story now has three linked playable beats after the Valdris mill: reconstruct Tavin's chosen departure, uncover that Crown riders pursued the duplicate docket, and meet him in Greyfen where he chooses not to expose family names. Save/Continue flags and authored appearance passed a focused probe. This is half of the six-mission planned arc; Warm Room, custody choice, callbacks and achievement are open.
- Orin's Road Forge now offers six class patterns after the Cinderwatch debt resolves. Exact regional materials are required and spent only on success; a crafted weapon enters the armory and Chronicle. The focused probe covers unavailable cost, consumption, equip and disk persistence.
- Ground recovery now respects the authored sublevel floor and runs after dodge movement. Six focused cases passed; a hand-controlled sweep of all terrain/buildings remains necessary.
- Live visual review found a loaded player in Sunmere while the HUD described the Valdris opening objective. The current save/Continue restore is under investigation. The user has also requested a GTA San Andreas-style save-point flow: travel to safe places, interact, choose a save slot, preserve multiple chronicles. This is the active next feature; it is not implemented yet.
- See `project/CHANGELOG_v141.md`, `project/data/production_readiness_v141.md`, and the v141 Gullwatch/Tavin/ground recovery notes.

The tested executable was the v140 window already open on the laptop; it showed the mismatch above. Do not present its screenshot as v141 review.

## Latest pass: v140 — UI polish, story, VFX, music, and asset trials

- Existing saves at level 2+ now receive the `first_level` achievement during restored-save reconciliation. NPC/hostile animation references are cached when rigs are built, avoiding repeated recursive scene-tree searches for common body/animation nodes every frame. Combined Godot 4.8 parse/import and bounded 300-frame startup passed (`validation_logs/godot_validation_20261215_205708.txt`). The wider achievement suite still needs disk save/load and visible UI review; no laptop FPS benchmark was run.
- HUD, Journal, pause and calibration layouts now use more space deliberately; the HUD shows the main goal, one side thread and a count of remaining threads. Text scaling now works. Geometry checks passed at 1280×720 and 640×360; visual readability review is pending. UI references and implementation notes are in `data/ui_hierarchy_review_v140.md`.
- Vanguard Follow Through now affects only the third light strike; focused probes confirmed the tested light/heavy damage behavior. Corsair Coat increases dodge travel speed by 20% without changing dodge duration or invulnerability.
- Nine regional FlowMusic WAV candidates are staged outside the project in `work/ashen_crown/music_sources/FlowMusic/`; they are not listened/mix/right-cleared or imported into runtime. Details and IDs are in `data/flowmusic_candidate_manifest_v140.md`.
- Three licensed Kenney asset trials are now packaged in isolated preview scenes: Westreach dock props, a Frostspine tower/fort, and Blackpine foliage/rocks. Scene/import checks pass, but the tower and close foliage look toy-like; none are in the playable world. CC0 license files and source notes are included. See `data/asset_trial_v140.md`, `data/asset_trials_v140_addendum.md`, and `data/asset_license_register_v140.md`.
- A playable pre-finale Vaelor encounter now follows High Crown testimony. The player can ask him to answer the witnesses or show winter readings. The readings choice is persisted and changes the finale introduction. The accountability branch, full Continue restoration, and visual framing still need review. See `data/vaelor_frostspine_encounter_v140.md`.
- The VFX pass adds a brief palette-tinted cast sigil and broken-crown impact flash using one licensed CC0 mask. The voice audit found no voiced cast dialogue; only short memory echoes exist. A scratch-VO workflow is documented, with no generated cast lines yet. See `data/vfx_feedback_pass_v140.md` and `data/voice_pipeline_review_v140.md`.
- Current v140 status is still prototype. The current land is about 0.375 km², terrain streaming is absent, and the 40–42 km²/roughly 100-hour targets are future scope. See `CHANGELOG_v140.md` and `data/production_readiness_v140.md`.

## Latest pass: v139 — volume calibration, skill/reward fixes, music brief

- Audio settings now reach true silence at zero across music, ambience, weather, effects, footsteps, memory voice, bell, and combat audio. Focused volume mapping and Godot startup checks passed.
- Vanguard's Heavy Hand now grants the +1 heavy-attack damage promised by its description; the focused runtime check confirmed 6→7 damage after learning it.
- Nessa now receives the Bellkeeper's Token promised in *Lanterns for the Lost*: the reward is her mother's kitchen spoon, recorded as Nessa's Kitchen Spoon.
- Added `data/music_production_brief_v139.md` with original region-by-region prompt seeds and loop/mix guidance. Flow Music generation/export and in-game review are underway; current generated tracks are not marked integrated until verified.
- Continue no longer records a new class-choice Chronicle entry or writes a partially restored save while loading. Manual/silent save schemas still match across 51 keys.
- See `CHANGELOG_v139.md` and `data/production_readiness_v139.md`.

## Previous pass: v138 — wildlife persistence, clean new journeys, and 100-hour scope

- Loaded saves now remove fauna already recorded as hunted; New Journey restores the full 52-animal set exactly once after clearing progress. The new-journey reset also returns the player to the default class, starter equipment, baseline consumables, and zeroed progression; the original seeded reset check passed 9 assertions; a follow-up source audit restored starter-coat ownership and cleared leftover mount/traversal state, then Godot parse/startup validation passed.
- The one-time Hollowborn cache is no longer created by ordinary enemy/fauna kills. Only defeating Hollowborn can spawn it; enemy gear/material rewards continue through their existing reward path.
- Road Resonance is now consumed by an eligible spell hit only; a melee hit preserves the promised next-spell mark.
- The Field Bestiary records temperament and hunted state; the Help / Field Manual describes the three behavior styles and optional hunting.
- Full release planning now targets about 100 completionist hours (90–110 working range), using roughly 100 main and 150 regional/side authored episodes plus optional exploration/mastery. This is future scope; the current project does not deliver that playtime.
- *The Elder Scrolls III: Morrowind* is recorded as a reference for authored regional identity, observation-led discovery, layered lore, and flexible class approaches, translated into Ashen Crown's original themes.
- Godot 4.8 import and bounded startup passed without recognized script errors. Focused checks passed 33 combat formula cases, 4 Road Resonance cases, 9 original seeded New Journey reset assertions (follow-up starter-coat and mount/traversal changes received parse/startup validation), the 52-fauna restore/reset check, 3 Hollowborn-cache eligibility cases, and prior environment probes. Audio teardown removed the previously reported 4 ObjectDB / 2 WAV shutdown references in its verbose 300-frame check; long interactive memory behavior is still unverified. Visual water review and full combat/ecology playtests remain open.
- See project `CHANGELOG_v138.md`, `data/playtime_scope_v138.md`, `data/campaign_architecture_v138.md`, and `data/production_readiness_v138.md`. The campaign architecture is a planning document, not implemented content.

## Latest pass: v137 — combat formulas, wildlife behavior, and coast polish

- Combat formula fixes: armor is applied before guard reduction; Spellweaver and Focused Impact damage bonuses now affect spell-origin hits only; reduced-cost attacks use their actual stamina cost for affordability. The fixed values were not broadly rebalanced.
- Road Resonance now only consumes its heavy-attack mark on a spell-origin hit. It previously could be consumed by any hit because a selected spell was treated as proof that the current event was a spell. Four targeted checks pass: melee preservation, valid spell consumption, expiry, and learned-skill requirement.
- The 52-entry fauna catalog now has passive, defensive/territorial, and aggressive responses. Wild kills can award modest regional materials and XP, persist as hunted, and do not yield humanoid gear; protected story animals stay safe.
- Help / Field Manual has a dedicated wildlife page explaining warning signs, optional hunting, field-note interaction, and regional rewards.
- Ground sampled 173 dressing placements, kept 330 coast rocks landward, reshaped four tide pools to follow ground, and added a lightweight animated sea shader.
- Checks: 33/33 deterministic combat assertions; focused fauna and environment probes passed; Godot 4.8 import and 300-frame startup passed. Latest validation log shows clean exits and no recognized script errors. Water/coast have not had an in-game visual review; longer interactive lifecycle remains unverified.
- Current ground footprint remains ~0.375 km²; all four terrain sectors load together and runtime streaming is absent. Combat balance, fauna feel, cleanup warnings, and long-session performance remain open.
- See project `CHANGELOG_v137.md`, `data/combat_balance_v137.md`, `data/design_rationale_and_balance_v137.md`, and `data/production_readiness_v137.md`.

## Latest pass: v136 — gear, Southwatch story, and Gullwatch route

- Gear now has a deliberate loop for three exercised examples: collect Millwarden Blade, Ashguard Mantle, and Veyron Heirloom without auto-equip; review owned weapons/armor and compare; then explicitly equip. Existing save fields remain compatible. Add the remaining catalogs and review the Equipment page in-game.
- Southwatch's Names Returned by the Tide asks the player to compare a wick-book, survivor account, and false wreck record, then choose how survivor identities are carried. Three outcomes persist and change Chronicle/codex, rewards, and follow-up dialogue. All three quest outcomes passed actual disk save/load, restoring flags/rewards/dialogue without duplicate payout; NPC approach and conversation pacing remain open.
- Gullwatch causeway stair, ferry gangplank, and Sea-Watch tower overlap were corrected; focused door/tread/quay/pier/plank/tower collider probes passed. Live walking/jumping and visuals remain open.
- Godot 4.8 editor scan and 300-frame startup pass. Full production is still far away: ~0.375 km² world, no streaming, and incomplete content/art/audio remain.

## Previous pass: v135 — boss reaction animations

- Added hit/death clips to the Root-Eater, Bell-Mire Bride, Kiln Warden, and Prince Vaelor GLBs. Godot import confirmed each rig has idle/walk/attack/hit/death; a runtime check played each death clip. Review poses and timing in-game before calling these final.
- The combined source includes v134's four sector-owned terrain meshes/colliders, choice-aware guardian aftermaths, and rapid-region ambience transition fix.
- Godot 4.8 editor scan and 300-frame startup pass. Boss pose review, streaming, large-map expansion, and full campaign remain open.

## Previous pass: v134 — map foundations and story/audio integration

- Split the existing mainland terrain surface/collider into four stable 512 m sectors with shared seam sampling. Existing terrain dimensions and collision remain the same; all four sectors are loaded together. This is ownership groundwork, not runtime streaming or a larger map.
- Regional guardian aftermaths now reflect persistent Greyfen, Cinderwatch, Blackpine, and Westreach choices, and their reactions enter the Chronicle.
- Rapid biome travel no longer lets a canceled ambience crossfade stop the newly selected region's bed. Five-region transition QA passed.
- Focused checks passed sector nodes/colliders and seam continuity, eight guardian outcome cases, and rapid ambience transitions. Full editor/import and 300-frame startup pass. Shutdown cleanup warnings remain.

## Previous pass: v133 — interior exit regression fix

- Fixed a return-placement bug that could bounce Kael straight back into the same room. Exits now return 4.5 m beyond the public side of the entry trigger at the sampled local ground height.
- A Godot 4.8 headless route harness exercised all 12 enterable rooms: door trigger, room and exit marker, exit proximity, E-key handler, and exterior return. All 12 passed. The test teleports to each door trigger, so physical approach through each building facade still needs a live movement check.
- The focused harness produced existing shutdown cleanup warnings (8 ObjectDB instances and 4 resources) but exited successfully. The normal project validation is recorded in `CHANGELOG_v133.md`.

## Previous pass: v132 — climbing, fauna assets, collision, and integrity review

- Added the Blackpine beacon ladder route, Kael's climb clip, a contextual tutorial, Field Manual entry, safe traversal save behavior, upper platform collision, and rope-splice clue. Focused checks passed climb/return, clue targeting, unchanged 3/3 evidence, XP/achievement, save/load, and fall recovery.
- Imported three selected animal models from the Quaternius 2021 CC0 pack: a Bull replacement for the Sunmere Longhorn plus new Dusk-Wool Alpaca and High Crown Wickrunner Husky. The catalog is now 52 named species with 19 bespoke skinned models. Godot QA passed rig/clip and world-actor attachment checks. The external models use material color factors rather than image textures; gameplay-distance visual review remains open. See `data/asset_license_register_v132.md`.
- Added and imported Tavin's rigged route-runner model. The asset is prepared for the designed later story arc, but the quest chain is not yet playable and he is not spawned in the opening.
- Greyfen/Cinderwatch homes now use sampled terrain height and collision-backed interior floors; eight house roots/floors passed runtime height and ray checks. Doorway feel, raised thresholds, furnishing overlap, and all other buildings remain to be checked interactively.
- Replaced spherical pickup placeholders with distinct phial/crystal/sword/mantle forms. This is visual polish only: some sample gear pickups still auto-equip. The full separation of loot ownership, comparison, and loadout choice remains planned.
- Added persisted Reduce Menu / Loading Fades under Settings / Calibration. The live title/calibration UI review fit in the game window; fine text reads small at the captured laptop-sized view.
- Fixed a Godot parse error in the Gullwatch city module that had blocked city initialization. Editor import and 300-frame startup now pass; v133 now also verifies the enter/exit transition flow for all 12 built interiors, while physical approach and quay-edge collision remain open.
- Updated the wildlife validator to cover the 52-record catalog and the three external assets. Added a prioritized gameplay recommendation matrix in `data/mechanics_adaptation_v132.md`.
- Antigravity opened to its sign-in welcome screen with no project loaded. The project has no Git history, so authorship of earlier edits cannot be determined. No Gemini/Antigravity-specific files or obvious backup artifacts were found.
- `data/project_integrity_audit_v132.md` preserves the exact integrity scan, fixed parse regression, verification results, and remaining collision concerns for the next contributor.
- Godot 4.8 editor parse/import, 300-frame startup, fauna integration, Tavin import, city initialization, and eight house-floor ray checks passed. Shutdown still reports four ObjectDB and two resource cleanup warnings.

## Current production priorities after v136

1. Continue the hands-on collision audit: test every reachable house/door, cellar, wall, bridge, ladder, shoreline, quarry shelf, mount and save/reload route. The recent floor probe checks rays/colliders but does not prove player movement feel.
2. Walk to each of the 12 tested door triggers in normal gameplay and verify its visible facade, threshold, collision, and street approach. The automated transition check does not confirm physical reachability; Gullwatch is not yet a completed city vertical slice.
3. Implement Tavin's first mission in its proper chapter gate and integrate his model only when the narrative earns his appearance. Preserve his voluntary disappearance and the three unresolved bell interpretations.
4. Build a true inventory/equipment loop: pickups grant ownership, journal compares stats/effects, class affinity filters equipment, and the player chooses weapon/armor/accessory slots. Do not let ordinary gear pickup silently replace a loadout.
5. Improve the starter region's visuals and the new imported fauna at normal camera distance; the current simple/blockout geometry and color-material animal models are prototypes, not the requested final art benchmark.
6. Turn the four sector-owned terrain pieces into bounded runtime streaming with distant silhouette LODs, region-owned persistent state, and a first authored long-distance corridor before broadening terrain. The present footprint is about 0.375 km²; the 40–42 km² working target remains a long-term goal requiring streaming and many authored regional batches.
7. Keep counts honest: 52 named fauna (19 bespoke models), 13 base enemy profiles, 567 item records including generated variants, and a 25-mission initial spine. These are not equivalent to 50 fully unique creature models, 150 bespoke enemies, 500 fully authored items, or 250 implemented quests.

## Latest pass: v131 — ensemble cast, regional ecology and story-state props

- Added authored skinned models for Sister Elowen, Magistrate Ysabet Rook, and Nessa, joining Mira and Sir Aldric. The opening now gives Nessa, Bram, Elowen, Aldric, and Mira distinct reactions to the bell and establishes two connected but unresolved mysteries: Tavin's chosen disappearance and Kael's missing census entry.
- Expanded the named wildlife catalog to 50 species, with 16 bespoke skinned animated models. Eight new species have original rigs, textures and idle/walk/run clips. Nearby fauna activity is capped at twelve actors for laptop performance.
- Added animated waterwheel, sluice, quarry lift, and beacon models that react to saved story choices. They currently provide visual state feedback; the lift does not transport the player and the sluice does not alter world passability.
- Added a stable 512 m sector catalog and connected it to region classification. This makes future spatial ownership/save keys practical, but does not yet create separate terrain scenes or load/unload sectors.
- Added `data/mira_brother_arc_tavin_v130.md`: a six-mission, 3–5 hour optional arc about route records and consent. Tavin is an active decision-maker, not a captive to rescue. The arc is a narrative design, not yet playable quest implementation.
- Godot 4.8 editor import and bounded 300-frame startup passed. Current normal-camera asset review and full interactive story/save regression remain in progress.

## Previous production priorities after v131

1. Complete the rendered review of the five story-character models and this opening, then fix any camera, scale, skinning, animation, subtitle, or sound transition problems found.
2. Complete a playable critical path with ground contact, solid structures, doors, cellar, dialogue, combat, inventory, save/load and one complete quest choice on a fresh save. Headless startup alone does not verify these flows.
3. Turn the Tavin narrative design into a small implemented quest batch, or explicitly mark which of its six missions are scheduled for later. Keep the campaign mystery and chronology aligned with `data/story_bible.md` and `data/voice_direction.md`.
4. Build the first region-owned streamed sector before broadening terrain. The present footprint is about 0.375 km²; the working 40–42 km² world target remains long-term and requires streaming and many authored regional batches.
5. Keep current content counts honest: 50 named fauna (16 bespoke models), 13 base enemy profiles, 567 item records including generated variants, and a 25-mission initial spine. These are not equivalent to 50 unique creatures, 150 bespoke enemies, 500 fully authored items, or a complete 250-quest campaign.

## Latest pass: v128 — land visibility and first-session layout

- Addressed the previous rendered review's blue-gray, water-like ground and the minimap/control-legend overlap as one connected first-session pass. Procedural terrain and the starting apron now have culling disabled, brighter ash-soil tint, and lighter/warmer distance fog; region haze remains but is less dense.
- Moved the minimap to the lower-right so it no longer sits beneath the tall quest panel. Hid the obsolete lower-left control plaque, which covered the map. Tutorial cards compact at shorter preview sizes, and the interaction/navigation/subtitle areas have been spaced apart. Empty subtitle plates are hidden until dialogue is shown.
- The earlier 990×557 review exposed these issues. Godot-rendered captures at 1280×720 and 990×557 now show textured land and clear separation between the lesson card and minimap. The full terrain/building collision and story playthrough reviews remain open.

## Latest pass: v127 — grounded cast and clear interaction feedback

- Raised shared procedural leg pivots so boot soles sit at the character root instead of clipping below flat floors. Ordinary residents now use a human-sized scale; Kael retains the slender lower silhouette.
- Added an ink-and-brass contextual E prompt that previews TALK, EXAMINE/INTERACT, or TAKE and names the target. The prompt calls the same target-selection method as E itself, and hides when paused, during the prologue, or with no available target.
- This pass established the issue in a rendered session: the land looked like a flat blue-gray sheet beneath raised roads/buildings, and small-window UI overlapped the map. The v128 pass addresses likely visual and layout causes; confirm in a fresh rendered session. Godot 4.8 editor scan and 300-frame headless startup passed after v128; the restricted runner still logs user:// and shutdown resource warnings.

## Latest pass: v126 — opening grounding and interaction assist

- Kael’s title/prologue spawn was about 0.24 m above the floor while physics was paused. Reduced it to 0.035 m for initial spawn and new journeys, and aligned the saved spawn/recovery height. Reduced Kael’s model scale to better fit the 1.8 m capsule and avoid an over-tall silhouette.
- E keeps the camera-center ray as its first choice, then can target a nearby visible NPC, pickup, or marked interaction object within the player’s view.
- Added an overworld below-ground recovery safeguard. It does not substitute for checking terrain, buildings, slopes, and interior floors in a normal play session.
- Skycraft is recorded as a high-level roadmap reference for lively towns, memorable recurring characters, and personality-rich quests. All Ashen Crown characters, story, lore, art, and writing remain original.
- The user still reports a missing-looking map and floating character. This batch corrects the known paused-opening height and improves the interaction affordance; map visibility and collision are unresolved review blockers.

## Latest pass: v125 — complete Veyron cellar story slice

- Expanded **A Bell Without a Hand** from a hatch-side reward into a complete small dungeon beat: dusk-bell gate, enterable cellar, readable inscription, three keepsakes, ordered rite, unique heirloom, lore/XP, and saved state. The room has a low family-chamber silhouette, textured stone/timber, collision-backed walls and steps, bronze marks, candlelight, and its own slow musical cue.
- The puzzle order is Hearth → Bell → Blank Name. Read the inscription first; an incorrect order resets the sequence, not quest progress. The Chronicle stores the clue and the quest record stores the outcome. The Veyron discovery links the household to the founding census refusal without making Kael's ancestry a claim to rule.
- The old outside pickup is removed. Existing saves with the hatch open now enter the new cellar and can complete the same reward path. The objective, in-room compass target, side-story status, and collection state follow the sequence.
- Godot 4.8 editor import/script parsing and 300-frame headless startup pass. Visual and interactive play, including exit/return, re-entry, pickup, and saving mid-quest, remain to be reviewed in a normal game session. Environment `user://` write and shutdown resource warnings are still present in this runner.

## Latest pass: v124 lesson placement refinement

- Live review of v123 showed its lower-right lesson card crowded the compass/objective row. v124 places the card on the upper-right side beneath the minimap, leaving the player center and bottom objective strip unobstructed.
- The card is 420 px wide with more vertical room for wrapping. Godot 4.8 editor/startup validation passed after v124. Live 990×557 preview shows the card clear of Kael and the objective strip, and F1 dismissal works. Still check native 1280×720, longer lessons, and other aspect ratios.

## Latest pass: v123 tutorial placement

- The live play preview showed the first-steps lesson card covering Kael and the center of the scene. Moved contextual lesson cards into a compact lower-right dock, retaining the lesson text, wrapping, F1 dismissal, and Field Manual access.
- The card is authored for the 1280×720 laptop target. Godot 4.8 editor scan and 300-frame startup pass after this change; the lower-right layout still needs a full-size visual check for wrapping and edge spacing, with a separate compact-window pass later.

## Latest pass: v122 clean prologue presentation

- Live Godot review found that the gameplay HUD remained visible over the opening cinematic. It obscured the subtitle plate and competed with the character shots.
- The full gameplay HUD canvas now hides while the opening runs and returns before the first-steps field lesson and normal play. Title-screen HUD suppression remains as before.
- The live preview verified that the HUD is absent at the opening and returns after Skip. Review full subtitle timing and natural completion next.

## Latest pass: v121 opening character framing

- Mira's two dialogue close-ups in the opening now derive camera position and focus from her live character transform. The camera approaches from her front, uses a restrained portrait lens, eases the lens back out, and returns to the wider shot. Her face and distinctive story props remain centered if her town position changes.
- Godot 4.8 editor import/script scan and 300-frame headless startup both exited successfully with no recognized script or parse errors. Godot still logs that this environment cannot write `user://` logs/snapshot storage, plus RichTextLabel and shutdown resource warnings.
- The runtime cinematic still needs a normal-window visual review for gaze, actor blocking, subtitle timing, and composition. This pass improves framing; it does not complete Mira's acting or the overall cinematic/art pass.

## Latest pass: v120 Mira visual identity

- Reworked Mira's shared procedural rig into a recognizable story-specific outfit: open cowl, auburn copper-tied braids, green-grey eyes, freckles, reed-work scarf and apron, bell-thread pin, and a small field book. Reduced her soldier-like metal guards.
- Added subtle sway to the braids and scarf on the existing NPC idle cycle. Her dialogue, model attachment points, shared locomotion rig, and story role remain intact.
- Added `project/data/character_visual_canon_v120.md` with the prop/clothing lore and the visual design rule for future major NPCs.
- Godot 4.8 import/script scan and 300-frame startup passed after v120. A 1280×720 live capture loaded the new outfit; the environment's user:// shader-cache restriction and the imperfect temporary camera framing mean Mira still needs review in the actual opening conversation/cinematic.
- Overall character art and Valdris architecture remain far from the target benchmark; continue with bespoke major cast and creature models, then improve the world lighting and street silhouettes.

## Latest pass: v119 ashland ground and starter apron

- Added a compact 512×512 tileable Valdris ash-soil texture and the standard-library generator `project/tools/make_ashen_ground.py` (173 KB output, no external API dependency).
- Reduced terrain texture frequency for calmer gameplay-distance readability. Rebuilt the starter apron as a UV-matched mesh with the same texture, tint, and world-scale coordinates as the terrain, removing the sharply different rectangular patch while preserving collision.
- Godot 4.8 import/script scan and 300-frame startup passed after v119. A 1280×720 renderer capture confirms the plaza blend. Valdris still needs a broader authored architecture and street-life pass.
- Godot cannot write user:// logs/snapshot/shader-cache files here. Editor and renderer warnings were environment-level; no recognized script errors occurred.

## Latest pass: v118 opening bell and ground check

- Replaced the Old Bell's sphere placeholder with a flared aged-bronze bell, rim, clapper, suspension loop, and visible crack. Its timber frame now has collision on the two posts and crossbeam, with stone feet; the brace details are visual-only.
- The interaction now gives the bell a short eased swing when rung, reinforcing the opening motif and matching the existing bell sound.
- A temporary runtime probe simulated leaving the title menu, then dropped Kael from above the terrain at four points. He settled within roughly 0.03 m of the sampled ground height at each point. The apparent frozen player in an earlier menu-only probe was intentional: the title pauses the game and disables player physics.
- Godot 4.8 import/script scan and 300-frame startup passed after v118 without recognized script errors. It still cannot write user:// logs/snapshots here; the editor displayed a RichTextLabel image warning and shutdown emitted resource cleanup warnings.
- A close 1280×720 renderer capture confirmed the bell frame is visible in the village. The wider ground and architecture are still rough; this is one authored landmark pass, not a full world art solution.

## Latest pass: v117 title presentation

- Reduced the title-screen full-screen shade from 0.76 to 0.48 so Valdris remains visible behind the centered ink-and-brass menu. Fresh 1280×720 capture confirms the menu composition and reveals more of Kael and the live settlement.
- The capture also confirms a serious remaining art gap: the starter-town facades, ground surface, and several props still look like blockout geometry. Continue with authored Valdris architecture, more distinctive silhouettes/materials, street activity, and more deliberate lighting rather than treating this menu polish as a world-art solution.
- v116 adjusted ambient fill and contrast; the capture was performed at 124 frames / 60 FPS. This is a render capture only, not a gameplay performance result.
- User's flexible story ballpark remains ~100 main-story and ~150 regional/side stories. Keep these as an authored scope target, not a delivered count.
- Godot 4.8 import/script scan and 300-frame startup passed after v117 with no recognized script errors. Godot could not write its `user://` log/snapshot directory; it printed a RichTextLabel image warning. The 124-frame movie capture completed but exited with resource-cleanup warnings.
- Package the validated source with these continuation notes and the master tracker.

## Latest pass: v116 material readability

- Increased minimum and maximum ambient fill while gently reducing contrast, aiming to keep people and materials readable under roofs and in weather. Review regions at day and night before making a stronger art-direction change.
- v115 title-screen work still hides gameplay HUD/minimap/coin layers while the title is open and reveals the live region behind the menu.

## Latest pass: v115 title screen

- Hid the gameplay HUD/minimap/coin UI while title menu is open; restore it when leaving the menu into play. Reduced title shade to reveal more of Valdris behind the menu while retaining panel contrast.
- Campaign scope adjusted from the user's latest direction to about 100 main-story missions and 150 regional/side stories as a flexible ~250 quest target. The detailed consolidated history and requirements live in `outputs/The_Ashen_Crown_Master_Development_Tracker.md` and are also included in the archive as `MASTER_DEVELOPMENT_TRACKER.md`.
- Temporary QA captures are removed from the project after use. Validate v115 and package before delivery.

## Latest pass: v114 title-screen atmosphere and campaign scale

- Reduced title-screen shade opacity to reveal the live Valdris scene behind the centered menu. This helps the opening feel like a window into the fantasy world rather than a dark blank screen while preserving the parchment/brass panel contrast.
- Added `data/campaign_scope_v113.md`: target about 250 substantial missions as a flexible ballpark—around 100 main story and 150 regional/side stories—for the target map and 70+ hour completionist goal. The previous 25-mission outline is an early seed, not a finished campaign.
- The v114 title/menu capture and Godot validation are in progress.

## Latest pass: v113 interface readability and identity

- Applied the broken-crown / bell ink-and-brass visual language more consistently across the gameplay HUD, tutorials, menus, and calibration screens.
- Enlarged the HUD panel and typography, made vitality/Aether/stamina bars show percentages, improved objective/equipment text, and moved control hints into a fixed lower-left strip above the minimap to avoid collision with a growing side-quest list.
- Settings sliders now have live values/units (camera distance, FOV, volume percentages, subtitle pixels, mouse sensitivity). The pause footer shows the current region.
- Consolidated the HUD header, location plate, pause location, chart, and minimap around the same ten-region resolver; indoor rooms continue to use their exterior location.
- Godot 4.8 import/script parsing and 300-frame startup passed for v113. Renderer captures at 1280×720 confirmed the larger HUD, percentage bars, objective/control separation, minimap, and settings readouts fit. Smaller resolutions and longest multi-quest text states still need checks.
- Honest visual finding: the game still has bare-looking expanses and blockout-like distant buildings around the starting view. That is now explicitly the next world-art target: authored Valdris facades and street props, stronger light/material read, and lived-in activity tied to the opening story.
- Files: `scripts/world.gd`, `scripts/retro_ui.gd`, `project.godot`, `CHANGELOG_v113.md`.

## Latest pass: v112 region context and visual review

- Ran the current project as v111 and reviewed it in-game. The previously open editor was a stale v107 session; a separate current-build window showed v111 and active gameplay.
- The interior-to-overworld transition worked, but the HUD labeled a Cinderwatch interior as Valdris because every room shares an off-map coordinate. The map/minimap had the same context issue. Fixed these displays to read the saved exterior doorway position; the HUD now uses the same ten-region resolver as music and encounters, and Cinderwatch uses the chart's Iron March name.
- The v111 scale change is active: ordinary human models use 82% visual height and the camera pivot sits at 1.42. The model art still reads as prototype quality. Continue checking characters against doors/props and replace procedural assets that dominate important scenes.
- Godot 4.8 validation and archive integrity are being rerun for v112.

## Latest pass: v111 proportion and project identity

- The user asked that Kael and the surrounding world read in proportion, and that new work remain connected to the game's setting and purpose. The review found the Godot project itself still identified as v107 even though its README/package described v110; the project title and description are now synchronized to v111 and to the actual central Heartfire story.
- Scaled ordinary human character visuals (Kael, residents, human-shaped enemies) to 82% height while retaining existing width/depth, kept non-human silhouettes at their authored sizes, and lowered the third-person camera pivot from 1.58 to 1.42 world units.
- This was a measurement-led first correction, not a completed art audit. Visual review should verify door clearance/readability, mounted and combat camera framing, weapon grip, and large-boss scale. Compare human characters, doorways, furniture, stairs, and mounts as a consistent set.
- Godot 4.8 import/script parsing and 300-frame startup passed after this change. The desktop editor window previously observed was still showing v107; visual checks should target the current `work/ashen_crown/project` or the v111 archive.

## Latest pass: v110 first skinned Kael asset

- Added an original low-poly skinned GLB for Kael, with his white hair, midnight courier coat, burgundy scarf, silver trim, moonstone clasp, and satchel. A named 20-joint skeleton deforms the mesh; idle, walk, run, jump, guard, dodge, attack, heavy attack, cast, hit, stagger, and death clips are selected from live player state.
- Added `tools/make_kael_model.py` to regenerate `characters/kael_whitewake.glb` using only Python's standard library. The existing procedural model remains available if the imported scene/AnimationPlayer fails and retains weapon attachment points.
- Fixed animation priority so airborne movement selects jump instead of run/walk.
- Godot 4.8 asset import/script scan and 300-frame startup passed with no recognized script/startup errors. The restricted user-data paths still print `user://` log/snapshot errors; editor startup printed a RichTextLabel image-display warning. These did not fail validation.
- No in-game visual review was performed. Check face readability, coat/scarf silhouette, foot contact, animation blends, hit/death poses, and weapon placement at the normal third-person camera distance. This first skinned hero asset is an interim step; the other cast, creatures, and bosses still need dedicated skinned models and purposeful animation.
- New playtest feedback: Kael read too tall against the world. The following v111 pass applies a shared human scale and camera adjustment; visually verify the result in the current project before treating proportions as final.
- Files: `characters/kael_whitewake.glb`, `tools/make_kael_model.py`, `scripts/world.gd`, `CHANGELOG_v110.md`, `README.md`.

## Latest pass: v109 protagonist and Vesper character art

- Answer to the playtest concern: the game still uses code-built rigid-piece human models and lightweight keyframed rigs. They are not the finished character assets, so the rough, toy-like read is expected at this stage.
- Slimmed Kael's coat/core silhouette with a tapered torso mesh, narrower chest layers and reduced pauldron bulk, keeping the current skeleton offsets. Fixed static-part binding so the torso stays on the spine.
- Created three original, tileable 96×96 fabric textures with a no-dependency generator. Ilyra, Noll and Sella now have separate cloth patterns and role-specific accessories/face accents.
- Godot 4.8 import/script parsing and 300-frame startup passed without recognized script errors. The `user://` sandbox warnings and forced-exit cleanup warnings remain. Review the model at play distance in-game; this pass is still an interim art improvement, not final character modeling or animation.
- Files: `scripts/world.gd`, `tools/make_character_textures.py`, `textures/ilyra_saltglass_weave.png`, `textures/noll_boatwright_wool.png`, `textures/sella_springkeeper_linen.png`, `CHANGELOG_v109.md`.

## Latest pass: v108 Vesper Strand and scale check

- Added a tenth, story-gated outer region reached by a causeway from High Crown. The route opens when the seven testimonies unseal the First Door; its tide gate, separate ground collider, shore cliffs, NPC movement, fauna, mounts, interiors and saved player position all use the region's actual ground height.
- Added Ilyra Venn, Noll Fen and Sella Marr, two enterable homes, saltglass formations, a warm spring, a tide-listening chamber, two local animal types, ten-region map/minimap state, and a Vesper-specific score, ambience bed and fog palette.
- Added **A Name Returned Twice**, a story quest about two unrelated recordings that preserve the same refrain. The player investigates both the recordings and the saltglass inscription before choosing whether the originals remain private or a wordless version may travel. The resolution updates dialogue, Chronicle, XP, a unique armor piece, achievement and saved flags.
- Added region and quest markers that appear as the tide route and clue trail become available. Revised the Long Road achievement to cover all ten regions.
- Godot 4.8 editor import/script parsing and 300-frame headless startup passed without recognized script errors. `user://` log and snapshot restrictions still emit sandbox warnings; resource cleanup warnings remain on forced headless exit. The new branch, interiors, collisions, map presentation and save/load behavior still need an interactive pass.
- The added reach is still small and does not meet the GTA: San Andreas scale target. The prototype remains around 0.4 km² by the existing estimate; the long-term target remains roughly 36 km² or larger, with a streamed, authored regional layout suitable for a laptop.
- Files: `scripts/world.gd`, `scripts/expansion_v40.gd`, `scripts/player.gd`, `tools/make_audio_assets.py`, `tools/make_ambience_assets.py`, `audio/music_vesper.wav`, `audio/ambience_vesper.wav`, `CHANGELOG_v108.md`.

## Latest pass: v107 first-ring travel scale

- Moved Greyfen and Cinderwatch 55 world units farther from Valdris, raising Cinderwatch onto the east escarpment. Moved the first Blackpine forest band 20 units farther north. New curved roads now run roughly 150 units to the first-ring settlements; the northern path continues into the forest rise.
- Applied terrain-height corrections to moved nodes, including houses, collision, NPCs, story objects, wildlife, and interiors. Updated map anchors, encounter/audio regions, merchant positions, and the Cinderwatch guard patrol.
- Added save version 18 migration for older player, interior-return, and loot positions in the moved areas.
- Godot 4.8 import/script parsing and 300-frame startup passed with no recognized script errors. Interactive review of slopes, road endpoints, interiors, and old-save migration is still required. The island footprint itself remains a compact prototype; this pass improves local spacing ahead of the larger map expansion.
- Files: `scripts/world.gd`, `scripts/expansion_v40.gd`, `CHANGELOG_v107.md`, `README.md`, `project.godot`.

## Next scale direction

The user has authorized adding more cities, towns, and biomes as the story needs. Treat the existing nine-region island as a campaign foundation, not a map cap. The next expansion should be a coherent, story-unlocked sector with its own settlement silhouettes, local cast, wildlife, travel landmark, interior/dungeon, music identity, quest arc, and purpose-built encounter. Add it only with an authored route and laptop-friendly detail budget; avoid empty land. The v107 work widens today's first travel ring but does not increase the overall island footprint to the long-term goal.

## Latest pass: v106 Blackpine story arc

- Expanded The Last Watch from a three-item hand-in into a required evidence trail: investigate the cut signal rope, read the watch ledger, and hear Sable's account after starting the quest with Cael.
- The evidence preserves ambiguity. A false all-clear drew Crown riders into Blackpine; the sentries disobeyed Cael's silence order and warned the valley, while their signal also exposed living homes. Cael signed the order and remains accountable without being reduced to a simple villain.
- Three recovered sigils and all three accounts unlock a choice: relight the beacon toward the open road, or retire it and keep the names within the families. Dialogue, Chronicle entries, objectives, beacon lighting, achievement, XP, and armor ownership reflect the resolution.
- The lantern lens and point light follow the saved outcome. Legacy saves where the earlier version restored the bell preserve that audible ending.
- Godot 4.8 import/script parsing and 300-frame startup passed with no recognized script errors. Sandbox log and safe-save warnings remain; quest choice and save/load still need interactive review.
- Files: `scripts/world.gd`, `CHANGELOG_v106.md`, `README.md`, `project.godot`.

## Latest pass: v105 settlement and interface polish

- Reworked the Valdris cottage positions and house proportions so homes no longer repeat as two even rows. Greyfen and Cinderwatch homes now sit in more staggered clusters around the existing paths and landmarks.
- Added four re-usable but visibly distinct house families: porch cottage, tall gable, shop awning with a subtly swaying sign, and annexed workroom. Region-specific wall textures now distinguish Greyfen's moss-worn stone palette from Cinderwatch's iron-dark quarry palette; Valdris keeps its plaster and timber look.
- Created an original broken-crown / bell insignia in `textures/ui_ashen_sigil.svg`, carried it through title, pause, loading, settings, help, HUD, and journal surfaces, tightened the shared ink-and-brass frame style, added menu fade-ins, and made the journal content scroll.
- Godot 4.8 editor import/script scan and 300-frame startup passed. Sandbox `user://` log/snapshot creation warnings and the known forced-exit object/resource warnings remain. This build still needs an interactive visual review of shop/home clearances, UI fit, and the new sign movement.
- External assets were not needed for this pass. Any later downloaded asset must be free to use, openly licensed, and documented with its license and attribution.
- Files: `scripts/world.gd`, `scripts/retro_ui.gd`, `textures/ui_ashen_sigil.svg`, `project.godot`, `README.md`, `CHANGELOG_v105.md`.

## Latest pass: v104 cinematic refinement

- Replaced hard opening-scene camera cuts with eased camera and focus movement, deliberate holds, and caption fades using the established iron-and-parchment interface style.
- Improved dialogue staging by triggering Nessa, Mira, and Kael's gestures before their respective shots.
- Added Esc / Space / Enter fast-forward, preserving the normal end-of-cinematic cleanup, player camera restoration, chapter card, objective, and save initialization.
- Added a generated slow prologue score cue. The scene guards against biome music overrides and crossfades back to Valdris when control returns.
- Godot 4.8 editor import/script parsing and 300-frame headless startup passed without script errors. User-data log/snapshot write warnings and forced-exit resource warnings remain in this sandbox; interactive framing, skip, audio, and save/load checks remain to do.
- Files: `scripts/world.gd`, `tools/make_audio_assets.py`, `audio/music_prologue.wav`, `project.godot`, `README.md`, `CHANGELOG_v104.md`.

## Current snapshot

- Project: Godot 4.8, Compatibility renderer, `project/project.godot` inside the archive.
- Downloadable archive: `The_Ashen_Crown_Current_Program.zip` (about 33 MiB compressed for v108; still below the user's 500 MB–2 GB content target because much of the current world uses generated/procedural assets).
- This is a playable work in progress, not a finished game. The current landmass is about 0.4 km² against the long-term 36 km² goal. Most character, creature, and prop art remains procedural and below the requested GTA: San Andreas / Vice City era presentation target.
- The archive contains the game's current project and a relocatable Windows launcher. The launcher expects the Godot 4.8 executable at `%USERPROFILE%\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64.exe`; edit the launcher if Godot is installed elsewhere.

## Work completed in this pass

- Added contextual, one-time field lessons for the opening controls, combat, investigation, leveling, Aether, interiors, mounts, and the regional chart. Their seen flags use the existing `world_flags` save data.
- Kept Help / Field Manual reachable from title and pause menus for replaying system explanations.
- Added Crownscar as the ninth chart region. Its location is marked as sealed and omitted from the minimap until the four-testimony story gate opens. The map and current-region label recognize it after entry.
- Shortened the HUD control hint and raised the tutorial card to reduce overlap with objective navigation and subtitles.
- Added nine original low-cost regional ambience loops and one rain loop. Regional beds crossfade on travel and use the effects-volume control. `tools/make_ambience_assets.py` regenerates these WAVs.
- Added `tools/package_project.py` to rebuild the current ZIP, including the playtest README, this vision handoff, continuation notes, and launcher.
- Updated the main README and v96 changelog to document the build honestly.

## Files changed

- `scripts/world.gd` — tutorial UI/flags, compact HUD key hint, regional ambience crossfades, rain layer, effects-volume integration.
- `scripts/expansion_v40.gd` — mount and chart lessons, Crownscar chart/minimap data and gate display.
- `scripts/retro_ui.gd` — exploration help describes the current eight-open plus one-gated region layout.
- `audio/ambience_*.wav` and `tools/make_ambience_assets.py` — original procedural atmosphere loops and their generator.
- `README.md`, `CHANGELOG_v96.md`, `project.godot` — current scope and region description.
- `tools/package_project.py` — reproducible archive packaging.

## Validation and limits

- Godot 4.8 headless editor import/script parsing passed after the latest changes.
- A bounded headless game startup exited with code 0 and no script errors, but Godot logged four ObjectDB instances and two resources still in use when the process was forcibly stopped. This is not an interactive certification.
- ZIP integrity was checked after packaging. No full visual/audio playtest, save/load regression, or campaign playthrough was performed.
- Listen for loop seams and verify ambience level in every biome and in rain. Check that the effects slider updates these beds while paused.
- Visually review the 1280×720 HUD, tutorial card, map lock marker, and discovered-region count. Confirm they still fit at alternate resolutions and compact display mode.

## Recommended next actions

1. Extract the archive and launch through `The_Ashen_Crown_Playtest.bat`, or open `project/project.godot` from Godot Project Manager.
2. Start a new game and inspect tutorials in sequence. Check first combat, spell unlock, level-up, interior transition, mount interaction, map close, and Help replay.
3. Listen to all regional ambience loops and rain at several effects settings. Correct balance or loop artifacts from actual listening.
4. Test the full Chapter I path and one save/load cycle; then test the four-testimony Crownscar gate. Keep old saves working.
5. Establish a style guide and replace Kael's procedural segments with an authored low-poly model and animation set, then make the story cast and bosses distinctive.
6. Design the larger connected world and streaming plan before scaling the current terrain. Keep the low-end laptop target measurable.
7. Expand quests and items with authored effects and consequences. Report actual unique implementations separately from generated affix combinations.
8. Apply the Calamity-style expansion lesson without copying its content: design opt-in late-game challenge chains, altered regional encounters, bosses with teachable mechanics, and unique build rewards that add lore and replay value. Keep the base ending complete and avoid difficulty via health inflation alone.
9. Build the next music/story pass around a scene-aware regional motif system: let a small original theme transform between travel, discovery, danger, and aftermath, then listen to the transitions in-game.
8. Play the opening in windowed and fullscreen modes. Confirm the camera framing, caption placement, skip path, and score transition by ear; revise timing only after this review.

See `The_Ashen_Crown_Vision_and_Development_Handoff.md` for the complete player vision and scope targets.
