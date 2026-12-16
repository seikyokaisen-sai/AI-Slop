# The Ashen Crown v32 — Island, Terrain & Navigation Pass

- Replaced the rectangular ground slab with a triangulated, irregular island mesh and surrounding sea.
- Added a hand-shaped multi-lobed coastline with a rocky littoral rim.
- Added deterministic elevation profiles: northern ridge, eastern escarpment, southern rolling hills, and a lower Greyfen basin; settlement cores remain deliberately flatter.
- Added terrain-following road segments linking Valdris, Greyfen, Cinderwatch, and the northern high pass.
- Added The King's Span, Chapel of Unspoken Names, and Far-Road Camp as explorable landmarks with lore interactions.
- Fixed the missing `_terrain_height()` implementation referenced by NPCs, interactables, pickups, and save restoration.
- Corrected player capsule origin: the capsule is centered 0.9m above the feet-origin, with floor snapping and slope tolerance. Player spawn and respawn use terrain height.
- NPCs and hostiles now update their ground height as they move.
- Added visible quest-giver / objective markers and a compass-relative objective bearing with distance.
- Improved time-of-day fog tint and density transitions.
- Bumped save metadata to version 9; older saves remain loadable.

## Validation

Archive and resource-path checks are performed at packaging time. This environment does not have the Godot executable, so editor import, parser, physics, and gameplay verification must still be performed in Godot 4.3+.
