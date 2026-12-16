# The Ashen Crown — Roadmap after v46

## v46 — Combat and targeting foundation (source implemented; runtime QA pending)
- [x] Hostile target lock with range/facing filters and stale-target cleanup
- [x] Player facing assistance while locked
- [x] Forgiving short-range melee overlap query
- [x] Three-step combo damage progression
- [ ] Verify targeting and hit registration in Godot runtime
- [ ] Add block/parry, enemy attack telegraphs per archetype, stagger, poise, and boss phases

## v47 — Character production
- Replace procedural humanoid primitives with authored, rigged character assets.
- Add locomotion, turn-in-place, attacks, hit reactions, death, horse riding, and mounted combat animation sets.
- Add equipment silhouettes, facial variation, hair, cloth, and material variants.

## v48 — World production
- Build authored settlement kits and distinct interiors for every region.
- Add collision-aware roads, bridges, traversable buildings, dungeons, landmarks, and environmental storytelling.
- Replace repeated procedural dressing with designed points of interest.

## v49 — Open-world systems
- Add cell-based streaming with persistent quest/NPC/pickup state.
- Add navigation meshes, obstacle-aware NPC movement, schedules, wildlife ecology, weather, and world events.
- Profile CPU/GPU/memory and traversal hitches on minimum target hardware.

## v50 — Campaign and release candidate
- Turn all 25 planned missions into playable objective chains with dialogue, rewards, fail/retry rules, and consequences.
- Complete faction reputation, companions, side quests, economy, crafting, equipment progression, and endings.
- Add remappable controls, accessibility settings, subtitles, graphics options, automated resource/save checks, and full playthrough QA.

## Completion standard
GTA: San Andreas is a scope and systemic-depth reference, not a realistic one-pass deliverable. The project should only be called complete after all campaign content is playable, world transitions and save/load are verified, critical progression blockers are absent, and performance is measured on agreed target hardware. Static checks and successful ZIP extraction do not establish runtime correctness.
