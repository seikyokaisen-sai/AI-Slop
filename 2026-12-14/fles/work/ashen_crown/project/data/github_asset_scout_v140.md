# Open asset and repository scout — v140

This scout is a curated source shortlist for the next environment, VFX, SFX, and texture passes. “Free” is not a license; check the individual pack or source asset, preserve provenance, and import only chosen files. No repository in this list is copied wholesale into the game.

## Best next candidates

| Source | Candidate use | License/provenance | Recommendation |
| --- | --- | --- | --- |
| [RPicster/Godot-particle-and-vfx-textures](https://github.com/RPicster/Godot-particle-and-vfx-textures) | Magic, hit sparks, smoke, memory motes, soft glows | Repository README says CC0; the repo provides 1024/256/64px alpha and monochrome textures plus a Godot demo | Strong fit for a few recolored/downsampled textures. Avoid flares and glossy additive spam; reuse the game's ember, ash-blue, and parchment palette. |
| [Kenney Particle Pack](https://kenney.nl/assets/particle-pack) | Small animated 2D sprites and particle textures | Official Kenney page lists 80 files and CC0 | Potential vfx source. This project is 3D, so use only as billboard/impact overlays after camera-distance review; do not leave bright stock colors. |
| [Kenney RPG Audio](https://kenney.nl/assets/rpg-audio) | Footstep/material and weapon foley gaps | Official page lists 50 files and CC0 | Audition selected clips against the existing custom SFX. Layer only if it improves weight/clarity; do not replace characterful Ashen Crown sounds with generic stock cues. |
| [Kenney Retro Fantasy Kit 2.0](https://kenney.nl/assets/retro-fantasy-kit) | Secondary barrels, crates, ladders, docks, pulley details | Official page lists 100 assets and CC0; archive and its license are staged outside the runtime project | Current v140 asset trial/review. Use supplemental props, not stock town blocks or hero architecture. |
| [Poly Haven license](https://polyhaven.com/en/license) and [asset library](https://polyhaven.com/) | Select ground/wall/wood texture references; occasional small prop or sky study | Site states its contributed assets are CC0 | Useful source, but downsample and hand-palette textures. Avoid 4K/8K maps and photoreal HDRI lighting on this laptop-targeted 2000s-style game. |
| [ambientCG license](https://docs.ambientcg.com/license/) | Base material reference and a few tiling texture candidates | Official docs state assets are CC0 1.0 | Same handling: check each material's dimensions, resize, stylize, and share atlases/materials to control memory. |
| [LiteTerrain for Godot](https://github.com/MrKrob00/LiteTerrain) | Low-end streaming architecture reference | README says MIT; it targets Godot 4.6/4.7 and generates seeded infinite biomes | Strong design reference for chunk/LOD/collision budgeting, but it replaces authored heightmaps with procedural terrain and is not a drop-in for this game's quest-authored map. Do not migrate without a separate prototype and 4.8 compatibility check. |
| [Terrain3D](https://github.com/TokisanGames/Terrain3D) | Sculpted heightmap authoring, collision and terrain rendering | Godot Asset Store lists MIT; current store entry is marked unstable and the binary addon is about 45.7 MB | Not a current fit for a small laptop package as-is. Revisit only in an isolated test after checking stable release/export support and actual runtime cost. |

## Useful indexes, with guardrails

- [free-sfx-library](https://github.com/Robj1925/free-sfx-library) indexes thousands of SFX and exposes per-source license notes. It is an aggregator, not one blanket license. The index reports mixed CC0/public-domain/Unlicense sources and very large collections; search its catalog, choose only needed clips, verify the upstream source license, then normalize loudness and trim silence. Do not clone or bundle its whole library.
- [Touhid-HZ/shooter-asset-library](https://github.com/Touhid-HZ/shooter-asset-library) describes 3,309 self-contained GLBs under CC0, including environment and props. Most of the collection targets shooters, vehicles, or sci-fi, and the repo aggregates named creators. Treat it as a search index only: inspect each candidate and its source/provenance before import; most of it is a poor art fit.
- [ProWille/Godot-Adventure-Game](https://github.com/ProWille/Godot-Adventure-Game) is an MIT C# terrain-streaming example, but needs the Godot Mono/.NET edition and uses placeholder props. It is useful for studying asynchronous chunk ownership, not as a plugin for this standard GDScript project.
- [Godot Asset Commons](https://github.com/phantomlimb717/godot-asset-commons) is an MIT-licensed editor plugin for browsing/downloading Poly Haven CC0 assets. It is not required here; manual selective download avoids installing an extra plugin and optional terrain tooling that the current game does not use.
- [GenAIStack/lowpoly3d-cc0-godot-pack](https://github.com/GenAIStack/lowpoly3d-cc0-godot-pack) offers 30 CC0 static low-poly GLBs and Godot demo scenes. Its styles/quality and original authorship should be inspected before use; small/low-activity repository status makes creator-level provenance review especially important. It is a test-scene source, not an automatic production asset.

## Avoid wholesale imports

- Do not bulk-import archives, GitHub asset libraries, stock NPCs, block-town kits, high-resolution PBR sets, or FX packs. They inflate the 50–200 MB prototype and make the world feel generic.
- Never assume an entire GitHub repository has one license. Check the root license, per-folder notices, source creator terms, and any attribution/share-alike/non-commercial restrictions. Pin a commit or release and record checksums before copying files into `project/`.
- Preserve original Ashen Crown character and boss silhouettes, named building families, and the broken-crown/ash/ink/brass motif. Use outside assets for secondary dressing or filtered source textures, then repaint and test in the normal third-person camera.
- Audio needs listening review, dialogue masking checks, and loudness normalization; VFX need frame-time/light-overdraw checks; meshes need scale, collision, material count, and camera-distance review.

## Current implementation status

- The Kenney Retro Fantasy Kit is staged outside the runtime tree for a tiny prop trial.
- The VFX textures, RPG audio, Poly Haven, ambientCG, and the GitHub indexes above are candidates only. They are not presently merged into game scenes.
- Every imported candidate should get its own row in `asset_license_register_v132.md` with creator/source URL, license/version, local path, modifications, and SHA-256.
