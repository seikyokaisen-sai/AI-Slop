# v144 — Traversal, mounts, and development tools

## Implemented

- Added a contextual human mantle over reachable low static obstacles. It checks obstacle height, a clear floor beyond the obstacle, and capsule clearance at the landing. High walls and blocked landings remain impassable; mounted players are excluded. Authored ladders remain separate.
- Added a small, cooldown-limited hop for the ground mount. It uses ordinary player collision and gravity, does not start the human mantle, and cannot be used by the Galestrider. It is intended for modest trail clutter, not ledges or story gates.
- Ground-mount placement now samples streamed terrain, so the horse visual follows the terrain surface in streamed country instead of using only the legacy island sampler.
- Added focused QA for low-fence mantle, high-wall and blocked-landing refusal, return to grounded movement/save position, mount mantle exclusion, bounded horse hop/cooldown, Galestrider exclusion, and ground-mount height sampling against streamed terrain.

## Scope and remaining work

- Mounts currently remain prototypes: the player capsule supplies collision, and the mount is attached visually. This slice does not add mount-specific body collision, slope refusal, narrow-route dismount handling, mounted animation sets, wildlife species, or a full flight model.
- Validate each mount against its intended routes, body clearance, slope limits, door/interior restrictions, safe dismounts, and story gates as those routes are authored. The spatial contract remains the acceptance source.
- Automated scene simulation is not human visual approval or laptop hardware playtesting.

## Focused verification

- `Godot_v4.8-stable_win64_console.exe --headless --path . --script work/qa_contextual_mantle_v144.gd`
- `Godot_v4.8-stable_win64_console.exe --headless --path . --script work/qa_thatchmere_world_integration_v143.gd` — passed evidence-first, legacy save repair, rumor/Journal, investigation, choice, reward, achievement, and save/reload.
- `Godot_v4.8-stable_win64_console.exe --headless --path . --script work/qa_thatchmere_route_v143.gd` — passed 94 deck collision rays, seven grounded waypoints, and nine-sector residency cap.
- `Godot_v4.8-stable_win64_console.exe --headless --path . --script work/qa_thatchmere_continuous_walk_v144.gd` — passed a 740.0 m full-rate controller walk (5,641/5,641 frames grounded), crossed one sector boundary, and stayed within nine active sectors; endpoint was within the strict 2.2 m target.
- `Godot_v4.8-stable_win64_console.exe --headless --path . --script work/qa_creative_test_console_v144.gd` — passed session-only F8 sandbox and save lock checks.
- Headless Godot editor scan completed cleanly; main-scene boot completed 120 frames without errors.
