# Asset license register — v140

This register records both selected third-party files in the project and source archives staged for evaluation. Preserve original license files beside imported assets; never assume an entire repository inherits one license.

## Imported into the project

| Project path | Source | License | Modification / use |
| --- | --- | --- | --- |
| `world_assets/vfx/kenney_particle_pack/magic_01.png` | [Kenney Particle Pack](https://kenney.nl/assets/particle-pack) | CC0 1.0; confirmed by `world_assets/vfx/kenney_particle_pack/License.txt` | Used as a tinted, temporary 3D floor sigil for spell casts. Source image copied without modification; runtime material adds spell-family tint. |
| `world_assets/vfx/kenney_particle_pack/License.txt` | Kenney Particle Pack archive | Original CC0 notice, preserved verbatim | Runtime provenance. |
| `world_assets/kenney_retro_trial/*` and `scenes/asset_trials/kenney_valdris_dock_trial.tscn` | [Kenney Retro Fantasy Kit 2.0](https://kenney.nl/assets/retro-fantasy-kit) | CC0 1.0; source `License.txt` preserved beside selected meshes | Eight selected GLBs, five maps, tinted in an isolated review scene with nine prop instances. Not used in gameplay pending visual acceptance. See `data/asset_trial_v140.md`. |
| `world_assets/kenney_castle_trial/*` and `scenes/asset_trials/kenney_frostspine_tower_trial.tscn` | [Kenney Castle Kit 2.0](https://kenney.nl/assets/castle-kit) | CC0 1.0; original `License.txt` preserved beside selected meshes | Seven selected pieces and one atlas form an isolated signal-keep preview. Too toy-like for a hero structure; not used in gameplay. See `data/asset_trials_v140_addendum.md`. |
| `world_assets/kenney_nature_trial/*` and `scenes/asset_trials/kenney_blackpine_foliage_trial.tscn` | [Kenney Nature Kit 2.1](https://kenney.nl/assets/nature-kit) | CC0 1.0; original `License.txt` preserved beside selected meshes | Six selected GLBs, tinted in an isolated 10-instance foliage/rock preview. Angular at close range; not used in gameplay. See `data/asset_trials_v140_addendum.md`. |

## Staged outside the project for evaluation

| Candidate | Creator/source | License evidence | Staging path | Next use |
| --- | --- | --- | --- | --- |
| Retro Fantasy Kit 2.0 remainder | [Kenney official page](https://kenney.nl/assets/retro-fantasy-kit) | Included `License.txt` states CC0 1.0 | `work/ashen_crown/asset_sources/kenney_retro_fantasy_kit/` | Secondary docks/storage/traversal pieces only; hero structures remain authored. |
| Particle Pack 1.1 remainder | [Kenney official page](https://kenney.nl/assets/particle-pack) | Included `License.txt` states CC0 1.0 | `work/ashen_crown/asset_sources/kenney_particle_pack/` | 80 masks with variants; one 81 KB mask is already imported for VFX. |
| RPG Audio | [Kenney official page](https://kenney.nl/assets/rpg-audio) | Included `License.txt` states CC0 1.0 | `work/ashen_crown/asset_sources/kenney_rpg_audio/` | 50 OGG clips await human audition/mix test; none integrated. |
| Castle Kit 2.0 remainder | [Kenney official page](https://kenney.nl/assets/castle-kit) | Included `License.txt` states CC0 1.0 | `work/ashen_crown/asset_sources/kenney_castle_kit/` | 76 GLBs plus duplicate FBX/OBJ exports; seven-piece tower trial completed and assessed as too toy-like for hero structures. |
| Nature Kit 2.1 remainder | [Kenney official page](https://kenney.nl/assets/nature-kit) | Included `License.txt` states CC0 1.0 | `work/ashen_crown/asset_sources/kenney_nature_kit/` | 329 GLBs plus duplicate formats; ten-instance foliage trial completed; possible distant dressing only after camera review. |
| [RPicster particle textures](https://github.com/RPicster/Godot-particle-and-vfx-textures) | Raffaele Picca | Repository says CC0 | Not downloaded | Candidate textures; no additional source textures needed until current VFX is visually reviewed. |
| [Poly Haven](https://polyhaven.com/en/license) / [ambientCG](https://docs.ambientcg.com/license/) | Original creators / ambientCG | Official pages state CC0 | Not downloaded | Potential low-resolution, recolored texture sources, not high-resolution photoreal material sets. |

## Search-only indexes

- [free-sfx-library](https://github.com/Robj1925/free-sfx-library): mixed per-source licenses; no files copied.
- [Touhid-HZ/shooter-asset-library](https://github.com/Touhid-HZ/shooter-asset-library): repository claims CC0 GLBs but aggregates other creators and largely unrelated shooter/sci-fi assets; search-only.
- Other license and project-fit findings are documented in `data/github_asset_scout_v140.md` and `data/asset_sourcing_review_v140.md`.

The earlier Quaternius animal assets remain recorded in `asset_license_register_v132.md`.
