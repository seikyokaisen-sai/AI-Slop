# The Ashen Crown — Master Development Tracker

## Current batch: v141

- **Gullwatch:** Ropewalk work hall, Net Loft, Salt Ledger Shed, three clues and an enterable room are integrated. Focused builder check passes; human walkability, ground contact, camera scale, services and full-city status remain open.
- **Tavin:** optional story now has three playable linked beats across Valdris, Westreach and Greyfen; his voluntary departure, evidence chain and restore state are tested. Three of six designed missions remain, including Warm Room and the custody outcome.
- **Crafting:** Orin offers six class-bound regional forge patterns after Cinderwatch's debt outcome. Exact material recipes are checked, consumed on success, recorded and saved. Wider economy/material availability balance remains open.
- **Grounding:** player recovery no longer misreads authored underground boss chambers as missing terrain, and runs on dodge frames. Focused recovery cases pass; manual ground/collision playtest remains open.
- **Saving (next feature):** user wants a GTA SA-inspired safehouse/save-point loop with multiple manual save slots. Current single-file/quick-save system remains; implementation and backward-compatible migration are active.
- **Playtest finding:** the already-open v140 build restored Kael in Sunmere while retaining the Valdris opening objective. Save/Continue consistency is under investigation; don't treat the old screenshot as a v141 build review.
- **Validation:** city/story/forge/ground focused probes pass; combined Godot 4.8 editor import and 300-frame startup passed at `project/validation_logs/godot_validation_20261215_214741.txt`.
- **Scope:** land remains ~0.375 km² without streaming; ~40–42 km² and ~100 hours remain targets. The game is still a content prototype.

See `project/CHANGELOG_v141.md`, `project/data/production_readiness_v141.md`, the v141 Tavin/Gullwatch/ground recovery notes, and all prior v140 UI, audio, VFX, asset license, voice, and Vaelor notes. Those earlier improvements remain in the source.

## Previous batch: v140

- **Performance:** character rig references are cached at spawn instead of recursively searched every frame. Godot startup passed; laptop FPS impact remains unmeasured.
- **UI:** gameplay HUD now shows the main goal, one side thread, and a count of other stories; Journal, pause, and calibration panels scroll/scale for short views, and the text-scale setting works. Layout geometry checks passed at 1280×720 and 640×360; direct visual/readability review remains open.
- **Combat:** Vanguard Follow Through applies only to the third light strike. Focused damage probe passed; broad class/weapon balance is still open.
- **Progression:** older saves at level 2+ backfill the `first_level` achievement. Other triggers still need save/load and UI playthrough review.
- **Story:** a pre-finale Frostspine encounter now lets Vaelor answer the witnesses or show winter readings. The readings branch, Chronicle/codex/save, gate and repeat behavior passed a focused probe; the accountability branch, full Continue restoration, and visual staging need review.
- **Audio:** nine regional FlowMusic masters are staged outside the runtime tree, with prompts and song IDs. Listening review, current distribution-rights check, loop editing, mix review, and runtime integration are pending.
- **Assets:** three isolated Kenney CC0 trials are packaged with source licenses: dock/storage props, a Frostspine signal keep, and Blackpine foliage/rocks. Import/scene probes pass. The keep and close-up foliage read too toy-like for hero use; gameplay placement remains unapproved. Major buildings, characters, and landmarks should retain bespoke silhouettes. See `project/data/asset_trials_v140_addendum.md` and `project/data/asset_license_register_v140.md`.
- **Voice:** the build has no voiced cast dialogue; eight brief regional memory echoes total about 51 seconds. A scratch-VO pipeline recommendation exists, but generated dialogue is not done. See `project/data/voice_pipeline_review_v140.md`.
- **Scope reality:** current land is about 0.375 km² and not streamed. The 40–42 km² and approximately 100-hour goals remain planned, not implemented. The current build is not production-ready.

See `CHANGELOG_v140.md`, `data/production_readiness_v140.md`, `data/ui_hierarchy_review_v140.md`, `data/flowmusic_candidate_manifest_v140.md`, `data/asset_trials_v140_addendum.md`, `data/asset_license_register_v140.md`, and `data/voice_pipeline_review_v140.md`.

**Updated:** 15 December 2026  
**Current source snapshot:** v141 in `work/ashen_crown/project`
**Status:** Content prototype. Earlier playtests reported a missing-looking map and grounding/clipping problems. A prior renderer pass addressed terrain readability and a small ground probe passed, but full interactive collision and critical-path playability remain unverified. This is not production-ready.

This file consolidates the user's direction from the start of development through v141. It is the continuity anchor for future development. Separate what is planned from what is implemented; do not imply a target is already complete.

### Previous v139 development snapshot

Audio calibration now provides true silence at zero. Vanguard Heavy Hand adds the described +1 heavy-attack damage, and Nessa's Lanterns for the Lost reward now grants the promised keepsake. Continue no longer records a false class-choice entry or saves a partial state during restore; save schemas remain 51-key matched. A region-by-region original music prompt brief is in the project; Flow Music generation/export and review are underway. Focused checks and Godot import/startup pass. The game remains a content prototype with an approximately 0.375 km² map; the 100-hour campaign and large streaming world remain future work. See `CHANGELOG_v139.md` and `data/production_readiness_v139.md`.

### Previous v138 development snapshot

Continue now rebuilds fauna from loaded world flags so hunted animals stay gone; New Journey resets the player to baseline class, gear, consumables, and progression, and restores all 52 fauna once. Nine seeded reset assertions passed. The one-time Hollowborn cache only comes from Hollowborn; Road Resonance only consumes on an eligible spell. The Help / Field Manual explains wildlife behaviors and the Field Bestiary records temperament/hunt status. Planning targets about 100 completionist hours (90–110 working range), with about 100 main and 150 regional/side episodes; this is not present content. *Morrowind* is an explicit reference for authored regions, discovery, layered lore, and flexible builds, translated into original motifs. Godot 4.8 import/startup, combat, wildlife restore, cache, and environment checks pass. Audio teardown eliminated the previous shutdown object/resource references in a verbose bounded run; longer interactive memory behavior remains open. New shoreline art, full class combat balance, streaming, world scale, and the full campaign remain open. See `CHANGELOG_v138.md`, `data/playtime_scope_v138.md`, and `data/campaign_architecture_v138.md` (planning only).

### Previous v137 development snapshot

Combat now applies armor before guard and scopes Spellweaver/Focused Impact bonuses to spell-origin attacks; stamina affordability uses calculated attack cost. Fauna responses divide into passive, defensive/territorial, and aggressive, with regional hunt drops and saved hunted state. World dressing is ground-sampled; coast rocks are landward; four tide pools follow terrain; sea surface has a lightweight animated shader. 33 combat formula assertions and focused fauna/environment probes passed, as did Godot 4.8 import and bounded startup. Water/coast have not been visually reviewed in-game. Current ground remains ~0.375 km² with no runtime streaming. See `CHANGELOG_v137.md` and `data/combat_balance_v137.md`.

*The Elder Scrolls III: Morrowind* is now an explicit design reference for region identity, player-led discovery, layered lore, and flexible class approaches. Translate those design lessons into original Ashen Crown motifs and preserve readable navigation and laptop budgets; do not copy TES names, art, factions, assets, or interface. See `data/design_rationale_and_balance_v137.md`.

### Current v136 development snapshot

Three sample gear pickups now record ownership without auto-equipping; the Equipment page offers owned weapon/armor comparisons and explicit Equip controls using the established save keys. Southwatch now has a three-stage witness investigation with three persistent identity/privacy outcomes, Chronicle/codex response, follow-up dialogue, XP, and coin. Gullwatch's causeway treads, gangplank, and tower landing were corrected and collider-probed. Focused gear, story, collision, and Southwatch real disk save/load/idempotence checks pass; Godot 4.8 editor import and 300-frame startup pass. Player movement and UI visuals remain for in-game review.

### Previous v135 development snapshot

The Root-Eater, Bell-Mire Bride, Kiln Warden, and Vaelor GLBs now import with idle/walk/attack/hit/death clips; a focused runtime check played each death clip. Visual timing/blending remains unreviewed. This sits on top of v134's four terrain sectors (all loaded; no streaming), choice-aware guardian aftermaths, and rapid-region ambience transition fix. Current land remains about 0.375 km². Godot 4.8 import and 300-frame startup pass. See `CHANGELOG_v135.md` and `CHANGELOG_v134.md`.

### Previous v134 development snapshot

The mainland terrain's render surface and heightfield collider are split into four stable 512 m sector nodes with shared border samples and normals. They all load together and retain the previous ~0.375 km² footprint; there is no runtime streaming or large-map expansion yet. Four regional guardians now react to saved quest outcomes and Chronicle those reactions. Rapid biome ambience changes safely cancel old fades before audio players are reused. Godot 4.8 editor scan and 300-frame startup pass; focused terrain, choice, and audio checks pass. See `CHANGELOG_v134.md` and `data/world_integration_v134.md`.

### Previous v133 development snapshot

The interior exit path had been returning the player inside the same doorway trigger, which could immediately load the room again. Return placement now moves 4.5 m onto the exterior side and samples ground height. A focused Godot 4.8 harness passed door entry, exit marker/proximity, E-key handling, and exterior return for all 12 current enterable rooms. The harness positioned the player at each doorway trigger, so walking approach, thresholds, and facade collision are not yet proven. Editor scan and 300-frame startup pass; headless cleanup warnings persist. See `CHANGELOG_v133.md` and `data/project_integrity_audit_v133.md`.

### Previous v132 development snapshot

The Blackpine signal beacon now has an authored ladder climb/return route with a climb clip, tutorial, Field Manual page, safe route saves and fall recovery; it supports the already-authored rope evidence beat in *The Last Watch*. The fauna catalog now has 52 named species and 19 bespoke skinned models, including three selected Quaternius CC0 models whose rigs and locomotion clips pass Godot import/runtime checks. Tavin has a first rigged route-runner GLB but his six-mission chain remains design-only and he is not spawned in the opening. Greyfen/Cinderwatch houses are aligned to sampled ground and their timber floors have collision; eight interior floor ray probes pass, while manual threshold and full structure checks remain open. Pickup placeholders now use distinct low-poly meshes, but sample gear still auto-equips. Calibration adds a persisted reduced-menu/loading-fades option.

Godot 4.8 editor scan and 300-frame startup pass. Runtime probes pass the Gullwatch city builder, three new animals, Tavin asset import, and eight targeted house floors. One actual parse failure in the Gullwatch builder was corrected. A live title/calibration check showed the panels fit; fine text is small in the current laptop-size view. Headless shutdown still reports four ObjectDB instances and two resources in use. This is a prototype and not a completed city or production build.

The opening now has a short ensemble scene with distinct reactions from Nessa, Bram, Elowen, Aldric, and Mira. Elowen, Magistrate Rook, and Nessa now join Mira and Aldric as authored textured/skinned story-character models. The v131 fauna catalog snapshot had 50 named species and 16 bespoke animated models before v132 selected three additional animal assets. Four story landmarks use animated mechanism models with saved poses. A 512 m sector catalog stabilizes region/sector geography, but the game still builds the world eagerly and has no terrain streaming. The main terrain and detached story grounds total about 0.375 km² against a 40–42 km² design target. The Tavin arc remains design-only. These updates do not constitute a finished city or production build.

## The game we are making

### Roadmap reference from the user

Skycraft is a high-level example for lively fantasy towns, memorable recurring NPCs, and characterful quests. Use the design lesson to help the world feel socially alive; keep the setting, characters, lore, assets, and writing original to Ashen Crown.

The Ashen Crown is an original dark-fantasy open-world action RPG about stolen names and memories, a Crown that fed its Heartfire with lives, and ordinary people deciding who has the right to carry their histories. It should have the freedom, recognizable places, strong missions, vivid characters, and authored 3D craft associated with GTA III, Vice City, and San Andreas, expressed through its own fantasy world, world design, models, textures, music, systems, and visual identity.

The target is **not** photorealism or imitation of GTA assets. It is authored, readable, convincing early-2000s 3D game presentation: distinct silhouettes and faces, purpose-built textured buildings and props, cohesive lighting, cinematic framing, expressive character animation, strong regional art direction, and a world worth exploring. Do not use “retro” as cover for generic blockouts, primitive-looking art, or a toy-like/Roblox presentation. The game must remain practical on the user's low-end laptop.

Its own visual and audio language should grow from the broken crown and witness bell, ash, ink, brass, worn records, warm human light, cold Heartfire damage, and the lives affected by the old Crown. New systems and assets should reinforce the setting, characters, regions, or play; avoid disconnected feature volume.

## Core story and world principles

- Build a coherent saga with a compelling, iconic opening, meaningful player control, a clear beginning and ending, and a final resolution that completes the Heartfire/Vaelor conflict while leaving grounded evidence for interpretation and theories.
- Preserve the canon that the Crown's Heartfire protects a winter ward but was corrupted by keepers who sacrificed stolen memories. The founding census involved nine households; eight signed under threat and the ninth refused. Kael's bloodline explains why records reach him; it does not entitle him to rule or decide for others.
- Make regional quests part of the history and present consequences of the Crown, not unrelated errands. Use morally complicated choices whose outcomes appear in characters, records, settlements, routes, and later scenes.
- Quests should be multi-stage and memorable. Avoid basic fetch objectives unless they are embedded in a character story, investigation, risk, or choice.
- Villains can be frightening, charismatic, tragic, or lovable. Give major NPCs voices, motives, relationships, silhouettes, costumes, props, and scenes that make their actions matter.
- Expansions or new chapters can open fogged/veiled regions after story causes. New locations need a route, reason to exist, local cast, landmark or interior, biome, wildlife/encounters, quest purpose, reward, and distinct music/ambience.

## Scope targets (future goals, not current counts)

- **World:** About GTA: San Andreas scale or somewhat larger, approximately 40–42 km² as the current planning target. It must feel big through travel rhythm, distance, skyline framing, biome variety, vertical terrain, and authored routes, not just empty acreage. Let quiet spaces support mood and pacing; keep settlements and points of interest purposeful and content-dense without overwhelming the player.
- **Campaign:** Roughly **100 main-story missions and 150 regional/side-story missions** as a flexible ballpark (about 250 substantial authored quests total). Adjust if story pacing calls for it; never pad the count. The current 25-mission outline is only a seed spine, not the intended campaign or implemented content. See `project/data/campaign_scope_v113.md`.
- **Playtime:** Aim for roughly 100 completionist hours (90–110 working range after playtests), earned through authored quests, exploration, optional mastery, mysteries, dungeons, and discoveries. Keep optional difficulty demanding but fair. See `project/data/playtime_scope_v138.md`; these hours are a full-release target, not current delivered playtime.
- **Items:** Several hundred meaningful items, with about 500 as the requested planning ballpark. Include many weapons, armor pieces, accessories, spells, materials, quest/story objects, unique rewards, and build synergies. Items need useful distinctions, provenance, readable descriptions, and balance—not palette-swap filler.
- **Builds:** Multiple classes/disciplines with skill trees, XP/leveling, attributes, a broad set of spells, varied weapons for each play style, armor defense/perks, accessories/relics, synergies, and meaningful unlock paths.
- **Bestiary:** 100+ enemy types and 20+ animal types are aspirational scale targets. Regional species need distinct silhouettes, behavior, habitat, animation, audio, and useful or lore-connected drops. Avoid merely renaming shared models.
- **Bosses:** Add an appropriate number of story, regional, optional, and late-game bosses. Human and monster bosses need memorable designs, rigs, signature animations, readable telegraphs, bespoke arenas/encounters, consequence, and rewards.
- **Buildings:** Make essential buildings enterable and make optional interiors worthwhile where feasible. Use varied towers, homes, shops, keeps, ruins, underground sites, dungeons, farms, forts, and civic/industrial structures, each with a purpose and regional architectural identity.
- **Mounts:** Ground and possibly flying mounts are options when they add meaningful traversal and remain responsive, readable, and lightweight.
- **Storage/performance:** The user is open to a 500 MB–2 GB build or larger if justified by original content, while still prioritizing laptop playability. Do not inflate storage with unused duplicates; profile and stream a larger world.

## Character, presentation, and audio bar

- Kael is a slender young white-haired male with a memorable face and silhouette. The first skinned low-poly GLB is only an early asset, not the final benchmark.
- Give key characters bespoke, recognizable models. Reuse ordinary resident templates as appropriate, but differentiate important roles with face, hair, clothes, materials, props, posture, and animation.
- Rig and animate players, major NPCs, enemies, animals, and bosses. Movement/combat should not feel static: include locomotion transitions, attacks, reactions, guards, casting, climbing/traversal, emotion/gesture, and boss-specific motion.
- Cinematics need motivated camera positions, scene blocking, expressive acting, deliberate timing, subtitle legibility, and transitions into gameplay.
- Voice lines should feel natural and emotionally specific. Current captions/dialogue and lightweight audio do not equal a complete performed voice cast; plan distinct voice direction and recorded/generated performances with mix and subtitle support.
- Music and atmosphere are a central pillar. Use original scene-aware and biome/town/city themes, recurring motifs, purposeful silence, crossfades, regional ambience, weather, footsteps, combat and spell sound, and UI audio. Music should match the story beat and place.
- Use original, coherent models, textures, assets, VFX, SFX, and animations. Keep low-end performance in view: efficient geometry/materials, restrained particles/lights/shadows, culling/LODs/streaming as world size grows.

## UI and onboarding

- Carry the crown/bell identity through title, pause, loading, settings, calibration, HUD, inventory, equipment, journal, map, subtitles, help, achievements, and dialogue choices.
- Settings/calibration must be genuinely useful: mouse sensitivity, camera distance/FOV, audio mix, subtitle size, invert look, fullscreen, and future display/accessibility controls. Show current values clearly.
- Keep objectives, quest state, health/Aether/stamina/XP, equipment, map, and controls readable without cluttering play. Support smaller laptop displays and changing quest text.
- Teach systems in context when they are introduced, then preserve every lesson in Help / Field Manual for players who skip it.
- Keep a loading screen for real transitions, including regions/interiors, with short lore/game-specific hints rather than generic filler.
- Achievements should recognize story, mastery, discovery, build choices, and secrets, and connect to progression/unlocks where useful.

## Previous implementation snapshot (v131)

Implemented foundation includes a Godot 4.8 Compatibility-renderer project; a playable Valdris opening and first-act continuation; story and canon documents; regional story/side quests; consequential choices; ten chart regions including story-gated Crownscar and Vesper Strand; terrain elevation and a heightmap collider; travel roads; weather, regional ambience/music, SFX and opening cue; NPC routines and lightweight procedural characters/creatures; some animal/mount content; combat, XP, builds/spells, inventory/equipment, save/load, dungeons, hidden discoveries, achievements; a loading screen, title/pause/settings/help, HUD, tutorials, journal and map.

The project has its **first integrated skinned Kael GLB**, generated by `project/tools/make_kael_model.py`, with a 20-joint skeleton and state-driven clips. Most of the cast, enemies, animals, bosses, and world structures still need a substantial authored art/animation pass.

The detailed v131 batch is summarized in `CHANGELOG_v131.md`; current facts belong to the v133 snapshot above. Headless parsing/startup success should not be presented as proof of all collision, quest, save/load, or full-session playability.
v113 improved HUD hierarchy/readability and added live settings readouts; 1280×720 renderer captures showed the HUD and calibration page fit. v114 reduced the title overlay opacity; v115 hides gameplay HUD/minimap/coin layers on the title screen and reveals more of the live world behind it. v116 raises ambient fill slightly and relaxes contrast for material/face readability. v117 reduces the title shade to 0.48; a 1280×720 capture confirmed the menu fit and showed more of the live world. v118 replaces the Old Bell's sphere placeholder with a flared bronze landmark, cracked surface, clapper, stone-footed timber frame, collision on its main supports, and an interaction swing. A runtime ground probe after leaving the title screen confirms the player settles within 0.03 m of sampled ground at four points; the title's physics pause is intentional. v119 adds a generated, tileable ash-soil material and matches the starter apron UVs and color to surrounding terrain, removing the stark rectangular tint. v120 gives Mira a distinctive open-faced costume, copper braids, story keepsakes, and subtle secondary motion. v121 reframes her opening dialogue shots around her live transform and eases the camera lens between portrait and wide views. Godot 4.8 editor scan and 300-frame startup exited successfully after v121 with no recognized script/parse errors; restricted user:// writes, RichTextLabel, and shutdown cleanup warnings remain. The Mira sequence still needs in-game composition review, while blockout-like facades and sparse/rough props around Valdris need a substantial authored-world pass.

v125 completes the Valdris side-story dungeon **A Bell Without a Hand**: the dusk bell opens a dedicated below-ground Veyron chamber; a Chronicle clue teaches its hearth→bell→blank-name order; the persistent puzzle reveals the heirloom in the room; and a dedicated musical cue, collision-backed architecture, in-room navigation, XP and save state support the full slice. The story links the Veyron household to the first census refusal, not a hereditary right to govern. Godot 4.8 editor parse and a 300-frame startup pass; visual/interactive review and save/re-entry checks remain. World-scale direction is a wide set of towns and cities with biome-driven, purposeful routes between them; the present world remains a compact prototype.

## Known gaps and next development priorities

1. Continue the full collision/ground-contact pass. A v133 runtime harness checked doorway transition and E-exit logic, but it positioned the player at each trigger. Walk to the thresholds and test ground, bridges, shoreline, quarry shelves, interiors, ladders, mounts and save/load in normal play; the eight-house ray probe is only a narrow collider check.
2. Confirm Gullwatch's visible door facades and street approaches are physically reachable; its entry/exit transition logic now passes. Test quay and sea-cliff edges. Do not call it a completed city until its districts, interior use, cast, stories, audio, and fresh-save path are all checked.
3. Implement the Tavin story in gated batches starting with the authored Valdris departure investigation; hook the model only when the player reaches the proper point. Preserve the canon that Tavin chose to leave and that the bell's cause remains unresolved.
4. Separate pickup from ownership and equipping. Add inventory comparison/loadout selection, class affinity feedback, saved weapon/armor/accessory slots, and confirmation affordances; replace sample auto-equip shortcuts.
5. Improve the first art benchmark and review every new model at gameplay distance. The Quaternius wildlife use material color factors rather than image textures; verify palette, scale and clip motion before expanding external asset use.
6. Grow world space region-by-region with intentional connections, terrain, settlement, interiors, ecology, music, and quest payoff. The current world is roughly 0.375 km²; the 40–42 km² target requires region-owned sectors and runtime streaming, neither of which is implemented yet.
7. Apply the user's Skycraft roadmap suggestion through characterful NPCs, lively towns, and memorable quest personality, while keeping all Ashen Crown content original. Continue audio/music scene matching, natural emotional voice presentation, bestiary diversity, gear/class depth, and achievement progression as supported by playable content.
8. Verify collisions, doors/interiors, progression blockers, save/load migrations, HUD fit at smaller resolutions, and whole-session laptop performance. Headless validation is not a substitute for playtesting.

## Validation and honest reporting

v133 Godot 4.8 editor import/script scan and 300-frame headless startup passed. A focused route harness exercised entry, exit proximity, E-key handling and exterior return for all 12 current interiors; physical approach to the facades remains open. The previous fauna/model, city initialization, eight-house floor and climbing-route probes also passed. A live game-window inspection covered the title and calibration screens. Cellar puzzle/save re-entry, shoreline, quarry, full save/campaign, controller and long-session performance checks remain open. Shutdown still reports four ObjectDB instances and two resources in use in the normal startup check.

Always report the exact source version, which checks ran, which views were inspected, what remains unverified, and which goals are still aspirational. Do not describe the prototype as production-ready or claim GTA-era quality, full map scale, 250 missions, or target item/bestiary totals have been delivered until they actually are.

## v128 first-session readability and current blockers

The v128 batch brightens and makes terrain double-sided, reduces/warms fog, moves the minimap away from the tall quest panel, hides the overlapping legend, compacts tutorial cards, and hides subtitle plates when idle. v127 grounds procedural boots and adds a contextual E prompt; v126 fixes the initial paused spawn gap. The prior rendered review exposed the map/UI problems; render v128 again to confirm the correction. Then verify ground contact across title, intro, save/load, slopes, bridges, and interiors and check structural collision before calling the build playable.
