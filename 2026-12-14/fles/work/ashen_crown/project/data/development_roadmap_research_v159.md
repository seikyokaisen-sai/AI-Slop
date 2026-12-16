# Development Roadmap Research — v159

**Scope:** Production methodology for an English, offline, single-player PC open-world RPG. This note synthesizes the repository's existing GDC and accessibility references with conservative vertical-slice practice. Live web retrieval was unavailable in this session, so no claim is made that a page was freshly audited. Recheck the source terms and content before commercial asset use.

## Primary references already identified

1. [GDC 360 Approach: Level Design for Open World Missions](https://www.gdcvault.com/play/1023140/Level-Design-Workshop-360-Approach) — objective direction and spatial approaches in open worlds.
2. [From *Skyrim* to *Starfield*: Level and Quest Design Collaboration](https://www.youtube.com/watch?v=oLjVwfUABvw) — shared location/quest ownership and cross-team dependencies.
3. [Godot 3D performance optimization](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d.html) — culling, draw cost, collisions, memory, and profile-led optimization.
4. [Godot scripting and Autoloads](https://docs.godotengine.org/en/stable/tutorials/scripting/singletons_autoload.html) — shared-state tradeoffs; useful for cautions against making the world script a global content dump.
5. [Xbox Accessibility Guidelines](https://learn.microsoft.com/en-us/gaming/accessibility/guidelines) — input, navigation, text, subtitles, motion, and accessible feedback.
6. Repository planning evidence: `production_baseline_v142.md`, `prototype_gap_audit_v142.md`, `open_world_rpg_systems_audit_v142.md`, `world_spatial_contract_v149.md`, `story_and_world_target_v130.md`, and `plan_consistency_register_v142.md`.

## Shipped-production pattern

The roadmap is dependency-first, not feature-count-first:

- **North-star and vertical slice are separate:** an aspiration for 20–25 km² is not evidence of a playable world.
- **World and mechanics precede story scale:** navigation, traversal, combat, interaction, save, and consequence must be stable before a 100-mission campaign is authored.
- **One representative route proves the pipeline:** a route must include a settlement/district, a biome transition, landmarks, physical collision, NPC service, one consequential side beat, combat or resolution, state save/load, and laptop review.
- **Quest, NPC, place, item, species, boss, and save systems use stable IDs:** text names are display labels, not state keys.
- **The 3D scene matrix precedes character expansion:** idle, move, stop/start, talk, inspect, hit, attack, guard, dodge, spell, climb, mount, defeat, and aftermath must be tested.
- **Measured scale precedes acreage expansion:** stream terrain and authored owners first; expand draw cost, active actors, collision, audio, and memory one district at a time.
- **Fail-forward is mandatory:** timing, missed clues, or optional dialogue must not brick required story progress or unique evidence.

## Required stages

### Phase 0 — Lock the first shareable experience

Exit only when:

- The first route and opening sequence are documented with stable IDs.
- All existing canon contradictions are resolved or intentionally represented as in-world testimony.
- Save/recovery, New Journey, and legacy migration contracts are explicit.
- One opening scene can be repeated from fresh, Continue, recovery, and manual save.
- The fixed support target is documented: HD 1280×720, keyboard/mouse, compatibility renderer, Low preset.

### Phase 1 — Foundations and tooling

Priority:

1. World script responsibility split and stable quest/state interfaces.
2. Quest evidence ledger and chapter/objective recap.
3. Save schema migration and encounter reset.
4. Collision/traversal acceptance route.
5. Character/animation clip and gameplay-verb matrix.
6. Settings/input/accessibility behavior checks.

Do not add a new regional story until a stable ledger record and state owner exist.

### Phase 2 — One complete opening vertical slice

The opening is a real player loop, not a cinematic:

- Walk from Valdris spawn to Mira and interact.
- Explore a physical first clue route with route choices.
- Use combat tells, guard/dodge/parry, combat interruption, and a consequence.
- Enter a real mill interior.
- Record evidence from a physical trace, testimony, and official record.
- Return to the village and show aftermath in NPC lines, routines, or props.
- Complete save/Continue/recovery/New Journey.
- Review at 1280×720 and 960×540 on real input and, later, the target laptop.

Only after this passes may a second mission family be considered complete.

### Phase 3 — One complete settlement and route slice

Gullwatch or Thatchmere is a strong first settlement gate:

- Distinct gate, market, work, residential, civic, harbor or toll district.
- Several enterable interiors with safe approach/exit.
- Named NPC work/rest/story positions.
- One signaled destination route to the next biome.
- One service, one side arc, one encounter, and one visible consequence.
- Physical boat/pier, bridge, or lift behavior if used by the route.
- Stream ownership for terrain, props, NPCs, fauna, collision, and audio.

Do not multiply the district before this slice passes human traversal and performance.

### Phase 4 — Content pipeline

After the settlement slice:

- Reuse the proven state, world, encounter, quest, animation, UI, and audio contracts.
- Add regions and arcs one at a time.
- Reconcile catalog names and ledger IDs.
- Replace proposed item/species/boss counts with implemented, purpose-linked entries.
- Build a recurring ensemble matrix with independent scenes and callbacks.

### Phase 5 — Campaign scale

Scale only after:

- One low-end representative route is stable.
- One representative settlement district is stable.
- One opening mission and one side arc survive save/return/reload.
- The active actor, draw-call, texture, memory, and load-hitch budgets are measured.

Then add campaign movements and side stories in dependency order. A mission only counts as implemented after data, world source, gameplay, reward/access, save behavior, and human review pass.

### Phase 6 — Friend-share release gate

Required:

- Windows build and fresh journey.
- Manual save slots and recovery isolation.
- Legacy save migration on a project copy.
- 1280×720 Low and supported smaller layouts.
- Target-laptop frame, memory, and load-hitch check.
- Main/side quest fail-forward review.
- Collision/interior/shore/stair review.
- Audio, subtitle, remapping, focus, text, motion, and settings persistence.
- License/provenance ledger.
- Human opening-to-first-regional-gate playthrough.

## Immediate Ashen Crown priority change

The Tavin arc and late custody/finale work move behind foundation and opening settlement gates.

**v161 progress:** Valdris now has an authored earth road and signpost from the village well to the mill, an enterable post-fight interior, and the Memory Seal encounter inside it. Automated real-controller QA walks the opening loop and checks manual Chronicle, recovery Continue, and New Journey. This does not close Phase 2 until human visual/traversal review passes.

Gullwatch's market-to-quay junction now has Gate/Market and Quay/Ferry wayfinding, and the ferry gangplank has a 2.2 m collision opening in its near-side rail. Automated controller QA passes the quay approach, ferry boarding, return, and wayfinding checks. This is a traversable harbor route, not the complete Phase 3 district: gate/work/residential/civic areas, services, full interior coverage, ferry departure gameplay, and human/performance review remain open.

Remaining order:

1. **Opening acceptance:** human-review the continuous Valdris route/interior and its after-combat state at supported resolutions; finish any usability or visual blockers.
2. **Gullwatch district:** turn the existing harbor geometry into a complete readable district: gate, market, work, archive, pier, service, NPC routine, route choice, and physical return.
3. **Combat/interaction matrix:** validate the real opening fight and a settlement encounter with animation, hit, dodge, guard, spell, save, and reset.
4. **Performance review:** measure a representative route and one district before map expansion or more story.
5. **Only then:** continue Tavin, regional arcs, and campaign missions within the proven contracts.

This replaces a story-first backlog with a world-first, vertical-slice-first backlog.
