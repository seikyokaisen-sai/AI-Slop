# v151 — streamed watershed rivers

## Changed

- Generated mainland sectors now render two animated, low-cost water ribbons along the western and eastern drainage profiles.
- River ribbons follow the deterministic terrain height, stop at the coast mask, and are omitted from preserved legacy terrain and Thatchmere footprints.
- Water geometry belongs to its terrain sector, so it streams and unloads with that sector. It adds no collision or gameplay water simulation.
- Extended both drainage profiles to authored coastline mouths without moving established hubs, routes, or save coordinates.
- Added `work/qa_streamed_rivers_v151.gd` to check both watershed meshes, their width, land/coast clipping, preserved-area exclusion, sector ownership, and visual-only behavior.

## Verification

- Godot 4.8 editor import passed.
- `work/qa_streamed_rivers_v151.gd` and `work/qa_world_topology_v149.gd` passed.
- The main scene completed a 60-frame headless startup. Godot reported existing shutdown ObjectDB/resource cleanup warnings.
- `git diff --check` passed.

## Remaining review

- Visually review river continuity, bank fit, and coast transitions in-game. The existing legacy island still uses its authored local waterways; joining those to the generated watershed is a separate world-art pass.
- Water remains visual-only; swimming, wading, and water collision are not implemented.
