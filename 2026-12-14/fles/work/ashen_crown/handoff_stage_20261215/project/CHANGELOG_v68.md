# The Ashen Crown — v68

## World Traversal & Encounter Design

### Implemented
- Added three authored traversal routes: **The Ashenspire Switchback**, **The Drowned Causeway**, and **The Sunmere High Path**.
- Each route is assembled from short collidable stone slabs sampled against `_terrain_height()`, so the route follows the same height field as the island instead of introducing a separate, mismatched terrain surface.
- Added a distinct stone-framed destination marker and an interactable discovery at each route's end.
- Each discovery adds a codex entry and Chronicle event, awards 25 crowns once, and persists using the existing `world_flags` save field.
- Route segments use close-spaced slabs to better follow the northern ridge's changing elevation while retaining the low-poly, early-2000s visual language.

### Validation performed
- Checked route samples against the island-edge function; all authored points remain inside the island boundary.
- Checked terrain-height deltas between adjacent slab samples to identify steep transitions.
- Source-level delimiter and duplicate-function scan passed.
- ZIP integrity will be checked after packaging.

### Validation not performed
Godot 4.3 is not installed in this environment. Engine parsing, resource import, collision behavior, traversal feel, save/load, visual inspection and full gameplay regression remain pending. This build is not represented as engine-verified.
