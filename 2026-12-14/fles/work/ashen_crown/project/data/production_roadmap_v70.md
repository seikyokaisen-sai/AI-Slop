# Production roadmap — v70 onward

## v70: A Living World
- [x] Add occupation-specific props to named residents using existing articulated hand pivots.
- [x] Preserve existing NPC schedules, dialogue and save compatibility.
- [ ] Inspect prop scale, grip alignment and clipping in Godot at idle, walk and run.

## v71: Character art and animation polish
- Expand silhouette variation for guards, civilians, regional enemies and named characters.
- Add clearer animation transitions and distinct role idles without fighting existing combat/locomotion tracks.
- Evaluate whether selected hero/guardian characters should move to imported skeletal GLB rigs while retaining the lightweight pivot rig for background NPCs.

## v72: Settlement density and regional life
- Add authored street props, workstations and small ambient activity loops to existing settlements.
- Ensure each biome has a distinct prop/architecture kit and readable landmarks.

## v73: Combat, dungeons and campaign integration
- Validate enemy telegraphs, boss phases, dungeon puzzle flow and story dependencies.

## v74: Production candidate and regression
- Run Godot import/parser checks, gameplay route tests, save/load tests and performance profiling.
- Package only after runtime and regression gates pass.

## Non-negotiable quality gates
- No feature is complete until it is playable and save/load safe.
- Preserve the early-2000s low-poly visual identity.
- Never claim runtime validation unless the project has actually been imported and played in Godot.
