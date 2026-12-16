# The Ashen Crown v31

## World-scale and terrain overhaul
- Replaced the rectangular flat ground slab with an irregular island terrain mesh and surrounding ocean.
- Added broad elevation regions: Greyfen lowlands, Blackpine spine, Cinderwatch escarpment, and southern High March uplands. Settlement footprints remain deliberately level.
- Added segmented, terrain-following roads and regional sign/marker landmarks.
- Added terrain-following placement for moving villagers and hostiles.

## Player grounding fix
- Player transform now represents the feet position. The capsule collision shape is offset upward so its bottom aligns with the terrain.
- Camera height was corrected relative to the feet-origin convention. Respawn uses the same grounded spawn point.

## Atmosphere
- Increased useful shadow distance and split count; tuned aerial perspective and fog density for clearer long-distance silhouettes.

## Validation
- Static resource-reference and archive checks performed. Godot runtime import/playtest was unavailable in the build environment.
