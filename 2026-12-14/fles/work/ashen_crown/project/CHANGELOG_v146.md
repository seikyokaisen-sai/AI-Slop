# v146 — Frontier-aligned river surfaces

## Fixed

- River waypoint offsets are applied before terrain height and slope are sampled, so water follows the shifted regional path through settlement-spacing boundaries.
- River surfaces use world-space placement and are excluded from the later whole-node spacing pass; adjacent sections stay continuous without adding collision.

## Verification

- Godot 4.8 editor import/script scan and bounded main-scene startup passed.
- The river-surface harness passed all eleven segments across three channels, including slope alignment, shared endpoints, and visual-only collision semantics.
- Terrain streaming, continuous Thatchmere traversal, recovery isolation, equipment persistence, and safe-mount checks passed.
- Automated headless checks do not replace in-game visual review on the target laptop.
