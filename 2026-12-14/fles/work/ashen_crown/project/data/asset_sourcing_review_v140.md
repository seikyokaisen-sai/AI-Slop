# Asset sourcing review — v140

## Evaluated source

- Kenney, [Particle Pack](https://kenney.nl/assets/particle-pack). One 512×512 mask, `magic_01.png`, is now used as a brief tinted spell-cast sigil. The included CC0 License.txt is preserved at `world_assets/vfx/kenney_particle_pack/License.txt`; the rest of the pack remains staged.

- Kenney, [Retro Fantasy Kit](https://kenney.nl/assets/retro-fantasy-kit), official creator download. The downloaded archive and extracted files are staged under `work/ashen_crown/asset_sources/kenney_retro_fantasy_kit/`, outside the runtime project.
- The archive's included `License.txt` identifies Creative Commons Zero (CC0 1.0) and permits personal, educational, and commercial use; it asks for no required attribution. Preserve that license file if any asset is adopted.
- The pack contains retro environment meshes in FBX, GLB, OBJ, and MTL variants plus PNG maps. Use only one runtime format per selected model; importing every format and duplicate would add unnecessary project weight.
- Eight third-party GLBs and their five required maps now appear in an isolated dock-prop review scene; no third-party mesh is placed in the playable world. The world needs identity-specific architecture; the pack is a potential source of small supplemental props and structural variations after a visual review, not a replacement for authored landmarks, story interiors, or character/boss models.

## Additional staged asset sources

- The official Kenney [Particle Pack](https://kenney.nl/assets/particle-pack) (CC0 per included license) is staged outside the runtime project for VFX texture review. Its monochrome sprite masks can be tinted toward the game's ember, cold-memory, and ash palette.
- The official Kenney [RPG Audio](https://kenney.nl/assets/rpg-audio) pack (CC0 per included license) is staged outside the runtime project for footstep/weapon foley audition. It is not wired into the game; retain the bespoke sound identity and add only clips that improve a specific interaction.
- The official Kenney [Castle Kit](https://kenney.nl/assets/castle-kit) and [Nature Kit](https://kenney.nl/assets/nature-kit) are staged with their CC0 license files for isolated structure and biome-dressing tests. Their original previews are bright, toy-like, and modular; the stock palette/layout is a poor fit. Only small recolored pieces should advance after camera-scale review.
- Exact source paths and current state are in `asset_license_register_v140.md`.

## Sourcing rules for the next passes

- Pick assets by function in a specific region: e.g. a dock detail for Westreach, a furnace prop for Cinderwatch, or a worn market item in Valdris. Retexture/recolor and light them against that region's palette.
- Prefer low-poly, single-material or atlas-friendly models that can be merged/instanced and use collision proxies. Avoid importing duplicate FBX/GLB/OBJ copies, high-resolution PBR sets, or production-ready generic architecture that competes with Ashen Crown's bespoke silhouettes.
- For Sketchfab, check each asset's actual Creative Commons license and retain creator/source attribution; CC BY requires credit, while other CC variants may impose additional restrictions. For CGTrader and TurboSquid, review the exact product license; “free” does not itself establish commercial game rights. For Meshy, terms vary by plan and generated asset; verify ownership, attribution, privacy, and input-image rights before use.
- GitHub repositories are not automatically open licensed: check the repository and each included asset's license, pin the source/revision, and preserve notices.
- Before release, keep a per-asset provenance entry containing creator, direct source, license/version, modifications, project path, and checksum.

## Links reviewed

- [Kenney Retro Fantasy Kit](https://kenney.nl/assets/retro-fantasy-kit)
- [Kenney support and licensing](https://kenney.nl/support)
- [Sketchfab download and attribution guidance](https://sketchfab.com/developers/download-api/guidelines)
- [CGTrader commercial-use FAQ](https://help.cgtrader.com/hc/en-us/articles/360015122437-Can-I-commercially-use-a-free-model)
- [TurboSquid licensing](https://www.turbosquid.com/licensing)
- [Meshy generated-model ownership](https://help.meshy.ai/en/articles/10137554-what-is-the-ownership-of-the-generated-models)
