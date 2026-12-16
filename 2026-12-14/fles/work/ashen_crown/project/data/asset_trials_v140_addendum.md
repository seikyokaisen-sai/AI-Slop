# Castle and biome dressing trials — v140 addendum

These two isolated preview scenes evaluate additional sourced structures and nature dressing. Neither scene is referenced by the main world, and no stock kit buildings or trees are placed in playable regions.

## Frostspine tower/fort silhouette

- Preview: `scenes/asset_trials/kenney_frostspine_tower_trial.tscn`.
- Source: Kenney [Castle Kit](https://kenney.nl/assets/castle-kit), 2.0. The preserved `License.txt` under `world_assets/kenney_castle_trial/` identifies CC0 1.0.
- Selected GLBs: `tower-hexagon-base`, `tower-hexagon-mid`, `tower-hexagon-roof`, `tower-hexagon-top`, `wall-corner-half-tower`, `wall-corner`, and `wall-narrow-stairs`. The original tower modules form a roughly 6.1-unit stack at 2.25×; broken wall/steps pieces frame it as a signal keep rather than a complete castle.
- Only the referenced `Textures/colormap.png` (7,529 bytes) is included. Materials retain the atlas and UVs, with charcoal/slate multipliers and high roughness; a single amber sconce adds the warmer Ashen Crown accent. The scene uses static meshes/lights only; it adds no collision.
- The original Castle Kit sample uses bright pastel walls, blue roofs, and very regular modules. The scene darkens that palette, but the geometry remains repetitive and miniature-like. **Too toy-like for a hero structure or city silhouette.** At most, consider it for a small distant watch-post silhouette if a live camera review confirms the dark palette reads naturally; keep major towers, castles, and story landmarks bespoke.

## Blackpine foliage and rock cluster

- Preview: `scenes/asset_trials/kenney_blackpine_foliage_trial.tscn`.
- Source: Kenney [Nature Kit](https://kenney.nl/assets/nature-kit), 2.1. The preserved `License.txt` under `world_assets/kenney_nature_trial/` identifies CC0 1.0.
- Selected GLBs: `tree_pineTallA_detailed`, `tree_pineTallB_detailed`, `tree_oak_dark`, `rock_largeA`, `rock_tallA`, and `stone_smallFlatA`. The preview places ten static instances into one trail clearing.
- Nature meshes have embedded material colors and no external texture dependencies. The scene applies cold pine green, wet slate, muted lichen, and low-intensity amber light while retaining standard lit surface materials. The ground and fog keep contrast muted. No colliders, particles, or runtime ecology are added.
- The kit's individual foliage is strongly angular and game-like. Darker region color helps it sit in Blackpine, but close-up silhouettes still read as toy-like. **Use only as distant/background dressing after visual review**, not as a replacement for foreground trunks, signature trees, climbable obstacles, or region-specific story plants.

## Scale/import checks

Godot 4.8 imported all selected GLBs and the castle atlas without missing-resource warnings. A headless AABB inspection recorded the following source bounds before preview scaling:

| Pack | GLB | Unscaled AABB |
| --- | --- | --- |
| Castle | `tower-hexagon-base.glb` | 0.900 × 1.310 × 0.779 |
| Castle | `tower-hexagon-mid.glb` | 0.952 × 0.460 × 0.825 |
| Castle | `tower-hexagon-roof.glb` | 0.976 × 0.830 × 0.846 |
| Castle | `tower-hexagon-top.glb` | 0.864 × 0.130 × 0.748 |
| Castle | `wall-corner-half-tower.glb` | 1.500 × 1.440 × 1.500 |
| Castle | `wall-corner.glb` | 1.000 × 1.310 × 1.000 |
| Castle | `wall-narrow-stairs.glb` | 0.965 × 1.310 × 1.000 |
| Nature | `tree_pineTallA_detailed.glb` | 0.386 × 1.530 × 0.392 |
| Nature | `tree_pineTallB_detailed.glb` | 0.386 × 1.935 × 0.392 |
| Nature | `tree_oak_dark.glb` | 0.641 × 1.226 × 0.740 |
| Nature | `rock_largeA.glb` | 0.785 × 0.260 × 1.015 |
| Nature | `rock_tallA.glb` | 0.983 × 0.996 × 0.683 |
| Nature | `stone_smallFlatA.glb` | 0.496 × 0.065 × 0.430 |

Headless scene probes passed: the tower trial loads seven placed assets; the foliage trial loads ten; both have an active preview camera and a region label. These are import/scale checks, not normal-gameplay-camera visual approval. Keep both previews isolated until art review.
