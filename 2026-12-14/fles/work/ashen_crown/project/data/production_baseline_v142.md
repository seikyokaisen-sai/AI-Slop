# The Ashen Crown — Production Baseline and Change-Control Plan (v142)

**Purpose:** This document is the design baseline to review before further feature expansion. It gathers the user's direction, the existing canon, the biome atlas and score plans, production risks, and useful adaptations from comparable games. It is a plan, not a claim that proposed content is already implemented.

**Canon priority:** `story_canon_v97.md` defines established story facts. `character_visual_canon_v120.md` defines character identity. The newest approved decisions in this baseline supersede older map-size references. Conflicting accounts inside the fiction are intentional evidence; contradictory production documents are not.

**Creative latitude:** The user has authorized expanding or revising plans, concepts, and story when that produces a more coherent, original, and polished game. Treat existing canon as the default continuity, not an excuse to preserve a weak idea; record major changes and update dependent quests, dialogue, saves, and QA together.

## 1. The game we are making

The Ashen Crown is a dark-fantasy, third-person action RPG about the people who live with an inherited system of memory-taking, the records that conceal it, and the question of who has the right to decide what must be sacrificed. The player is Kael Veyron: a white-haired, slender young man whose family connection explains why the old record reaches him, but gives him no right to rule or to choose for everyone else.

The presentation takes its craft target from authored early-2000s 3D games: strong silhouettes, legible places, textured surfaces, expressive animation, memorable camera work, a readable combat rhythm, and music with themes players can remember. It is a stylized fantasy game, not a realism showcase. Avoid primitive block-only characters and scenery, plastic toy proportions, muddy shared materials, static poses, generic UI, and oversized effects that hide combat. The project must remain playable on the target laptop; detail and active simulation are budgeted locally and streamed by region.

The game aims for roughly **100 hours of completionist play**, with about **100 main-story missions and 150 substantial regional/side-story episodes** as planning targets. These figures are conditional on playtesting and production capacity. They are not permission to pad the game with errands, repeat camps, inflated travel, or recolored enemies. The current project is a prototype and does not yet contain that campaign or world.

## 2. Scope decisions to hold stable

**First play/share target:** Windows PC/Desktop, English-only, single-player, for the user and friends. Keyboard and mouse are required; existing gamepad support is optional. "Production-ready" means a stable, complete-enough build that can be played and shared with friends, not commercial certification or broad platform support. No console, mobile, multiplayer, or localization work is in scope for now.

**Preview checkpoint gate:** Every development checkpoint should import and open in Godot 4.8, run the main scene, and let the user reach or inspect the changed content without a crash or blocker. The full campaign does not need to be complete just to show progress. A later friend-share build has a separate acceptance pass for fresh-save progression, save/load, required-path stability, and measured performance on the user's laptop.

**Primary performance device:** AMD Ryzen 5 5500U laptop with integrated Radeon Graphics and 8 GB RAM (7.35 GB usable). Initial Low-preset target: stable 30 FPS at 1280×720. The reported 496 MB graphics allocation is not the complete iGPU memory budget because system RAM is shared. Treat this as a test target, not a result; do not call performance accepted until the exported build is measured on the actual laptop.

| Area | Production target | Current reality / guardrail |
|---|---|---|
| Connected traversable land | **20–25 km²** overall, with separated main landmass and overland islands | Current authored ground is about **0.375 km²**. The mainland planning envelope is **21.23 km²**; adding two nominal island envelopes gives **21.76 km² by envelope sum**, but their current rectangles overlap the mainland. Unique land area and island separation are unresolved, and the present envelope may need to grow to leave room for a natural coastline. Heartfire is excluded as a separate instance. v143 streams nearby terrain sectors; authored regional content is not yet streamed. |
| Map form | A natural, irregular connected landmass, with separately counted islands, provinces, biome transitions, hubs, and quiet corridors | Do not lock the finished coast to the 4.6 km square sector envelope, multiply every current coordinate, or make one always-active scene. Dimension the envelope only after unique land area, route topology, and a streamed vertical slice are proven. This is a footprint contract, not evidence that the map has been built. |
| Main story | About 100 authored missions; a strong opening and a resolved human ending | Ten campaign movements within five formal chapters are the planning frame. Write missions as situations with changes, not numbered errands. |
| Regional/side stories | About 150 substantial episodes | Reuse a recurring cast and state changes; optional stories can be missed without making the ending incomprehensible. |
| Playtime | 90–110 hours as a validated completionist range; aim near 100 | Current prototype is far below this. Count overlapping playtime once. |
| Classes | Six: Vanguard, Spellweaver, Wayfarer, Oathkeeper, Rune Knight, Veil Dancer | Each needs a distinct combat loop, teacher/story context, skill branches, viable equipment, and alternate solutions to required encounters. |
| Bestiary | At least 50 distinct wildlife species and 150 distinct combat enemy archetypes including bosses | New biomes allocate species and foes from these totals; do not inflate the total. Variants count only when behavior, silhouette, moveset, or encounter role changes materially. |
| Item catalogue | At least 500 useful item records across equipment, materials, consumables, relics, quest items, and discoveries | The current record count includes affix variants; record count is not the number of authored models. Signature items need a real effect, source, and story or build purpose. |
| Art/audio footprint | Bounded, compressed, streamable, and licensed for release | Do not chase a 500 MB–2 GB target by adding redundant data. File size follows real content and approved assets. |

### Storage and mobile feasibility

For budgeting only, aim for roughly **4–8 GB installed** for the English-only PC game at the current 20–25 km² and campaign scope. This is a planning target, not a measured build size or release promise; actual storage depends more on unique art, dialogue, music, cinematics, and duplication than on land area. Re-estimate from the real asset inventory before friend sharing. The early-2000s art direction should use that era's efficient asset discipline: readable low-poly models, modest textures, selective reuse, and compressed media. Compress and stream assets, share regional kits selectively, and keep source files out of shipped builds.

Mobile remains a possible future direction, not a current requirement. Revisit only if the user requests it after the PC share build is stable; it would need device targets, touch-first interaction, memory/storage budgets, thermal and battery testing, and a separate verification pass.

The earlier 40–42 km² map idea is retired. The 20–25 km² target is the current decision. `scripts/world_sector_catalog.gd` and `work/qa_sector_scale_v143.gd` preserve a nominal mainland-plus-islands envelope sum of about 21.76 km²; the island envelopes overlap, so this is not unique land area. The Heartfire arena is a separate instance. Before moving towns, define actual separated land masks, route times, elevation bands, and save migration. Make the world feel broad through far-apart destinations, skyline framing, changing biome sound, and routes with varied pace, with content and purpose throughout. The playable build remains roughly 0.375 km² of authored ground plus the first Briar corridor; nearby terrain streaming exists, while regional content streaming remains unimplemented.

There is **no fast travel**: the player physically crosses the connected world on foot, mount, ferry, carriage, bridge, or lift. Opened routes and services make return travel safer or clearer but never teleport the player or silently skip the landscape.

### Purpose test for every addition

Every character, building, biome feature, animal, enemy, animation, quest, item, recipe, VFX, sound, menu element, and travel service must serve at least one clear player-facing purpose: move the story or a relationship, teach/reward a mechanic, support local ecology/culture/economy, guide navigation, make a place emotionally legible, enable a meaningful build choice, or respond to the player's action. Major additions should serve more than one. The content ledger records the purpose and acquisition/use; if a feature has no concrete purpose, remove it or redesign it before production. Atmosphere counts when it expresses this specific place or story and is authored deliberately, not as random clutter.

## 3. Story canon and novel-quality method

### Facts that must not drift

- The Crown's Heartfire preserves a winter ward. Its keepers fed it stolen memory and made extraction seem like necessary inheritance.
- The founding census asked nine households to surrender their memories. Eight agreed under coercion; the ninth refused. The royal record removed the question and made the refusal look like a blank clerical line.
- Hollowborn are among the people emptied by this system; they were not born empty.
- Vaelor kept the system because he believed its failure would kill people in winter. His fear explains his choice; it does not absolve him.
- Aldric carried the purge order and wrote the villages into its blank margin. Remorse permits testimony and repair, not innocence.
- Rook, Marden, regional witnesses, and survivors have competing duties. They are not all secret agents for Vaelor.
- Kael's ancestry reaches the covenant record; it grants no authority over the Heartfire or the witnesses.
- The Heartfire's consciousness, the true necessity of memory as fuel, and the missing star remain open to competing interpretations. The ending resolves what the living choose and bear, while evidence can support debate about the supernatural cause.

### Novel-building rules

1. Give each important character a want, fear, contradiction, voice, private habit, and visible change after their arc. Recur them across chapters; let them remember what Kael did.
2. Build mystery from three evidence layers: official record, lived testimony, and physical trace. Let each be incomplete. A good clue supports at least two plausible readings, and later evidence changes the working theory without making earlier scenes a trick.
3. Let settlements keep changing when the player is away: a damaged route is repaired, a market relocates, a refuge alters its key rules, a witness declines a public reading, or patrols respond to exposure.
4. Let the player record evidence and uncertainty separately. The Chronicle should preserve who said what, what Kael inferred, and what remains unresolved; do not turn every clue into a gold-star answer.
5. Put history in use: a bridge's toll mechanism, a sluice schedule, a work rota, a song, or the way a room's key is kept. Avoid long speeches that summarize facts all speakers already know.
6. Write scenes around action, refusal, misinterpretation, risk, or a costly decision. Use gesture, weather, prop handling, pauses, and post-quest behavior to carry emotion. Mature themes remain humane and consequence-led; shock and graphic content are never substitutes for character.

### Campaign movements

The formal campaign has **five chapters**. The ten entries below are the major story movements within them, paired in order: Chapter I, *Names in the Ash / The Cost of Keeping*; Chapter II, *The Broken Reach / The Last Watch*; Chapter III, *The Salt Witnesses / The Missing Star*; Chapter IV, *Crownscar / The White Pass*; Chapter V, *The Hollow Court / The Ashen Crown*. This v142 grouping supersedes the older v42 chapter grouping; established lore facts remain unchanged.

1. **Names in the Ash:** the bell rings without a hand; Kael's record is blank; Mira's courier mystery leads to the mill and first memory breach. End with control in the player's hands and a dawn departure, not a lore lecture.
2. **The Cost of Keeping:** Greyfen and Cinderwatch show that preserving a record, paying workers, and making dangerous infrastructure safe are different decisions.
3. **The Broken Reach:** Westreach and Sunmere widen the issue to passengers, food, water, labor, and the way a corrected record can expose survivors.
4. **The Last Watch:** Blackpine makes the player decide whether a signal can protect a road without revealing the people who need it.
5. **The Salt Witnesses:** Southwatch's route and divided survivors make public testimony a navigational and personal choice.
6. **The Missing Star:** High Crown's functioning observatory disagrees with its official sky chart. The custodian has reasons to preserve a lie.
7. **Crownscar:** Aldric's handwriting appears in the purge margin. The city is a system of petition, labor, and records, not a villain dungeon.
8. **The White Pass:** pursuit, weather, and an exposed winter pact let Vaelor's fear become concrete before the final offer.
9. **The Hollow Court:** some Hollowborn retain personhood and ask to be left alone. Recognition, release, and combat can be distinct outcomes where evidence supports them.
10. **The Ashen Crown:** the witnesses determine who reaches the final council. Vaelor offers Kael controlled authority and one more sacrifice. The conclusion resolves the human conflict, and the surviving evidence preserves debate about what the Heartfire is.

Each movement can contain several missions; the 100 mission target is reached only by writing distinct playable turns. The proposed transition-biome arcs **The Parish Road** and **The Water Arrived Late** are optional expansions to the regional spine, not replacements for the canon arcs.

## 4. World and biome atlas rules

Keep three map labels separate:

- **Region:** cultural/political territory such as Blackpine, Greyfen, Westreach, or Cinderwatch.
- **Biome:** ecological and atmospheric belt such as a fir forest, peat wetland, chalk down, salt cliff, or dry irrigation corridor.
- **Settlement/district:** inhabited place inside a region or at a road junction.

Blackpine and Greyfen remain regions. The proposed **Briar March** lies between their settled cores and contains the work hamlet **Thatchmere**, a ferry, a toll road, and an old winter path. It should feel like a populated transition country with its own ecology, small local politics, clues, music, and optional route—not an extension of either region's colour palette. Other designed transitions include **Sable Downs** between the Ashen Vale and Westreach and **Embergrass Reach** between Cinderwatch and Sunmere.

The detailed proposed atlas is in `world_atlas_biome_and_quest_plan_v142.md`. It assigns each belt its own light, weather, materials, ambient layer, musical identity, settlement logic, and one major story question. Planned biome additions draw from the existing 50+ wildlife and 150+ enemy/boss totals.

### Hub size and landmark structures

Valdris stays a small village; it is not a city. Thatchmere is a work hamlet. Greyfen and Sunmere are substantial regional towns. Gullwatch and Cinderwatch are the principal cities and need multiple walkable districts, work and residential spaces, service areas, interiors, vertical routes, and changing street life. Southwatch is a smaller port with a large sea wall. Crownscar is an extensive administrative ruin. Vesper remains a small refuge with strong customs and architectural identity.

Major structures must have a reason to exist and a reason to enter: Gullwatch's Nine-Lantern Signal Tower guides ships; Cinderwatch's Chainlift moves ore and injured workers; Greyfen's Raised Archive and Sluice Ring manage flood and records; Sunmere's Seven-Span Aqueduct and Seed Vault manage water and survival; High Crown's Orrery frames the altered chart; Crownscar's Census Spire and Counting Galleries materialize state power. Each should support navigation, story, traversal, work, or an authored interior; none is an empty scale prop.

Do not make every settlement dense in the same way. Give large hubs legible districts and interconnecting streets. Give quiet villages room around work and communal life. Give the wilderness long sightlines, a landmark, a route or ecology change, and selective optional discoveries. Keep most rewards off the main route so players can choose to explore without feeling overwhelmed.

## 5. Content blueprint

### Main and side missions

Every major quest needs a story hook, a physical place, a player verb, a change in the working theory or relationship, a consequence, a reward/access unlock, and a save-safe state key. Longer quests can combine investigation, traversal, stealth, combat, negotiation, environmental puzzles, rescue, or aftermath. "Fetch three ingredients" is not a full quest; if an item is needed, its route must reveal an obstacle, person, or decision.

Quest rewards need authored variety and a clear source: a route/service, recipe, spell/skill, equipment, field tool, relationship/callback, evidence, or settlement change. Major quests cannot pay only in coin; minor episodes may use modest currency/material when the character or world consequence is the payoff. Unique gear and required build options must have guaranteed acquisition routes rather than random drops.

The atlas currently proposes multi-mission arcs in Thatchmere, Dovetail/Embergrass, Merecross/Sable Downs, and existing regions. Each arc uses evidence plus a person whose honest position conflicts with another person's. At least one later visit should show what the player caused. Optional secrets can unlock spells, weapons, armor, accessories, shortcuts, mounts, bosses, character scenes, or interpretations; the ending remains understandable without all of them.

### Activities and world systems to add only when they serve the story

Recommended game-design additions for planning:

- **Witness trust and exposure:** record whether people trust Kael with testimony and whether their account has become public. Avoid a simple good/evil score. These values alter lines, route safety, and who appears at a hearing.
- **Chapter-aware daily routines:** named NPCs move between work, shelter, market, watch, and home. Small reusable background populations use a few schedule states. Do not simulate hundreds of offscreen agents.
- **Flora, gathering, and recipes:** define regional scenic flora separately from harvestable plants. Gather a small, distinctive set for cooking, remedies, craft catalysts, and evidence; use authored guaranteed sources, quick contextual gathering animations, and recipe teachers/workstations. No required story step relies on repeat farming. See `flora_gathering_and_recipe_plan_v142.md`.
- **Curated enemy loot:** ordinary enemies have family/region-specific random drop tables that can yield useful materials, food, consumables, keepsakes, or occasional gear. Boss signatures and story-critical items remain guaranteed, with alternate sources for any build-critical rare reward; randomness adds variety without becoming a progression gate or farm chore.
- **Rumor-led navigation:** a paper atlas distinguishes rumored, seen, charted, and open routes. Directions use landmarks and local vocabulary; optional map aids stay available for accessibility.
- **Crown scrutiny:** loud public exposure or a disrupted official mechanism can change patrols and road checks temporarily. This is a response system about information control, not a generic wanted meter or punishment for free exploration.
- **Settlement state:** important districts remember one or two concrete outcomes: open or closed sluice, public or sheltered record, repaired or redirected signal, available service, changed NPC routine, or visible memorial. Keep state count bounded and testable.
- **Purposeful activities:** a short list of recurring, authored activities can use existing systems: caravan planning/escort, ferry or tide navigation, class trials, field tracking and harvest, lift maintenance, and a small arena or sparring circuit. Tie each to a character, skill, local economy, or reward; no filler checklists.
- **Light survival preparation:** add two slow, forgiving meters: **Provisions** for food/water on long journeys and **Exposure** for severe cold, heat, or weather. Local recipes, supplies, clothes, shelters, inns, and route choices answer them. At empty, apply only mild recoverable stamina/Aether recovery penalties; never constant health loss, death, or quest failure. Include warnings, guaranteed supplies for required hazards, and a Relaxed pressure option. Do not add equipment durability, mount upkeep, rent, or mandatory sleep.
- **Temporary companions:** use only in selected story missions where a character has a reason to travel and something to react to. Do not add a permanent party management system unless playtests prove it improves the third-person game.
- **Open-world omission review:** check death/recovery, returning-player recap, companion pacing, NPC schedule fallbacks, accessibility, fail-forward, content IDs, sector persistence, and post-ending state before scaling. Keep this finite and classify new features as core, optional, or skip; do not adopt features merely because another game has them. See `open_world_rpg_systems_audit_v142.md`.

These are recommendations, not automatic requirements. Each must pass a "why is it here?" review for story fit, player value, runtime cost, animation cost, and QA cost before implementation.

## 6. Character, enemy, and animation production

- Kael remains a white-haired, slender young man with early-2000s fantasy proportions and a readable face/silhouette. Fix human scale around a shared unit guide before city expansion: average adult approximately 1.7–1.8 m; door clearance, stairs, furniture, camera, hitboxes, and mount proportions all match.
- Important cast members receive distinct body shape, face, clothing layers, palette, movement, idle behavior, and authored dialogue reactions. Reuse skeletons and body bases for background people, not hero identity.
- Reusable town residents need region-specific hair, clothing, age, body shape, job props, and routine states. Avoid a crowd of identical copies.
- Bosses need a readable silhouette, unique model details, rig proportions, anticipation/recovery cycles, at least one authored phase or tactical change, hit reactions, and a death/release/aftermath scene that follows the boss's role.
- Creatures need distinct behavior as well as a mesh: flee, warn, herd, stalk, defend, ambush, or ignore the player for understandable ecological reasons. Some can be hunted and some protected; none is a pickup-only prop by default.
- Build animation from a compact reusable core set (idle, walk, run, turn, hit, fall, dodge, attack, guard/parry, climb, mount/dismount, interact, talk) and add unique signature animation for major characters/bosses. Facial and body acting should be staged with camera and dialogue beats, not frozen portrait swaps.
- All reachable structures and terrain need collision. Floaters, ground clipping, door loops, unwalkable stairs, and visibly mismatched character/building scale are release blockers.

## 7. Combat, class, and item progression

The six disciplines express different relationships to the world and to combat; they are not six damage multipliers. Each has two or more build paths, a teacher or discovery, class-specific weapon families, a signature defensive/offensive choice, and more than one way to approach required boss mechanics. Unlocks should arrive through story, trainers, discovery, optional bosses, and mastery challenges.

Weapon/armor/accessory records must clearly communicate stats and the effect that changes play. Organize the catalogue into tiers, region sources, class affinities, set or synergy bonuses, and one-time signature rewards. Use shared base meshes/material atlases for low-cost variants, while giving story rewards and late-game discoveries distinct models/effects. Avoid a system where touching a pickup silently equips it; collecting, owning, comparing, and equipping are separate actions.

XP should reward authored quest choices, exploration, field knowledge, combat mastery, and boss resolution at a measured pace. Leveling opens attribute/skill choices; it should not turn required story content into a damage race. Spells and class techniques unlock through trainers, story, regional discovery, and optional mastery, with clear descriptions and previewable effects. Achievements track meaningful play and can offer titles, keepsakes, cosmetics, or optional build rewards; they must not hold the ending or required power hostage. Crafting and forging should use regional materials from authored routes and NPCs, not mandatory repetitive farming.

Balance by chapter and role: test damage/time-to-kill, incoming damage, stamina/mana economy, consumable scarcity, encounter recovery, and level scaling. Boss tells must remain readable on laptop displays; optional challenge content may demand mastery but main-story fights cannot require one hidden class or weapon.

## 8. Art, audio, UI, and presentation bible

### Visual target

Choose stylized, detailed 2000s-era fantasy: hand-authored meshes, readable forms, textured facades, deliberate material variation, warm/cool regional lighting, controlled fog, strong skylines, and animation that gives weight. Keep mesh and texture budgets modest; use baked/simple lighting where useful, visible collision, limited transparent particles, and region-specific prop kits. Avoid photorealism, toy-block forms, shiny flat surfaces, and repeated geometry grids.

### Music and sound

The full soundtrack needs a shared Ashen Crown motif family and distinct exploration identity for every biome. Town, interior, investigation, boss, major cutscene, and changed-return cues derive from the biome or character motif so the score stays cohesive. Boss themes are special: they reshape the local theme around the boss's history and combat phase, leaving space for wind-up/impact SFX. Story cues leave room for emotional, natural dialogue. Music and environmental SFX live on separate controllable buses and crossfade without cutting voice/subtitles.

The prompt pack is `biome_music_prompt_pack_v142.md`. Use the previously authorized web music workflow after the biome roster and prompt pack are reviewed. Generated tracks must be auditioned, checked for loop seams and licensing, compressed and streamed; no unreviewed generator output is a final asset. Voicelines need distinct emotional direction, breath/pause timing, speaker identity, clean subtitle timing, and human listening review. No synthetic voice claim until actual lines are generated and tested.

### UI and usability

Treat the current HUD and title menu as needing a real redesign and in-game review, not as finished because they share colors or frames. Unify title, loading, pause, HUD, inventory, equipment, map, codex, skill trees, shops, help, and save screens through the game's parchment/ash/bronze/indigo identity and intentional typography. Establish clear information hierarchy, a restrained combat HUD, readable objective and interaction cues, deliberate whitespace, consistent iconography, and feedback that explains selection, ownership, danger, and change. The title screen must introduce the world and offer an obvious route into Continue/New Game/Load/Settings/Help/Exit without burying calibration. Use multiple typographic roles, reserving ornamental fonts for short headings. Menus need keyboard and mouse navigation, safe resolution scaling, remapping where feasible, subtitle controls, text scaling, motion reduction, volume sliders, sensitivity/FOV calibration, and robust back/cancel behavior. Gamepad focus is optional PC convenience, not a production gate.

Review every UI surface at the actual laptop resolution and a smaller window, in both bright and dark scenes. Provide context and current selection at every menu depth, visible focus, legible text and contrast, safe margins, concise error/recovery messages, and working back/cancel behavior. The HUD should show only timely play information and let optional/map/journal detail live in menus; compare the default HUD and a reduced-HUD option in blind readability reviews. UI requirements and acceptance checks live in `ui_and_cinematography_direction_v142.md`.

Tutorials should be introduced in context and remain available through a Help/Field Manual page. Quest objectives should not collapse investigation into a mandatory GPS line; offer objective, Chronicle clue trail, map hints, and accessibility aids as compatible levels of assistance.

### Cinematography and scene presentation

Cinematics are a first-class story tool, not a generic camera pan over dialogue. Compose shots around relationships, power, geography, and the physical clue or decision that changes a scene. Use motivated camera movement and distinct rhythms for intimate argument, public ceremony, danger, and environmental revelation. Favor in-engine transitions that preserve control where appropriate, and use authored cuts when a deliberate change of viewpoint carries meaning; no single-camera gimmick is mandatory. Every scene needs planned blocking, camera marks, eyelines, shot timing, acting gestures, light, music/ambience, dialogue/subtitles, skip behavior, and a clean return to control. Keep the opening iconic, allow it to be skipped, and ensure the story remains clear afterward through dialogue and Chronicle records. Research-backed criteria and scene review cards are in `ui_and_cinematography_direction_v142.md`.

## 9. Save, map, and technical baseline

### Save policy

The intended player-facing pattern is GTA-SA-inspired: physical save/rest points in authored safe interiors, a manual archive with **eight slots**, clear previews, explicit overwrite confirmation, and title Continue that lets the player choose a chronicle. Current plan names Valdris Inn, Tidewatch Inn, Greyfen Archive room, Cinderwatch Smithy/guild hearth, Southwatch Tavern, and story-gated Crownscar Warm Room as candidates. A save inside an interior should restore outside that building at its entrance, with objective, inventory, class, world flags, NPC choices, and unlocked routes consistent.

Do not allow automatic quest/progress writes or F5 to silently overwrite a selected manual chronicle. Current code still routes `save_progress_silent()` and F5 to the active save path; this is a blocking issue. The next save implementation batch must separate a recovery checkpoint file from the eight manual slots, expose it as a separate load-only **Last Recovery** entry, and verify that autosaves never mutate manual slots or the user's original legacy file. Do not consider the current save feature complete until this integrity rule passes on disk.

### World representation

Use region-owned sectors near the accepted 512 m groundwork, but design loading based on measured memory/frame targets, not a fixed slogan. Detailed near sectors own collision, interiors, active NPCs, wildlife, combat, and particles. Adjacent sectors use reduced actors/props. Distant land uses terrain silhouettes and skyline landmarks. Quest flags, save-safe IDs, atlas state, NPC decisions, pickups, and route changes persist when geometry unloads. Keep water shorelines and elevation/collision authored and human-walkable.

First map expansion is one fully authored long corridor that tests route scale, biome transition, settlement density, music fade, mount use, fog, terrain seams, and performance. Then expand with the approved atlas, not by scaling all coordinates. Major hubs are built as vertical slices with interiors, workspaces, character routines, interactions, and visual review before being declared complete.

## 10. Production phases and gates

### Phase A — Design lock and production setup (this phase)

- Review this baseline, the biome/quest atlas, and score prompt pack together.
- Produce the canonical map sketch with 20–25 km² bounds, region borders, named biomes, settlements, roads, route gates, hubs, landmarks, and quiet intervals.
- Produce one master chronology, cast sheet, quest ledger template, regional item/bestiary allocation, save-state key registry, asset style guide, and audio cue list.
- Mark every existing project feature as complete, partial, prototype, or planned. Retire obsolete 40–42 km² references from active guidance.
- No new region, class, count target, or major mechanic enters production without a change note explaining story purpose, cost, and what it replaces or shares.

**Exit gate:** a reader can trace the story and travel from Valdris to the ending, explain how every region changes the central conflict, and tell the difference between a region, biome, and settlement. The map and campaign have no unnamed empty gap presented as finished land.

### Phase B — Core playability and save integrity

- Fix player/ground collision, water edges, terrain elevation, structure solidity, scale, camera and traversal recovery.
- Complete eight manual saves, separate recovery file, legacy migration, objective/region preview, restore position and objective, savepoint interaction, overwrite safety, and Help text.
- Test combat, inventory/equipping, class choice, interactions, audio transitions, UI at intended laptop resolution, and a complete short quest loop from fresh start to load.

**Exit gate:** a fresh-save player can finish the opening act, close/reopen the game, load either manual save or recovery, and see consistent place, HUD objective, world flags, inventory, and NPC aftermath. No silent manual-slot overwrite or ground-clipping blocker remains.

### Phase C — One 8–12 hour vertical slice

- Fully dress Valdris, one complete city district (Gullwatch or Cinderwatch), one transition biome and working settlement, one major multi-stage story arc, one side arc, one optional dungeon, two or more classes, signature rewards, wildlife behaviors, one regional boss, unique score cues, emotional scene VO, and a late-return world change.
- Build art/animation/audio/UI from release-intended production rules rather than throwaway silhouettes.
- Conduct blind and hardware playtests. Measure travel time, FPS, memory, quest comprehension, abandon points, save corruption, combat fairness, and how often scenery is mistaken for a boundary.

**Exit gate:** the vertical slice is coherent, attractive, content-dense without being noisy, and stable on the player's laptop. Expand only after external playtests confirm it works.

### Phase D — Region expansion and production

- Sectorize/stream the base; build each transition corridor and hub from the approved map.
- Complete regional arcs and reused systems in coherent batches. After a whole city vertical slice is complete, notify the user for a visual review, as requested.
- Add approved creatures, items, buildings, voices, music, animations, VFX and scenes to content ledgers; test each acquisition, unlock, and aftermath.

### Phase E — Content-complete beta and release

- Freeze main story chronology and all ending routes; finish side-story outcomes and achievements.
- Run save migration/restore tests, collision/walkability checks, quest-state permutations, keyboard/mouse UI tests, audio/VO/subtitle mix tests, laptop memory/FPS tests, accessibility pass, license audit, and a complete human playthrough. Console port/certification and gamepad hardware tests are out of scope.
- Remove placeholder UI, temporary geometry, silent failures, blocked routes, unused content IDs, and debug artifacts. Package a portable build with credits and complete controls/help.

## 11. Definition of done

Do not label the game production-ready or finished until:

- A complete main story beginning, middle, and ending plays without broken quest state; optional arcs preserve continuity.
- The 20–25 km² target is represented by authored, reachable, streamed land and not a huge empty terrain plane.
- Major cities contain multiple connected districts and purposeful landmarks; named biome transitions are distinct and populated enough to justify their travel.
- All core floors, stairs, doors, water margins, ladders, mounts, and boss arenas have reviewed collision and readable navigation.
- The target number of creatures/items/quests is met by distinct behaviors and uses, not duplicate rows. Class and gear balance has been playtested.
- Important characters and bosses have approved models, rigging, animation, emotional dialogue and authored scene staging; each biome and major boss/story moment has approved music or a deliberately silent cue.
- Saving is reliable, manual slots are never silently overwritten, recovery is separate, and legacy data is preserved.
- HUD, menu, settings, journal, inventory, loading screen and help are coherent and usable at the intended resolution and input methods.
- Human playtests and performance tests pass on the player's actual laptop; external asset/audio licenses and credits are complete.

## 12. Changes inspired by other games, with Ashen Crown identity

The system audit uses comparable games for lessons, not templates. High-value candidates are: house-based manual saves and activities; a usable evidence journal and diegetic directions; small chapter-aware NPC schedules; recurring characters who react to consequences; region-specific ecology and routes; and optional discoveries that meaningfully expand player options. Adaptations are only approved when their role in this story is clear. See `similar_games_systems_adaptation_v142.md` for evidence, inference, runtime cost, and pitfalls.

## 13. Planning documents and state

- `production_handoff_v142.md` — required reading order and persistent record of user direction/next batches; read it before each new development session.
- `story_canon_v97.md` — immutable facts and character voice direction.
- `story_and_world_target_v130.md` — current world/story target (updated to 20–25 km² and explicit biome/region/settlement distinction).
- `world_atlas_biome_and_quest_plan_v142.md` — proposed regions, transitions, hubs, arcs, bosses and landscape roles.
- `cast_story_quest_plan_v142.md` — ensemble cast, chapter structure, substantial side-story architecture and quest quality rules. Kael and Mira are co-leads; every chapter must let recurring supporting characters drive consequential story beats.
- `combat_bestiary_equipment_plan_v142.md` — proposed class roles, combat, progression, creature ecology/drops, crafting, and equipment targets.
- `flora_gathering_and_recipe_plan_v142.md` — regional flora, harvest rules, recipes, shops, and story-safe gathering.
- `world_art_audio_pipeline_plan_v142.md` — world scale/routes, city and structure planning, art/audio/animation/VFX pipeline, and laptop budgets.
- `open_world_rpg_systems_audit_v142.md` — research-backed core/optional/skip audit for open-world RPG systems and omitted requirements.
- `ui_and_cinematography_direction_v142.md` — research-backed acceptance criteria for title/menu/HUD, accessibility, scene camera/blocking, atmosphere, and performance.
- `biome_music_prompt_pack_v142.md` — original music generation prompts, shared motifs and cue rules; no tracks generated yet.
- `free_audio_vfx_tools_and_rights_v142.md` — free sound/voice/VFX candidates and per-tool rights cautions; no generated assets yet.
- `asset_source_shortlist_v142.md` — free/open asset sources, creation tools, pack-level license cautions, and acquisition rules.
- `similar_games_systems_adaptation_v142.md` — researched patterns and scoped adaptations for this game.
- `plan_consistency_register_v142.md` — unresolved conflicts and design-lock decisions across the plans.
- `savepoint_saving_design_v141.md` — GTA-SA-inspired save intent; must be updated after recovery/manual separation is implemented and validated.
- `production_readiness_v142.md` — current prototype status. This is not a release-readiness statement.
- `prototype_gap_audit_v142.md` — read-only implementation audit and dependency-first priorities.
- `open_world_rpg_systems_audit_v142.md` — diligence pass on RPG systems and possible omissions.

**Current plan decision:** v142 records the active scope and guardrails. Per the user's instruction to plan comprehensively and then continue development, begin with the dependency-first foundation work in `prototype_gap_audit_v142.md` and `plan_consistency_register_v142.md`: protect manual saves/recovery, review physical collision/scale, then improve the HUD/title flow and build one complete, reviewable corridor slice. Do not wait for a new approval round before executing already-authorized work; only revisit scope when implementation evidence exposes a real design conflict.
