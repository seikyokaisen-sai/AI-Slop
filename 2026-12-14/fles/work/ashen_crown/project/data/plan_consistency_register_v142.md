# Plan Consistency Register — v142

**Status:** Cross-document planning review. This records proposals and unresolved choices; it does not change canon or assert implementation. `story_canon_v97.md` and `character_visual_canon_v120.md` remain authoritative for settled story and character facts.

## Aligned decisions

- **World scale:** active target is 20–25 km² of connected, authored land; the current prototype is only about 0.375 km² and has no runtime terrain streaming. The 40–42 km² target is explicitly retired.
- **Travel:** no fast travel or map teleport. Ferry, mount, carriage, bridge, and lift are physical routes that preserve traversal and geography. The RPG omission audit has been corrected to keep fast travel out of optional scope.
- **Content goals:** roughly 100 main missions, 150 substantial regional/side episodes, and roughly 100 completionist hours are planning targets, not shipped content. The cast plan's ten chapter counts total 100; the side-story allocation totals 150. Treat the hour estimate as a playtest range, not a requirement to pad mission length.
- **Purpose and rewards:** every addition must pass an explicit player-facing purpose check. Major quests have varied authored rewards/consequences; curated random enemy drops add surprise, while story keys, boss signatures, and essential builds stay guaranteed.
- **Plants and crafting:** about 30 named regional flora species are proposed, with roughly 20–24 harvestable and the rest scenic, survey-only, protected, or cultivated. Recipes connect plant use to local NPC work without mandatory farming gates.
- **Survival preparation:** the current direction is two slow, forgiving meters (Provisions for food/water and Exposure for severe weather) with practical item/recipe support, mild recoverable penalties, and a Relaxed option. Durability and upkeep chores remain out of scope.
- **Catalog targets:** 50+ distinct wildlife, 150+ distinct combat enemy archetypes including bosses, and 500+ useful item records remain scope targets. Both plans correctly disallow recolor/affix padding; ledger definitions still need to be written before claiming counts.
- **Ensemble cast:** cast plan and prototype audit now say Kael and Mira are co-leads, not the entire dramatic engine. Supporting characters need independent decisions, scenes beyond Kael/Mira's presence, and later callbacks. The current game has a recurring cast and assets, but their final performance and arc agency are not yet verified.
- **Laptop budget:** plans consistently prefer stylized authored art, measured sector streaming, restrained VFX, bounded active actors and human hardware review. Streaming/performance budgets remain to be measured on the target laptop.
- **Free tool use:** resource survey identifies free SFX/VO/VFX paths and separates tool cost from output rights. Adobe Firefly SFX is the clearest free web SFX candidate; Godot/Blender are the practical route for actual runtime VFX. Online/generated audio still requires dated license/provenance records. Flow Music's release rights remain unconfirmed.
- **UI/cinematics:** the new direction document treats the HUD and title menu as needing redesign and review, not as finished prototype UI. It specifies scene cards, hybrid camera grammar, character blocking, atmosphere, accessibility, laptop-size review, and control restoration; no modern game's layout or signature camera technique is prescribed for copying.

## Decisions to resolve before content production

1. **Ending names are aligned; epilogues still need design:** current code has `ending_extinguished`, `ending_crowned`, and `ending_shared`, labeled The Quiet Season, The Burden Returned, and No One Is Spent. The cast plan now preserves these IDs and labels and expands their narrative stakes instead of adding competing ending names. The “crowned” path must mean temporary public accountability, not hereditary sovereignty; write concrete regional consequences and test continuity before late-game expansion.
2. **Boss aliases are aligned:** Root-Eater is the Blackpine encounter and Root Choir is the shared song/memory around its hollow; Pale Astronomer is the one High Crown boss, with Starless Astronomer as a record epithet. The remaining atlas additions (Reed Marshal, Weir-Keeper, Waystone Guardian, Census Warden, Tide Listener) remain proposed; assign stable IDs and decide which are full bosses, optional encounters, or spatial hazards in one canonical ledger.
3. **New content names and chronology:** Thatchmere/Briar March, Embergrass Reach, Dovetail, Merecross, Sable Downs and their arcs are proposals. Reconcile them with `story_and_world_target_v130.md`, existing quest code and the map route graph before locking. Keep Blackpine/Greyfen as regions and the in-between biome a separate named place.
4. **Scope within hardware/time:** 100 hours, 250 story episodes, 150 combat archetypes and 500 item records is a very large authoring/test burden for a small team. Freeze definitions, reuse animation/material foundations, and set a vertical-slice quality gate; cut or merge entries that fail their quality card rather than expanding only to hit counts.
5. **Accessibility contract:** baseline lists subtitle/text, reduced motion, calibration, remapping, resolution and input support, but some options are qualified “where feasible.” Before implementation, mark each as release-required, stretch, or excluded, and define actual controls/settings plus smallest supported display. The current settings UI is not proof that all accessibility behaviors work.
6. **VO finalization:** the user wants emotional natural lines. TTS is useful for scratch/timing; no free web TTS was verified as a dependable final acting workflow for a large cast. Choose per role whether reviewed synthetic performance is acceptable or a human recording/actor permission budget is needed. No real-person imitation/cloning.
7. **Production tool rights:** preserve the exact selected model, voice pack, tier and terms when generating. TTSMaker browser and cloud voices have different rights; Kokoro model and voice/runtime licenses are separate; Flow Music terms need direct account/product review before shipping. Do not put unreviewed outputs in release assets.

## Dependency order supported by the documents

1. Freeze canon, ending models, chronology, boss IDs, map bounds/regions/biomes and cast agency matrix.
2. Create linked ledgers with stable IDs for quests, characters, places, items, species, bosses, progression unlocks, save flags, audio/VFX, and licenses.
3. Close save integrity (manual slots separate from recovery) and physically review ground/collision/traversal before expanding terrain.
4. Profile the actual laptop; establish sector/streaming contracts and complete one full corridor plus one city district vertical slice.
5. Review ensemble scene presence and consequence, combat/equipment loop, art/rigging, VFX, music/SFX/VO, UI/accessibility and save/load together in that slice.
6. Scale content only after human playtest/review passes; retain a per-item acceptance state so planned and implemented counts never blur.

## Current state: do not mislabel

The new biome atlas, ending proposals, cast expansions, additional bosses, game-wide content counts, audio prompts and generated-tool recommendations are pre-production proposals. The current prototype does have a multi-region base, a recurring cast, six class names, combat/progression, audio cues and custom UI/art. It remains far below the planned map/content scope; save recovery separation, human collision/scale review, streamed land, final character quality and complete ensemble story are open blockers (`production_readiness_v142.md`, `prototype_gap_audit_v142.md`).
