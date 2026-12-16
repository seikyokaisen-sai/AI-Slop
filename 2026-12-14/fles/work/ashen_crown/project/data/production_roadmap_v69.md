# Production roadmap — v69 onward

## v69: Character Motion & Presentation
- [x] Add swing/stance foot rhythm to player locomotion.
- [x] Add subtle upper-body counter-sway.
- [x] Add secondary NPC breathing and head-settle motion without replacing existing walk/run clips.
- [ ] Inspect all player and NPC rigs in Godot at walk, sprint, guard, attack, dodge and hit states.
- [ ] Tune foot contact and transitions against actual gameplay capture.

## v70: World density and regional life
- Improve settlement silhouettes and modular prop variety while preserving the established low-poly palette.
- Add more ambient regional activity and encounter staging after traversal paths are verified in-engine.
- Improve regional sound transitions and weather readability with bounded performance cost.

## v71: Combat and enemy readability
- Review enemy telegraphs, recovery windows, hit reactions and boss phase readability.
- Validate target lock, dodge invulnerability, guard/parry timing and damage feedback.

## v72: Campaign integration and dungeon polish
- Review quest dependencies, regional story consequences, dungeon puzzle clarity and reward pacing.
- Test old-save compatibility and all persistent discoveries.

## v73: Production candidate and regression
- Run Godot editor import/parser checks, full gameplay route tests, save/load tests and low-end performance profiling.
- Package only after runtime and regression gates pass.

## Non-negotiable quality gates
- No feature is complete until it is playable and save/load safe.
- Preserve the early-2000s low-poly visual identity; do not chase photorealism.
- Never claim runtime validation unless the project has actually been imported and played in Godot.
