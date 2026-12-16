# v142 — Playability simulation and field systems

## Implemented

- Added slow Provisions and Exposure meters with travel-only provision use, regional severe-weather exposure, safe-weather and shelter recovery, no health drain, and a Relaxed Field Needs setting.
- Added four usable supplies: Roadkeeper's Waybread, Sealed Spring Flask, Hearthside Broth, and Oiled Windbreak Wrap. Meter values and supply stacks persist in manual and recovery saves; older saves receive migration defaults.
- Kept the HUD focused on the current story thread and equipment. Meter bars appear only when low; exact supplies and counts live in the Field Journal.
- Put Field Manual lesson buttons in a three-column grid so the Help panel stays inside 1280×720 and 960×540 viewports.
- Constrained the objective text and HUD column widths after the low-meter UI probe found an extremely tall wrapped label. The expanded HUD now fits and does not overlap the right-side location panel at both tested sizes.
- Added collision to King’s Span's raised deck, support posts, and trim.
- Fixed Chronicle stand construction in all six safehouse interiors by routing geometry calls to the expansion script's local helper.
- Revised Mira's pre-choice response so it no longer selects secrecy before the player receives the truth-handling decision.
- Raised the story Hollowborn to 12 health so its encounter survives an opening sword hit and can teach the combat loop.
- Made cinematic Skip bypass repeated actor-lens tweens and shortened the closing card/fade on skip. Normal paced scenes keep their original timing.
- Moved the first lesson clear of the narrow-window HUD and subtitle lane; while it is open, the overlapping route and interaction cues are temporarily hidden and restored on dismissal.
- Changed neutral dodge so a no-direction tap retreats from the facing threat; explicit directional dodge behavior is unchanged.
- Made a successful frontal parry clear the enemy's stored wind-up and visible warning and grant a short recovery beat, preventing the same attack tell from immediately relighting.
- Connected Tavin's *A Fold in the Water* resolution to the existing Ashen Step spell unlock and Chronicle flag.
- Passed a typed string array to the Chapter III Crownscar sequence and the ending epilogue sequence, avoiding runtime type errors in both later-story scenes.
- Aligned the production outline to five chapters containing ten movements, clarified the 100-main/150-side allocation and regional anchor owners, corrected the Crownscar route/First Door testimony thresholds, and gave the White Pass return a distinct route and pursuit purpose.
- Connected six armor descriptions to bounded gameplay effects: Ashguard's first hit after village-well recovery, Reedweaver Aether recovery near water country, Oath-Forged heavy stagger, Salt Mother's stronger displacement/interruption, Saltglass's first post-settlement spell discount, and Vaelor's capped spell-damage ward.
- Added a visible Warm Room notice outside the refuge for each Tavin record-custody choice; it rebuilds from saved outcome flags and avoids duplicate boards.
- The live-scene restore probe caught a queued old notice masking its replacement after a changed/refreshed choice. The old generated notice now frees before rebuild, preserving one stable named board.
- Added full-height collision to Southwatch Lighthouse. A grounded walk probe also cleared Gullwatch's tested quay route without leaving the deck or ground.
- Added home-region material fallbacks for ten legacy wildlife rows without explicit drop IDs, so Blackpine prey no longer yields Greyfen Mireglass by default.
- Fixed the Greyfen Causeway physical crossing: flattened the route-stone collision lips and moved the ferry landing aside. Continuous west-to-east traversal now reaches all seven waypoints while grounded.
- Added the Widow's Tide Orrery to Gullwatch: a climbable lookout with a collision-backed deck, descent route, and a tide-channel clue tied to the erased ferry record.
- Expanded all three Heartfire outcomes with distinct staged epilogues, named cast dialogue and animations, return-safe camera framing, regional aftermath props, and resumable skip/recovery handling. The memorial reconstructs from saved ending flags.
- Connected controller input for analog movement/look, combat, UI navigation, mount, and interior exit while preserving keyboard/mouse inputs. View/M now opens the authoritative discovery-and-gate `WorldMap`; the legacy overlay remains hidden. View no longer conflicts with UI cancel; B stays back/dodge, and LT obeys the existing hostile-distance mount restriction.
- Reduced terrain-only build time by caching the existing grid's height and normal samples. The 256×192 resolution, landform, coastline, bounds, heightfield collision, and four-sector layout remain unchanged. Repeated headless averages moved from 4.97 s to 2.76 s; analytical/surface/heightfield and 325 seam checks pass.
- Added the first complete fieldcraft loop: region-specific Ash-thyme, Fen Saffron, and Winter Mint; one-time harvest with visible state; recipes learned at Nessa's Hearth; Hearthside Broth and usable Wintermint Tonic; and persistent recipe/harvest/inventory state. No-gather story progression still passes.
- Made the authoritative discovery-and-gate chart responsive across 640×480, 800×600, 960×540, and 1280×720. Compact screens stack map and details, selected regions scroll into view, and the largest layout stays centered at 1160×650.
- Reconciled the prototype gap audit with v142: recovery/manual-save separation is now listed as implemented with remaining human/legacy-copy gates, while terrain streaming, acreage, full collision review, and release asset provenance remain open.
- Fixed campaign aftermath presentation: a missing cancellation API could leave a guardian card over an ending scene. Cards now fade in and queue; epilogues clear active/pending cards. Branch/queue/pause/dialogue QA and all three ending save/reload routes pass.
- Fixed stale audio gains during regional music/ambience crossfades. Slider changes now cancel/retarget the fade; mute cannot be undone by its old tween, and later region changes remain silent until unmuted.
- Audited rig structure for 14 current cast, boss, and fauna GLBs; fail-fast checks confirm skeletons, skin/skeleton binding, plausible bounds, AnimationPlayers, and role-level clip presence. Connected Tavin's authored talk/gesture clips to his runtime story actor and verified idle restoration; this does not certify rendered acting or model quality.
- Added a seven-interior grounded-clearance harness covering street approach line, door entry, room floor, inside route to exit, exterior return clearance, and grounded terrain contact. All seven major interiors pass the scene simulation; this does not replace a physical walkability sweep of every structure.
- Added the optional Valdris side story **The Mill's Caller**, led by Tomas and Bram: a three-trace investigation of a worker's two-note mill call and uncertain “Iven” mark, with a public-correction versus private-record choice. Branch outcomes persist in the marker, Journal, Chronicle, and NPC reactions; the modest XP/waybread reward is one-time. It preserves the primary objective and does not gate Chapter I.
- Corrected the private branch's continuity: it no longer claims an unbuilt mill chest. Evidence remains with the workers, and the harness checks the public hypothesis/private custody wording against the physical marker and codex.
- Improved controller focus in the Chronicle archive with explicit row links and scroll-into-view. Title/Help/settings/save-overwrite and all eight Chronicle rows pass the two-resolution controller harness; the eight-slot save/preview/load and exterior-return regression passes.

## Verification

- Survival harness: travel, relaxed rate, harsh-weather rate, supply restoration/consumption, shelter, pause, recovery persistence, and old-save meter/item migration defaults passed.
- Progression harness: the opening interaction/combat/seal/choice path uses runtime game methods; later Chapter I branch, class unlock, and recovery checks are state-driven. This is not a full movement/combat/cinematic campaign run.
- Opening interaction harness: Mira is acquired through the camera targeting path, the E talk prompt is produced, and the player's interaction method advances the quest and opens its trust choice.
- Opening combat harness: the bound attack action triggers the first hit; four light strikes through the real melee overlap/damage/death path defeat the Hollowborn, drop its one-time cache, and advance the Memory Seal objective.
- Opening movement harness: holding forward from the spawn walks about 19.5 metres to Mira while grounded; turning to her produces the talk prompt, and E opens the trust choice.
- Opening cinematic harness: Begin New Journey and Skip return the player camera, HUD, and controls in 275 frames, preserving the opening flag and objective.
- Ground harness: Kael's mesh bottom aligns 0.0144 units above the body origin; 60 simulated movement frames travel 4.55 units and finish grounded.
- King’s Span collision ray reached the deck top.
- UI layout: title, pause, settings, Help, Journal, HUD, and lesson/transient bounds pass at 640×480, 800×600, 960×540, and 1280×720; no left/right HUD overlap.
- Save recovery isolation and six safehouse save-point construction passed focused headless harnesses.
- Godot 4.8 headless editor scan/import exited cleanly.
- Timed combat regression: three-step input combo dealt 3/4/5 damage; neutral dodge retreated 3.59 m with no damage; a late-wind-up frontal parry cleared its warning and stored timer and maintained attacker recovery over later AI frames.
- Beyond-opening progression harness: Aldric gate, class/skill/equipment progression, fourth-testimony Crownscar unlock, and Tavin's Ashen Step reward passed.
- Crownscar chapter-sequence and ending-sequence call sites now use typed string arrays; the focused Crownscar sequence check passed.
- Tutorial/HUD/transient layout passed at 640×480, 800×600, 960×540, and 1280×720; subtitle and achievement-toaster spacing is asserted at the narrow size.
- Regional audio routing harness resolved all 14 music and 12 ambience states and passed interior, bespoke dungeon-score, combat-layer, and rapid-crossfade checks.
- Isolated manual-slot restore check passed for quest state and safehouse exterior position while leaving recovery state untouched.
- Armor-perk harness passed all six newly connected armor effects, including actual near-water Aether recovery and the village-well recovery hook; temporary saves were isolated and removed.
- Warm Room outcome harness passed all three Tavin record-custody choices and verified the visible board is rebuilt once from saved flags.
- Full-scene Warm Room harness passed live choice switching and recovery load; restored flags rebuild the correct notice with one stable node.
- Lighthouse collider ray and Gullwatch quay walk checks passed; the latter remained grounded along the tested pier/bluff route.
- Fauna harness passed passive flee, defensive warning/response, aggressive predator, persisted hunt/XP, and valid region-matched drops for all ten legacy rows.
- Six-class balance harness passed weapon selection, melee damage, stamina/Aether costs, and guard checks; the tested class damage ranges remain distinct without a calculation correction.
- All eight manual Chronicle slots passed through RetroUI save, preview, load, and disk deserialization with distinct story/objective/level/position state; safe exterior placement settled within 0.12m, and manual saves left the recovery sentinel byte-for-byte unchanged.
- Greyfen Causeway test passed the full seven-waypoint physical crossing over 982 physics frames, with grounded arrival at the far bank.
- Widow's Tide Orrery test passed its clue interaction, authored climb and descent, upper-deck ray collision, and existing quay traversal.
- Gamepad harness passed synthetic stick movement/look, core action mapping, pause-menu focus/back, authoritative chart region discovery and gate detail, View/M/B/Escape map open/close and pause restoration, real interior entry/exit, hostile mount refusal, and safe mount/dismount. Physical hardware and broader menu focus remain untested.
- Ending harness passed all three outcomes, speaker cast presence and restoration, cinematic skip/control return, outcome memorial restoration after reload, and replay after an interrupted unseen epilogue.
- Terrain cache QA passed 885 rendered-height samples, analytic normals, 325 shared sector-boundary height/normal coordinates, and heightfield collision samples. Maximum height error was 9.42e-7; seam error was zero; normal difference was 8.84e-5 from packed mesh precision. Terrain builder profile averaged 4.97 s before and 2.76 s after in this headless environment.
- Flora/recipe QA passed the three plant regions, one-time harvest, learned recipes, crafting/potion use, manual and recovery persistence, and no-gather Chapter I progression.
- World-map layout QA passed fail-fast checks for all four laptop resolutions, chart/detail usability, focused-row visibility, no teleport, and pause restoration; the controller chart-flow regression also remains green.
- Campaign director QA passed choice-aware text, pause/dialogue suspension, overlapping-event FIFO, and cinematic cancel; the three-outcome epilogue/recovery harness remained green after the change.
- Audio mix QA passed mute/re-enable during crossfade, 25% retargeting for music and ambience, rapid region changes, and persistent silence while muted; the 14-track/12-ambience routing regression also passed.
- Character rig QA passed all 14 inspected GLBs for role-based skeleton, skin, bounds, and clip structure checks; visual quality and in-game acting are explicitly not certified by this harness.
- Interior walkability QA passed all seven named major interiors for approach, grounded room floor, exit reachability, and grounded exterior return; the existing round-trip harness also passed.
- The Mill's Caller QA passed both outcomes, three idempotent clues, Bram's witness, physical aftermath, one-time reward, Journal visibility, manual/recovery save-load, primary-objective preservation, and independent Aldric progression.
- Tavin's authored-animation QA passed production actor loading, talk/gesture playback, and idle restoration; the seven-interior grounded-clearance harness passed all seven rooms in collision/ground simulation.
- Controller UI focus QA passed at 640×480 and 1280×720; HUD/menu/Help bounds passed at 640×480, 800×600, 960×540, and 1280×720; the eight-slot save/preview/load integration harness passed.
- Corrected the planned sector footprint from an inconsistent 16×10 grid (41.94 km²) to 9×9 mainland sectors plus two detached island envelopes, totaling about 21.76 km²; Heartfire remains an instance. A fail-fast scale contract checks target acreage, current region/coast containment, planned IDs, and unchanged current sector IDs. This does not expand or stream the playable world.

## Still open

- Extend runtime checks to full campaign cinematics, all-region traversal/interiors, and full user-driven save/reload behavior.
- Balance survival supplies through longer play and confirm content sources are sufficient without grind.
- The world, campaign, cast, assets, animation, music, voice work, and production-scale scope remain incomplete. The project is still a prototype, not a release candidate.
