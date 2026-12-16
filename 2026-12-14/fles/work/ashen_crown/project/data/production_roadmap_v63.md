# Production roadmap — v63 onward

## v63: Campaign director and consequential world events
- [x] Add a reusable lightweight campaign event director with subtitle timing and skip/advance handling.
- [x] Connect all seven regional guardian victories to distinct story beats.
- [x] Persist regional event and chapter milestone flags through the existing save field.
- [x] Add event accounts to the Chronicle/codex.
- [ ] Add camera rails, actor blocking, and authored animation cues after in-engine staging tests.
- [ ] Expand witness accounts into later NPC dialogue variants and settlement-state changes.
- [ ] Run Godot 4.3 parser/import and playtest every guardian victory, save, reload, and skip path.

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
- Package only after runtime and regression gates pass.

## Non-negotiable quality gates
- No feature is complete until it is playable and save/load safe.
- Every visual asset must use the established material palette, silhouette language and early-2000s presentation.
- Every dungeon must remain navigable with clear puzzle affordances and readable boss arenas.
- No new feature may break existing quest, combat, UI or save systems.
- Never claim runtime validation unless the project has actually been imported and played in Godot.
