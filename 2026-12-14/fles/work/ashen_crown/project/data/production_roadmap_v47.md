# The Ashen Crown — Production Roadmap v47 onward

This roadmap uses the requested GTA: San Andreas-level systemic depth as a long-term ambition, not as a claim that a small prototype can match that production scale immediately. The target remains a dark-fantasy action RPG with a distinct identity.

## v47 — Character production + living-world foundation
### Implemented in this archive
- [x] Local player-following precipitation emitter with clear, overcast, and rain states.
- [x] Gradual weather intensity transitions and weather-responsive fog / ambient lighting.
- [x] Persistent time of day, weather state, and weather transition timer in save metadata v13.
- [x] Weather and day-phase readout in the compass/status line.
### Still required for the full milestone
- [x] Replace capsule-and-box humanoid placeholders with a layered stylized low-poly fantasy character kit and articulated limb pivot hierarchies for player, civilians, guards, and enemies.
- [ ] Upgrade pivot rigs to weighted skinned meshes with Skeleton3D / AnimationPlayer clips, facial variants, and creature-specific silhouettes.
- [x] Connect player locomotion and combat poses to articulated arm and leg hierarchies; attach the sword to the right-hand pivot.
- [ ] Add authored AnimationPlayer clips for locomotion, turn-in-place, attack chains, hit reactions, death, horse riding, and mounted combat.
- [ ] Add rider/horse IK, equipment silhouettes, facial variation, hair, cloth simulation or authored cloth motion, and material variants.
- [ ] Validate weather particles, lighting, save migration, and frame pacing in Godot 4.3+.
- Exit gate: the major cast has consistent production-ready rigs and animation coverage; weather and clock survive save/load and do not create unacceptable frame-time spikes.

## v48 — Detailed cities, interiors, dungeons, and architecture
- [x] Improve the shared town-house kit with stone plinths, timber framing, shutters, door hardware, roof trim, and chimneys.
- [ ] Build distinct modular architecture kits for Valdris, Greyfen, Cinderwatch, Blackpine, High Crown, Westreach, Sunmere, and Southwatch.
- [ ] Give each settlement a readable street plan, skyline, landmark, civic space, shops, homes, and faction presence.
- [ ] Replace generic generated rooms with authored interiors that have navigation, usable doors, furnishing logic, lighting, and environmental storytelling.
- [ ] Build multi-room dungeons with gates, traversal puzzles, enemy encounters, shortcuts, rewards, and return routes.
- [ ] Add collision/navigation validation for stairs, bridges, doors, ramps, and building entrances.
- Exit gate: every major region has distinct architecture and at least one authored interior or dungeon that supports a complete playable encounter.

## v49 — Persistent open world
- [ ] Partition the island into world cells with explicit ownership of NPCs, wildlife, pickups, enemies, quests, and world-state changes.
- [ ] Stream cells without duplicating actors, resetting defeated enemies, or losing changes when the player leaves and returns.
- [ ] Upgrade NPC schedules into role-based routines with work, travel, rest, reactions, relationships, and safe navigation around obstacles.
- [ ] Add wildlife ecology: species-specific habitats, feeding, fleeing, predator/prey interactions, and respawn rules.
- [ ] Expand weather to regional conditions, wind, storms, wet surfaces, and weather-dependent NPC / wildlife behavior.
- [ ] Add ambient world events such as patrols, caravans, raids, rescue scenes, and discoveries.
- Exit gate: a long play session across multiple regions preserves world state and schedules through cell transitions and save/load.

## v50 — Full campaign, factions, economy, and side activities
- [ ] Turn the 25-mission outline into playable objective chains with dialogue, encounter spaces, rewards, failure/retry rules, and consequences.
- [ ] Complete faction reputation with persistent hostility, access, prices, allies, patrols, and branching outcomes.
- [ ] Add companions, relationship progression, recruitable support, and companion-specific quest arcs.
- [ ] Build a coherent economy: supply/demand, regional inventories, meaningful prices, crafting, repairs, equipment tiers, and reward balance.
- [ ] Add side activities: hunting, fishing, bounty contracts, courier work, arena trials, treasure maps, gathering, and faction jobs.
- [ ] Add multiple endings and ensure regional state and major choices are reflected in the finale.
- Exit gate: the full critical path is playable from a new save; side systems are integrated, balanced, and do not block progression.

## v51+ — Advanced AI, world events, RPG depth, optimization
- [ ] Improve combat AI with archetype tactics, group coordination, defensive responses, boss phases, and readable counterplay.
- [ ] Add systemic interactions between factions, settlements, economy, weather, wildlife, and world events.
- [ ] Expand RPG systems with skills, perks, crafting specializations, status effects, reputation perks, and build variety.
- [ ] Add robust accessibility, remappable controls, subtitle options, graphics presets, UI scaling, and save management.
- [ ] Add automated checks for missing resources, save migrations, quest invariants, collision/navigation coverage, and progression blockers.
- [ ] Profile CPU, GPU, memory, draw calls, and traversal hitches on minimum target hardware; add LODs, impostors, occlusion, and streaming budgets.
- [ ] Conduct full new-game-to-ending playthrough QA and regression testing on target hardware.
- Exit gate: performance and stability targets are measured and met; all critical content and save paths are verified in the actual Godot runtime.

## Production principles
1. Prefer authored assets and authored spaces for important characters, landmarks, and missions; procedural generation should support variety, not replace direction.
2. Keep systems data-driven and save-compatible. Every new persistent field needs a safe default and a migration test.
3. Build systemic depth in layers: first reliable state, then interactions, then content, then polish.
4. Do not describe a feature as complete until it has been tested in the Godot runtime.
5. GTA: San Andreas is a benchmark for breadth and interlocking activities, not a visual or genre template. The Ashen Crown keeps its own tone, lore, and combat identity.
