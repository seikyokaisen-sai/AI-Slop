# Production Handoff and Required Reading — v142 baseline, updated v144

This is the persistent handoff note for future development sessions. Read the source Markdown files in the order below before changing content, scope, or major systems. Treat them as the active production plan, not as proof that proposed features exist in the playable build.

## v143 terrain-streaming handoff

The runtime terrain foundation is in `scripts/world_terrain_streamer.gd`; `scripts/world.gd` owns its lifetime and exposes `_streamed_terrain_height(x, z)` / `_streamed_terrain_normal_at(x, z)`. `scenes/thatchmere_corridor.tscn` uses that API for its approximately 750 m causeway, settlement structures and tollhouse interior. The streamer creates sectors in a 3×3 Chebyshev radius around the player (maximum nine), one new tile per frame, and frees distant generated sectors. Active generated collision uses sampled HeightMapShape3D data. Thatchmere at (-1100,-300) is sector `eld_mainland/w03_n01`; the causeway endpoint (-980,-300) lies in `eld_mainland/w02_n01`. Both samples are land above water. Briar March is classified for x[-1536,-512), z[-512,0); the legacy-shore approach near (-240,-180) is still Westreach, an intentional transition that needs explicit map/biome edge verification.

The original four authored sector meshes/collisions and their samples remain exact. They are hidden and collision-disabled when farther than 512 m from the old terrain envelope and restored on return; they remain resident to avoid rebuilding any legacy geometry. Generated terrain is clipped outside the legacy envelope with a 6 m guard. The zero-anchored 9×9 planned grid spans [-2048,2560) on both axes and is centered at +256 m; `origin_x/origin_z` remain the sector-ID anchor at (0,0), while `planned_min_x/planned_min_z` state the spatial bounds. Preserve IDs unless a deliberate migration is planned. The 21.76 km² figure is only the sum of the mainland and two island envelopes, not unique walkable land: Crownscar and Vesper's current envelopes overlap the mainland bounds and must be repositioned or masked in the future spatial contract. Briar March is the first authored extension; full acreage and regionally streamed props/NPCs/ecology remain incomplete. Existing towns remain in prototype coordinates; do not scale or relocate them until a spatial placement sheet and old-save migration are reviewed.

Fail-fast checks:

- `Godot_v4.8-stable_win64_console.exe --headless --path . --script work/qa_terrain_streaming_v143.gd` — runtime radius, load/unload, Thatchmere collision, player settling/movement, actual shared mesh edges, legacy hide/restore, and clipping.
- `Godot_v4.8-stable_win64_console.exe --headless --path . --script work/qa_thatchmere_route_v143.gd` — all 94 causeway collision segments plus seven real-player waypoint settles and sector residency. This is not a continuous physical walk.
- `Godot_v4.8-stable_win64_console.exe --headless --path . --script work/qa_thatchmere_continuous_walk_v144.gd` — full-rate player-controller traversal across the causeway, ground contact, and streaming boundary. A full route pass is required; waypoint teleports do not substitute.
- `Godot_v4.8-stable_win64_console.exe --headless --path . --script work/qa_creative_test_console_v144.gd` — F8 sandbox commands, flight restore, region/item tools, bounded Parish skip, and suppression of autosave/manual/recovery writes.
- `Godot_v4.8-stable_win64_console.exe --headless --path . --script work/qa_contextual_mantle_v144.gd` — low-fence mantle, high/blocked obstacle refusal, grounded return/save position, mounted mantle exclusion, bounded ground-mount hop, cooldown, and Galestrider exclusion.
- `Godot_v4.8-stable_win64_console.exe --headless --path . --script work/qa_terrain_cache_v142.gd` — legacy vertex/normal/collision parity and four sector IDs.
- `Godot_v4.8-stable_win64_console.exe --headless --path . --script work/qa_thatchmere_world_integration_v143.gd` — main-world interaction dispatch, rumor, Journal, gated investigation, choices, reward/achievement, save/reload, recovery regrant and New Journey reset.
- `Godot_v4.8-stable_win64_console.exe --headless --path . --script work/qa_briar_region_audio_v143.gd` and `work/qa_downloaded_region_music_v143.gd` — Briar mix and the nine supplied regional themes with full-stream loop frames.
- `Godot_v4.8-stable_win64_console.exe --headless --path . --scene res://scenes/thatchmere_corridor_qa.tscn` — standalone corridor scene/story harness.
- Godot editor scan and headless main-scene boot must remain clean.

## Required reading order for every new development batch

1. [`production_baseline_v142.md`](production_baseline_v142.md) — vision, canon rules, user commitments, scope locks, purpose test, systems, and production gates.
2. [`production_readiness_v142.md`](production_readiness_v142.md) — factual current state, prototype gaps, save blocker, and unverified areas.
3. [`prototype_gap_audit_v142.md`](prototype_gap_audit_v142.md) — source-inspected dependency order and current code-level risks.
4. [`world_spatial_contract_v144.md`](world_spatial_contract_v144.md) — region/route topology, honest acreage accounting, old-save migration gates, and the rules for expanding without moving towns prematurely.
5. [`plan_consistency_register_v142.md`](plan_consistency_register_v142.md) — resolved aliases and remaining decisions to settle before scaling content.
6. [`open_world_rpg_systems_audit_v142.md`](open_world_rpg_systems_audit_v142.md) — finite audit of required, optional, and deliberately skipped open-world systems.
7. Read the relevant implementation plan for the batch: cast/quest, combat/bestiary/equipment, flora/recipes, world/art/audio, UI/cinematics, resource rights, or music prompts.
8. Check `README.md`, current code, and the canon/source file named in the plan. Update the readiness snapshot and relevant ledger after completing work.

## v144 traversal notes

`CHANGELOG_v144_traversal_and_tools.md` records the bounded human mantle and ground-mount hop implementation and its scope limits. The mount remains a visual companion to the player collision capsule, not a complete mount physics system. Ground-mount route fit, steep-slope refusal, interiors, safe dismounts and authored mount animation are still production gates. The Galestrider remains a separate low-glide prototype and does not receive the ground hop or human mantle.

## Platform and test workflow

- **PC/Desktop only:** keyboard and mouse are the release input target, including the user's low-end laptop. Xbox/PlayStation ports, console certification and physical gamepad compatibility are out of scope. Existing controller bindings are optional PC convenience only; do not spend production time expanding them.
- **Do not replay the campaign just to reach a test state.** In a running game, open the F8 Creative Test Console and use `FLIGHT`, `RESTORE`, `WARP <region>`, `GIVE <item_id> [count]`, `SKIP PARISH`, or `SKIP SPARE`. Cheat changes are session-only and all save paths remain suppressed once a cheat is used.
- Launch a fresh scene only for focused clean-start, save/load, migration, quest idempotence and regression harnesses that need an isolated state. This is not a required full campaign replay. See `data/creative_test_console_v145.md`.

## Locked user direction

- Dark fantasy; stylized early-2000s 3D craft; authored detail and expressive animation; no Roblox-like block-only look; low-end laptop must remain viable.
- 20–25 km² connected, content-dense world, with far-apart settlements, named biome corridors, cities/towns, mega-structures, interiors, useful underground areas, elevation, solid collision, and purposeful open spaces.
- **No fast travel or map teleport.** All journeys remain physical; mounts, ferries, roads, bridges, lifts, shelters, and route improvements are authored travel rather than skipped geography.
- Deep coherent main story, memorable ensemble cast, novel-like arcs, iconic playable opening, substantial varied quests, meaningful consequences, and memorable villains/bosses. Kael and Mira are co-leads; supporting characters need their own choices, scenes, and callbacks.
- Six classes, skills, spells, weapons, armor, accessories, achievements, 500+ useful item records, 50+ wildlife species, 150+ distinct combat enemy archetypes including bosses, about 100 main missions/150 substantial regional side episodes, and roughly 100 completionist hours are **targets, not current implementation claims**.
- Every substantial quest has a fitting reward or consequence. Enemy-specific randomized loot is allowed and should create surprise; story keys, boss signatures, and essential builds remain guaranteed, with no farming gate.
- About 30 named regional flora species are proposed, roughly 20–24 harvestable. Gathered plants feed recipes, remedies, crafting, field knowledge, or quests; no mandatory repeat farming.
- Two light, slow survival meters: **Provisions** (food/water) and **Exposure** (severe weather). Items, recipes, gear, shelters, and inns help; empty meters cause mild recoverable penalties only. No constant health drain, death, softlocks, durability, mount upkeep, rent, or mandatory sleep. Provide a Relaxed pressure option.
- Important characters, enemies, bosses, fauna, and interactable props need complete purpose-fit animation/AI states, not an idle-only model. Keep distant AI simple and local simulation bounded for laptop performance.
- Original cohesive music per biome/town/story/boss moment; SFX, emotional VO, readable VFX, intentional cinematography; proper redesigned HUD/title menu, accessibility/settings/calibration, Field Manual/help, loading/saving.
- Every addition must have a definite player-facing purpose (story/character, ecology/culture, navigation, mechanic, build choice, atmosphere, or response). If not, remove or redesign it.

## Current production order

1. Finish route-scale review of Briar: run the legacy approach to hamlet and back, verify grounded travel over the full causeway and sector/audio boundaries, save at approach/hamlet/far side, inspect the interior and cast at game camera scale, listen to the new tracks, and confirm choice/return state. Automated scene, collision, save, and audio checks pass; manual movement and subjective visual/audio review remain open.
2. Before moving existing settlements, lock a spatial placement sheet (region extents, district footprints, route graph, travel-time targets, elevation bands) and a coordinate-based old-save migration. The current towns stay in prototype coordinates until that contract is tested on a project copy.
3. Extend streaming from terrain to locally owned roads, landmarks, NPCs, and fauna, then finish one city district and measure laptop memory, frame time, and transition hitches.
4. Continue the title/menu/HUD and settings review at laptop and small-window sizes; current viewport harnesses check 640×480, 800×600, 960×540, and 1280×720. Combat HUD, Journal/shop/dialog keyboard/mouse navigation, remapping, and final visual review still need work. Console/gamepad certification is out of scope.
5. Keep stable data/ID ledgers for story, cast agency, missions/rewards, regions/biomes/settlements, items/recipes/loot, fauna/enemies/bosses/AI/animations, dialogue/audio/VFX, settings, and save flags.
6. Broaden collision and traversal review across water edges, slopes, doors, ladders, camera, fall recovery, and interiors; selected surfaces/rooms already pass automated checks, but the whole world has not been walked.
7. Only then scale to other map sectors and story arcs; keep every batch coherent and update this handoff with verified implementation status.

## Latest playtest record — v142

- Automated opening-slice simulation passed through the New Journey menu action and cinematic Skip, Mira's trust choice, four-hit Hollowborn combat/cache, Memory Seal, return to Mira, and truth choice. Separate state-driven checks cover Aldric's gate, class unlocks, and recovery reload with choices/objective restored. This is still a narrow slice, not a full campaign navigation/combat playthrough.
- The simulation exposed contradictory pre-choice dialogue telling Kael to hide evidence before offering a public-disclosure option. The line now tees up the decision without choosing for the player.
- The fresh-game opening was checked through Mira's actual camera target selection, interaction prompt, and player interaction method. It advances the objective and opens the trust choice. The later campaign flow remains state-driven rather than a full navigated playthrough.
- A continuous input walk from spawn carried Kael about 19.5 metres to Mira in 240 physics frames without leaving the ground; facing her produced the talk target/prompt, and E advanced the quest into the trust choice.
- The first Hollowborn combat was run through the bound attack action and melee damage/death path. Its first hit no longer ends the fight; four light strikes complete it, drop the one-time cache, and update the objective. Combo cadence, enemy tells, guard/dodge response, and combat animation timing still need a runtime pass.
- Follow-up combat audit passed the three-step combo (3/4/5 damage), neutral retreat dodge (3.59 metres away without damage), and late-wind-up frontal parry. Parry now clears the stored wind-up and warning, then holds a readable attacker recovery beat across later AI frames.
- New Journey's authored cinematic and Skip route were run; skip returns the player camera, HUD, and controls in under five seconds and preserves the opening objective/flag. This confirms control flow only; camera framing and performance/music remain visually and aurally unapproved.
- Ground-contact simulation measured Kael's imported model bottom 0.0144 units above the player-body ground origin. A 60-physics-frame forward input moved 4.55 units and ended grounded.
- King’s Span was a walkable-looking raised deck with no colliders. Collision has been added to its deck/support geometry; a ray probe confirmed contact with the deck top.
- Provisions/Exposure are now implemented as slow, reversible field meters with four supplies, regional weather exposure, shelter recovery, a Relaxed setting, and no health drain. Seven automated checks passed, including recovery persistence and migration defaults for an older save; economy balance over longer play remains open.
- HUD layout and Help lesson topics pass bounds at 640×480, 800×600, 960×540, and 1280×720, including low-meter bars, the four supply buttons, and the relaxed setting. The first lesson now clears the narrow HUD and subtitle lane while route and interaction cues are temporarily hidden.
- Beyond-opening progression checks cover the first class/skill/equipment decisions, Crownscar opening at four testimonies, and Tavin's later route-story reward. A previously unawarded Ashen Step spell now unlocks and records its flag when Tavin resolves his docket story.
- Crownscar's Chapter III sequence now receives the typed string array expected by its director. Regional music/ambience routing resolves all configured states and passes interior, dungeon score, combat layer, and rapid crossfade checks; subjective listening/mix approval is still open.
- Manual save restore in a live scene restores one isolated slot's story state and safehouse exterior position without touching recovery state.
- Safehouse save-point construction now works in all six authored refuge rooms. An earlier QA helper's inferred-type error was fixed, and the rerun passed.
- The opening QA harnesses redirect recovery writes to per-test files and remove them after a successful run. The manual Chronicle slots are not touched by these opening simulations.
- Title/menu and in-game HUD were inspected in the running game. The UI hierarchy is improved, but the world still has obvious blockout/terrain-dressing areas and model/material scale inconsistencies. Do not report this prototype as near production.
- The later progression simulation remains state-driven: it validates quest flags, choices, class/skill/equipment, gates, a spell reward, and recovery serialization, not cinematic pacing or full mission navigation. Do not describe this slice as a complete-game playtest.
- The Heartfire resolution now has three distinct staged epilogues. Isolated live-scene tests pass for each ending's speaker cast, skip/control return, actor restoration, visible memorial rebuild after recovery load, and replay after an interrupted unseen epilogue. This is an ending-presentation slice, not a test of the full journey into the final arena.
- Greyfen Causeway route QA now completes all seven west-to-east waypoints over 982 physics frames while grounded. The former raised slab faces and ferry landing obstruction were removed from the walking line.
- The Widow's Tide Orrery is a new climbable, collision-backed Gullwatch lookout. Its clue, climb, descent, and adjoining quay route pass isolated simulation.
- Terrain startup now reuses the existing sampled height/normal grid without changing resolution, bounds, coastline, terrain collision, or sector layout. Analytic height and collision comparisons pass; terrain-only headless construction averaged 4.97 s before and 2.76 s after. v143 now adds bounded runtime generation of nearby terrain sectors, but the 20–25 km² target is not authored or content-complete.
- The first complete gather/cook/use loop now has three regional plants (Ash-thyme, Fen Saffron, Winter Mint), two learned recipes at Nessa's Hearth, persistent one-time harvest state, and a usable Wintermint Tonic. Its harness passes inventory/crafting, manual and recovery persistence, potion use, and no-gather Chapter I progression. This does not complete the planned flora catalog.
- Older synthetic gamepad harnesses remain in the project, but are historical optional-PC coverage only. They do not create a console port or a release requirement. Title/Help/settings/save-slot viewport checks pass at 640×480 and 1280×720; continue with PC keyboard/mouse coverage and visual review.
- The authoritative field chart reflows to a stacked layout below 900 px, keeps compact typography/spacing below 1050×620, and preserves a centered 1160×650 maximum at 1280×720. Its viewport harness passes at 640×480, 800×600, 960×540, and 1280×720, checking content bounds, gate detail, focused-region visibility, no teleport, and pause restore. This responsive layout supports PC window sizes; physical gamepad testing is out of scope.
- Campaign aftermath cards now fade in, queue overlapping guardian events, and cancel cleanly before the ending epilogue; this resolves a call site that previously expected a missing `cancel_sequence()` method. Focused aftermath QA and the existing three-ending save/reload QA both pass.
- Audio sliders now retarget in-flight regional crossfades. Muting stays silent through the old tween and subsequent region changes; raising/reducing volume mid-fade lands at the current setting. The focused mixer harness and existing 14-music/12-ambience regional routing harness pass; human listening/mix review remains open.
- The imported-rig audit passes 14 sampled cast/boss/fauna GLBs for skinned mesh/skeleton/animation-player structure, bounds, and required role-level clips. Tavin's talk/gesture clips now run through his attached story actor and return to idle, verified by a fail-fast dialogue harness. This remains asset/clip integration evidence, not rendered-quality, skin-weight, or acting approval.
- Seven current major interiors pass a new fail-fast clearance/floor/return harness: clear approach line, real door trigger, solid room floor, collision-clear walk to exit, restored exterior point beyond the entry radius, and grounded return. This is a scene simulation, not a laptop movement/visual review and not evidence that all buildings are enterable.
- Added optional Valdris story **The Mill's Caller**: Tomas and Bram investigate a former mill worker through three physical traces and a disputed repair mark; a public uncertain-name or private-account choice changes a physical inscription and later dialogue. A continuity review removed references to an unbuilt mill chest; private custody now remains with the mill workers. The 140 XP/two-waybread reward is idempotent, recorded in the Field Journal, and manual/recovery state persists. It preserves the primary objective and Chapter I route. Its fail-fast harness passed both outcomes, uncertain-name/custody text, and a no-side-quest Aldric control.
- The planned scale is reconciled to the approved 20–25 km² goal: a 9×9 mainland envelope at 512 m per sector (21.23 km²), plus two nominal 512 m island envelopes, sums to 21.76 km². Heartfire is separate. The sector-scale QA preserves all four current terrain IDs and verifies bounds; this sum is not unique acreage because the current island envelopes overlap the mainland. Current authored playable land remains about 0.375 km²; only nearby terrain is streamed and only Briar March has been added as a connected content corridor.
- v143 route QA now ray-checks all 94 causeway deck sections and settles the real player at seven widely spaced causeway points; all waypoints were grounded and sector residency stayed bounded. This is a waypoint simulation, not a continuous ~750 m walk or a manual camera/audio review.
- That route check exposed below-world recovery using the legacy island sampler while standing in streamed country. Player recovery now prefers the streamed height sampler, preventing a false snap back to Valdris; terrain-stream, Thatchmere story/save, Briar audio, route, sector-scale, editor scan, and headless startup checks pass after the fix.
- Spatial metadata now distinguishes the zero-based sector-ID anchor from the planned southwest bounds. The 21.76 km² number is a sum of envelopes only: current Crownscar and Vesper envelopes overlap the mainland bounds, so island placement/land masks must be resolved before counting unique acreage. Town coordinates remain untouched.

## Change control

- Distinguish **existing**, **partial**, **planned**, and **deferred** in every report and ledger.
- Do not add a new class, region, boss, currency, survival chore, travel system, or feature without recording its story/gameplay purpose, runtime/content/QA cost, dependencies, and what it shares or replaces.
- Reuse models/rigs where suitable, but keep named cast, important enemies and bosses visually and behaviorally distinctive.
- Use researched games for design lessons, not copied characters, assets, maps, art, or signature content.
- Verify licenses for exact downloaded assets, model packs, voices, sound sources, generator model/tier, and output. Preserve provenance and credits.
- Test the affected feature and its save/load/world-state interactions before marking it implemented. A parser pass or file presence is not a visual, balance, playability, or performance approval.


