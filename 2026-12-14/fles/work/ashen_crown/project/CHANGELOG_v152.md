# v152 — local rendering, wildlife optimization, and authored consequences

## Changed

- Gameplay and cinematic cameras now clip at 768 m. Existing atmospheric fog softens the horizon, and generated terrain remains bounded to the local 3×3 sector window instead of building the planned mainland at once.
- Streamed concave terrain collision now uses upward-facing faces. This fixes downward ground rays and character traversal passing through generated terrain.
- Ambient wildlife roster collection and distance sorting now refresh at most every 250 ms. Only the nearest twelve actors receive per-frame movement and idle updates; distant animation is stopped on roster refresh.
- Cached the expansion's wildlife actors and removed repeated per-frame scene-group queries. Player settlement checks now reuse static centers and squared distance rather than allocating arrays and computing square roots each physics tick.
- Lanterns for the Lost now supports an evidence-led public-route or sheltered-path choice with persistent aftermath and legacy-save compatibility.
- Gullwatch gains the Nine-Lantern signal station: a shutter register, nine low-cost lenses, and a collision-backed climbable work platform.
- Thatchmere's tollhouse ledger now gains an inscription that reflects the player's saved route choice and resets for New Journey.
- Archive cancellation no longer leaves the loading veil on screen; explicit Chronicle/recovery loads show and clear the veil around the transition.
- The project's source textures remain intentionally modest (96–512 px; about 2.8 MB total in `textures/`). They were not downscaled without evidence that texture memory was the bottleneck.

## Verification

- Godot 4.8 headless checks passed for the render-distance/texture/fog contract, character rigs, fauna behavior, armor perks, opening combat, Lanterns for the Lost, loading overlay lifecycle, expansion parsing/facing, and streamed-terrain seam/collision/traversal.
- The terrain-only headless profile measured approximately 1.63–1.66 s per build in this environment.
- Target-laptop frame rate, full-playthrough performance, and camera-scale visual review are still unverified. The 30 FPS at 1280×720 goal remains an acceptance target, not a measured result.
