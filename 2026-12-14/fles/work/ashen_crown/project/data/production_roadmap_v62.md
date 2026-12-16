# Production roadmap — v62 onward

## v62: Cohesion, assets and regression fixes (implemented in this pass)
- [x] Create six reusable tileable material maps and six matching normal maps.
- [x] Apply the new materials to the shared dungeon architecture.
- [x] Add seven region-specific dressing treatments without changing puzzle paths.
- [x] Correct save restoration precedence for canonical player positions versus legacy expansion return positions.
- [x] Validate rune progress as a contiguous sequence and repair malformed progress flags.
- [x] Correct the distant-biome HUD region labels.
- [ ] Import and playtest the project in Godot 4.3; tune texture scale, collision and lighting in-engine.

## v63: Campaign director and consequential world events
- Build a reusable cutscene director with camera rails, actor blocking, subtitle timing, animation cues, music stingers and skip handling.
- Connect regional seal victories to campaign chapters and consequential dialogue.
- Expand each dungeon witness account into a story beat that affects later conversations.
- Add authored regional events that change after key story milestones.
- Add companion scenes only after companion AI, follow distance, combat participation and save behavior can be tested together.

## v64: Character, combat and animation integration
- Review player and enemy rigs, weapon attachment points, attack readability and animation blending.
- Add bespoke guardian silhouettes and region-specific attack tells.
- Make magic interactions consistent across combat, puzzles and environmental objects.
- Test lock-on, dodge, parry, heavy attacks and spell interruption against every guardian.

## v65: World art and traversal pass
- Replace the most visible placeholder meshes with modular authored assets.
- Add coherent settlement kits, road props, regional foliage, landmarks and interiors.
- Audit roads, bridges, stairs, doorways, dungeon passages and transitions for collision, slopes, headroom and navigation.
- Add LOD and distance-based updates for large props and NPC routines.

## v66: Campaign content and progression
- Complete the main campaign arc and companion questlines.
- Add equipment sets, relics and meaningful regional rewards.
- Add story-state variations to settlements, NPC dialogue and regional events.
- Ensure optional content deepens the Crown mystery instead of competing with it.

## v67: Release candidate and full regression
- Run Godot editor import and GDScript parser checks.
- Complete a campaign playthrough and all seven dungeon playthroughs.
- Test old saves, new saves, dungeon saves, exit/return, death/retry and boss restoration.
- Profile low-end performance and check all audio/UI/accessibility settings.
- Package only after the runtime and regression gates pass.

## Non-negotiable quality gates
- No feature is complete until it is playable and save/load safe.
- Every visual asset must use the established material palette, silhouette language and early-2000s presentation.
- Every dungeon must remain navigable with clear puzzle affordances and readable boss arenas.
- No new feature may break existing quest, combat, UI or save systems.
- Never claim runtime validation unless the project has actually been imported and played in Godot.
