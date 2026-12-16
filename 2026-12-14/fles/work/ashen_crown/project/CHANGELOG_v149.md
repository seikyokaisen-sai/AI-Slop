# v149 — natural terrain foundation

## Changed

- Added a reusable macro-relief sampler with a curved northern spine and western/eastern drainage paths.
- Shaped broad floodplain and channel profiles into generated mainland terrain while fading the changes outside preserved legacy and Thatchmere footprints.
- Kept existing hub coordinates, region classification, and sector IDs unchanged.
- Guarded ambient wildlife facing so a coincident target does not trigger an invalid `look_at()` call.

## Verification

- Godot 4.8 editor import/script scan passes.
- `work/qa_world_topology_v149.gd` passes 5,041 spatial samples, landmark/valley comparisons, legacy coordinate preservation, and 4 m relief smoothness checks.
- `work/qa_terrain_streaming_v143.gd` passes existing seam, collision, active-sector, and Thatchmere route checks.
- `work/qa_fauna_facing_guard_v149.gd` passes coincident-target and valid-turn cases.
- The main scene completes a bounded 300-frame headless startup without the prior wildlife `look_at()` error.

The map remains a prototype. Coastline/sea masking, visible river geometry, unique land-area accounting, full content streaming, camera-scale art review, and target-laptop performance acceptance remain outstanding.
