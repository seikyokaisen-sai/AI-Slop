# v148 — Thatchmere architecture

## Changed

- Replaced temporary block/ridge roof silhouettes on the Nine-Bell Toll House and three village cottages with textured low-poly gabled roofs, plaster gable ends, and timber trim.
- Kept the tollhouse interior, open south doorway, story nodes, and existing roof collision footprints intact. Named collision shapes explicitly for stable QA lookups.
- Corrected roof mesh UV assignment to use Godot 4's `SurfaceTool.set_uv`.

## Verification

- `qa_thatchmere_roofs_v148.gd` passes roof geometry/material, cottage count, doorway clearance, collision footprint, interior, and story-marker checks.
- `qa_thatchmere_route_v143.gd` passes all 94 deck collision rays; route length is approximately 750 m, with a measured maximum deck grade of 17.43° and elevations from 4.09 m to 36.44 m.
- `qa_thatchmere_continuous_walk_v144.gd` traverses 740 m in 5,641 frames, stays grounded throughout, crosses a sector boundary, and remains within the nine-sector active-terrain cap. Godot reports object/resource cleanup warnings at test shutdown; the route assertions pass.
- The new roof pass still needs in-engine camera-scale visual review before its art can be called finished.
