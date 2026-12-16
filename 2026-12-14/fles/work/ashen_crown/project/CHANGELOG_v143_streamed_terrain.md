# v143 — Streamed terrain, Briar corridor, and regional audio

## Implemented

- Added `WorldTerrainStreamer`, which builds a maximum 3×3 neighborhood of 512 m mainland sectors around Kael, one tile per frame, and frees generated tiles outside the neighborhood.
- Added deterministic seeded height fields, a smooth transition from the unchanged legacy height function, matching 4 m render/collision samples, shared world-space normals, and a 4 m exclusion guard around legacy terrain bounds.
- Added the first integrated Briar March/Thatchmere route slice: an approximately 750 m physical causeway, collision-backed hamlet/tollhouse interior, distinct Ada Venn and Sella Morn workwear silhouettes, the Reed Marshal route echo, and the four-beat Parish Road investigation with three record-custody outcomes.
- Persisted evidence/choice/reward state through the existing string-array save contract; added the Reed-Knot Charm as a real equippable memory relic, 180 once-only XP, and a named achievement. New Journey resets the route echo, board, actors, and aftermath props.
- Added original Briar March score/ambience/ferry-chain SFX and routed them through regional crossfades. Routed nine user-supplied region WAVs to Blackpine, Cinderwatch, Crownscar, Greyfen, High Crown, Southwatch, Sunmere, Vesper Strand, and Westreach; the Downloads originals remain unchanged. Source WAVs add about 136 MB; Godot's QOA imports total about 26 MB.
- Corrected regional WAV loop-end calculation to use `get_length() * mix_rate`, so imported stereo music/ambience loop through their full sample-frame duration.
- Added Briar March classification and retained the established four current terrain IDs.
- Legacy terrain render/collision is hidden/disabled when the player is over 512 m from its bounds and restored when the player returns. Legacy terrain remains resident to preserve exact return geometry.
- Documented the fixed 9×9 grid’s zero-anchored bounds [-2048,2560) on each axis. The planned extent is offset +256 m; it is not centered on the current island.
- Corrected WAV loop-end calculation to use `get_length() * mix_rate` with validity guards, so imported stereo music/ambience loop through their full sample-frame duration.
- Corrected below-world recovery to query the streamed height sampler when outside the legacy island; this prevents the old island heightfield from falsely snapping a traveler back to the Valdris spawn in streamed country.
- Added full causeway collision-ray coverage plus seven widely spaced real-player waypoint-settle and sector-residency checks. This verifies the route's physical foundations but does not claim a continuous playthrough.

## Verification

- `work/qa_terrain_streaming_v143.gd`: PASS. Nine-sector bound, adjacent actual mesh-edge chain (129 samples, 0 height delta), deterministic seams, Thatchmere ray collision, grounded player movement, multi-boundary unload, and legacy visibility/collision restoration pass.
- `work/qa_terrain_cache_v142.gd`: PASS. 885 surface samples, 325 seam vertices, max height error 0.0000009421, max normal error 0.0000884137, max collision error 0.0000007067; the original four-sector terrain remains unchanged.
- `work/qa_audio_mix_transitions_v143.gd`: PASS after the stereo loop-frame correction.
- `work/qa_thatchmere_world_integration_v143.gd`: PASS dispatch, map rumor, Field Journal status, gated evidence, signal resolution, choice, XP/relic/achievement, save/reload, recovery regrant, and New Journey reset.
- `scenes/thatchmere_corridor_qa.tscn`: PASS scene build/interior/dispatch/evidence/choice/aftermath/reward/save restore.
- `work/qa_briar_region_audio_v143.gd`: PASS Briar music/ambience routes, ferry-chain SFX, mute/unmute, Valdris crossfade, full-stream looping and audio-player reuse.
- `work/qa_downloaded_region_music_v143.gd` and `tools/validate_downloaded_region_music_v143.py`: PASS all nine user-provided tracks, full-stream loop endpoints, routing, format and seam metrics.
- `work/qa_thatchmere_route_v143.gd`: PASS 94/94 causeway collision rays and 7/7 grounded player waypoints; streamed sectors stayed within the nine-tile bound.
- Godot 4.8 editor scan and headless main-scene boot completed without script/runtime errors.

## Scope limit

This does not claim the 21.76 km² planned mainland-plus-islands are authored or playable. The current legacy authored land footprint remains about 0.375 km²; the Briar corridor is the first authored extension, not completion of the map. Other settlements remain tightly clustered in their prototype coordinates and must be relocated only after an explicit spatial contract and old-save migration plan. Full terrain detail, props/NPC streaming, the remaining biomes, route-scale runtime walk testing, laptop performance profiling, and final visual/audio approval remain production work.

