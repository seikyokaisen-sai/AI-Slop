# Production roadmap — v68 onward

## v68: World Traversal & Encounter Design
- [x] Add authored traversal routes with terrain-following physical footing.
- [x] Add regional overlooks and lore discoveries that reward exploration.
- [x] Persist route discoveries through the existing save-compatible world flags.
- [ ] In Godot, test route collision, jump clearance, player approach angles and save/load idempotency.
- [ ] Stage signature ambient encounters at route approaches only after route navigation is verified in-engine.

## v69: Character and world presentation
- Review character silhouettes, material response, animation transitions and foot contact in-engine.
- Replace the most visible remaining placeholder props with modular authored kits that match the established low-poly palette.
- Improve regional ambient sound transitions and weather readability without increasing baseline cost unnecessarily.

## v70: Regression and release-candidate preparation
- Run Godot editor import and GDScript parser checks on every build.
- Test old saves, new saves, all eight Echo Shrines, all seven dungeons, guardian restoration, death/retry and exit/return.
- Profile low-end hardware, inspect UI scale and verify audio/accessibility settings.
- Package only after runtime and regression gates pass.

## Non-negotiable quality gates
- No feature is complete until it is playable and save/load safe.
- Optional content must deepen the Crown mystery rather than compete with the main story.
- Every new landmark must use the shared terrain surface and be reachable without unintended collision traps.
- Never claim runtime validation unless the project has actually been imported and played in Godot.
