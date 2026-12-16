# The Ashen Crown — Production Roadmap to a Complete RPG

This is a completion plan, not a claim that the listed work is already implemented. A finished open-world RPG requires authored art, audio, design, implementation, playtesting, and platform-specific optimization. The current project is a procedural Godot prototype.

## Current milestone: v44 animation readability
- [x] Pivot-based procedural horse legs
- [x] Speed-responsive horse gait, head motion, tail sway, and body bounce
- [x] Player arm pose recovery after action animations
- [ ] Godot editor import and runtime regression pass
- [ ] Replace procedural models with production character and horse assets

## v45 — Character and animation production
- Create a skinned humanoid hero and a distinct silhouette for each major NPC/faction.
- Author idle, walk, jog, sprint, start, stop, turn-in-place, jump, fall, land, dodge, sword combo, block, parry, stagger, hit, death, cast, mount, and dismount clips.
- Create a horse skeleton with walk, trot, canter, gallop, turn, brake, rear, idle, and rider-seat alignment.
- Use AnimationTree blend spaces and state machines; test root motion only for authored attacks and finishers.
- Add facial/upper-body animation layers for conversations and spellcasting.
- Exit gate: all player locomotion and combat states transition without snapping, foot sliding, or stuck poses.

## v46 — Combat, camera, enemies, and magic
- Add camera obstruction handling, shoulder offset, adjustable sensitivity, and target lock-on.
- Add a three-hit sword chain with recovery windows, stamina costs, block/parry timing, and hit-stop.
- Give enemy archetypes readable windups, recovery windows, stagger, guard break, retreat, flanking, and group spacing.
- Add enemy resistance/weakness data and clear spell counterplay; keep the current three Aether techniques until they are balanced.
- Add a story-earned spell tutorial and unlock path; avoid adding more schools before existing spells have meaningful encounters.
- Exit gate: every enemy attack is telegraphed, dodge/block/parry can be learned, and no combat action soft-locks the player.

## v47 — World art and architecture
- Create modular kits for Valdris, Greyfen, Cinderwatch, Blackpine, High Crown, Westreach, Sunmere, and Southwatch.
- Build reusable walls, corners, roofs, foundations, doors, windows, beams, stairs, chimneys, fences, bridges, docks, and market props.
- Create coherent material sets with albedo, normal, roughness, trim sheets, decals, vertex variation, and region-specific weathering.
- Replace repeated primitive buildings and generic interiors with authored spaces: inn, archive, smithy, barracks, granary, tavern, homes, shops, shrines, and dungeons.
- Exit gate: each region has a unique skyline, settlement center, landmark, interior, lighting palette, and environmental story.

## v48 — World streaming and optimization
- Divide the island into persistent world cells with explicit ownership of NPCs, pickups, quests, and save state.
- Add distance-based visibility, mesh LODs, vegetation impostors, shadow distance tiers, and biome-aware foliage density.
- Load/unload cells without duplicating quest actors or losing world-state changes.
- Profile CPU, GPU, memory, draw calls, and traversal hitches on a defined minimum PC specification.
- Exit gate: long-distance travel and repeated cell transitions do not corrupt state or create unacceptable frame-time spikes.

## v49 — Main campaign and role-playing depth
- Convert the 25-mission story outline into playable missions with objectives, dialogue, encounter spaces, rewards, and consequences.
- Implement the central Heartfire/Crown/Hollowborn mystery with clear character motivations and regional arcs.
- Add companion/faction relationships, meaningful reputation consequences, side quests, journals, and readable quest tracking.
- Implement branching finale states and ensure earlier choices are reflected in dialogue, settlements, and ending scenes.
- Exit gate: the full critical path can be completed from a new save, with all branches and quest states tested.

## v50 — Content, polish, accessibility, and release candidate
- Finish side activities, merchants, crafting/equipment progression, loot balance, wildlife behavior, and world encounters.
- Add final music, ambience, combat feedback, UI sound, subtitles, and mix balancing.
- Add graphics presets, remappable controls, sensitivity options, subtitle settings, readable UI scaling, and accessibility options.
- Add automated checks for resources, save migration, quest-state invariants, and missing references.
- Conduct playtests, fix blockers, tune difficulty/economy, profile target hardware, and produce a release build with known-issues notes.
- Exit gate: clean first-run install, complete campaign playthrough, no progression blockers, verified saves, and performance within agreed target budgets.

## Definition of done
The project is only complete when all milestone exit gates pass in the actual target Godot version, a full new-game-to-ending playthrough succeeds, save/load and quest branches are verified, and the release build has been tested on the stated minimum hardware. Static source checks and a successful ZIP extraction are not substitutes for runtime QA.
