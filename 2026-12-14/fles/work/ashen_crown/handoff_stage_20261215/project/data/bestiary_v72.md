# The Ashen Crown — Bestiary art and rig register (v72)

All generated actors use the shared 20-bone `Skeleton3D` hierarchy. The body is a PS2-era modular rigid-mesh rig: upper arms, forearms, hands, thighs, calves and feet attach at separate named joints. It is not a skin-weighted deforming mesh.

## Common hostile actors

| Actor | Visual identity | Rig / encounter role |
|---|---|---|
| Hollowborn | Torn shroud, exposed rib plates, cold eyes | Humanoid rig; opening story threat |
| Ashbound Stalker | Long claws and dorsal spines | Humanoid rig; aggressive roaming threat |
| Wailer | Hanging veil and warning bell | Humanoid rig; eerie regional threat |
| Seal Sentinel | Heavy ward shield and glowing seal rune | Humanoid rig; dungeon gate guardian |

## Regional guardians

| Guardian | Signature silhouette | Region |
|---|---|---|
| The Bell-Mire Bride | Long burial veil, hanging bell and chains | Greyfen |
| The Kiln Warden | Furnace chest, ember core and chimney vents | Cinderwatch |
| The Root-Eater | Branching antlers and root tendrils | Blackpine |
| The Pale Astronomer | Floating halo and star markers | High Crown |
| The Drowned Admiral | Broad sea-coat and captain's hat | Westreach |
| The Harvest King | Crown and branching harvest horns | Sunmere |
| The Saltbound Colossus | Salt-crystal shoulder growths and mask | Southwatch |

## Campaign antagonist

**Prince Vaelor** has a rig-ready royal silhouette: dark mantle, crown/diadem and a visible Heartfire shard. The character is not spawned as a live encounter in this milestone; his campaign appearance, dialogue, boss phases and ending dependencies remain part of the later campaign integration milestone.

## Production note

The low-poly mesh additions are generated in `scripts/world.gd` and share the existing materials and attachment hierarchy. The silhouettes are designed for readability at third-person gameplay distance rather than close-up realism. All characters still require visual inspection in Godot for clipping, joint alignment, prop grip and animation transitions.
