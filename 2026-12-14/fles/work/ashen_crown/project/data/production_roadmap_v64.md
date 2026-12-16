# Production roadmap — v64 onward

## v64: Combat readability pass (implemented in this increment)
- [x] Add a clear target-lock reticle with distinct guardian color treatment.
- [x] Clean up target feedback when lock is released, invalidated, defeated, or out of range.
- [x] Preserve existing damage, stamina, save and enemy AI tuning.
- [ ] Verify reticle placement and visibility against all seven guardian silhouettes in Godot 4.3.
- [ ] Playtest lock-on, dodge, parry, heavy attacks, spell interruption and boss phase changes against every guardian.
- [ ] Tune animation blending and weapon attachment only after in-engine inspection of the current procedural rigs.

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
- Package only after runtime and regression gates pass.

## Non-negotiable quality gates
- No feature is complete until it is playable and save/load safe.
- Every visual asset must use the established material palette, silhouette language and early-2000s presentation.
- Every dungeon must remain navigable with clear puzzle affordances and readable boss arenas.
- No new feature may break existing quest, combat, UI or save systems.
- Never claim runtime validation unless the project has actually been imported and played in Godot.
