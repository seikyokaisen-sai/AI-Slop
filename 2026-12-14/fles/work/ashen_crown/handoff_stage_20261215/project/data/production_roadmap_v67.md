# Production roadmap — v67 onward

## v67: Regional exploration and story continuity (implemented)
- [x] Add one optional, persistent Echo Shrine to each of the eight regions.
- [x] Connect the shrines into a coherent optional mystery that complements the seven guardian revelations.
- [x] Reward discoveries and completion without altering the existing save schema.
- [x] Add distinct low-poly silhouettes and restrained regional emissive colors.
- [ ] Verify shrine interaction, reward idempotency and save/load in Godot 4.3.

## v68: Authored world traversal and encounter quality
- Audit every road, bridge, stair, doorway, dungeon entrance and regional transition for slope, collision and headroom.
- Add a small number of authored traversal landmarks: cliff paths, switchback climbs, collapsed crossings and hidden overlooks.
- Give each region a signature ambient encounter and a non-combat discovery, with no repetitive checklist filler.
- Improve enemy telegraphs, recovery windows and encounter staging; keep combat readable at the existing camera distance.
- Review companion presence and story reactions against the existing guardian and dialogue flags before adding new persistent systems.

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
