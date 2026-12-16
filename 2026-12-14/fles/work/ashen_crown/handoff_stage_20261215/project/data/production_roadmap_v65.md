# Production roadmap — v65 onward

## v65: Production validation workflow (implemented)
- [x] Correct project metadata so the editor title matches the archive milestone.
- [x] Add a Windows launcher for Godot 4.3 headless editor import and GDScript parsing.
- [x] Add a bounded headless main-scene startup check and timestamped logs.
- [ ] Run the included validator on the developer's Windows machine and resolve every parser/import/startup error before expanding gameplay systems.
- [ ] Capture an in-editor screenshot and a short gameplay recording to assess camera, lighting, animation, UI scale and traversal.

## v66: World art and traversal pass
- Replace the most visible placeholder meshes with modular authored assets while retaining the low-poly early-2000s visual language.
- Add coherent settlement kits, road props, regional foliage, landmarks and interiors.
- Audit roads, bridges, stairs, doorways, dungeon passages and biome transitions for collision, slopes, headroom and navigation.
- Add distance-based updates and lightweight LOD for large props and NPC routines where profiling proves useful.

## v67: Campaign content and progression
- Complete the main campaign arc and companion questlines.
- Add equipment sets, relics and meaningful regional rewards.
- Add story-state variations to settlements, NPC dialogue and regional events.
- Ensure optional content deepens the Crown mystery instead of competing with it.

## v68: Release candidate and regression
- Run Godot editor import and GDScript parser checks on every build.
- Complete a campaign playthrough and all seven dungeon playthroughs.
- Test old saves, new saves, dungeon saves, exit/return, death/retry and boss restoration.
- Profile low-end performance and check audio/UI/accessibility settings.
- Package only after runtime and regression gates pass.

## Non-negotiable quality gates
- No feature is complete until it is playable and save/load safe.
- Every visual asset must use the established material palette, silhouette language and early-2000s presentation.
- Every dungeon must remain navigable with clear puzzle affordances and readable boss arenas.
- No new feature may break existing quest, combat, UI or save systems.
- Never claim runtime validation unless the project has actually been imported and played in Godot.
