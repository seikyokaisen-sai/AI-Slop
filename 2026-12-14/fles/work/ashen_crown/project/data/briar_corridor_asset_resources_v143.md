# Briar March corridor asset resources — v143

## Recommended local kit

The project already contains a small, permissively licensed prop selection suitable for secondary ferry, landing, and work-yard dressing:

- Source: Kenney, [Retro Fantasy Kit 2.0](https://kenney.nl/assets/retro-fantasy-kit).
- License: CC0 1.0, confirmed by the original `world_assets/kenney_retro_trial/License.txt`.
- Runtime-ready files: `dock-side.glb`, `dock-corner.glb`, `pulley.glb`, `pulley-crate.glb`, `barrels.glb`, `detail-crate-ropes.glb`, `ladder.glb`, `stairs-wood.glb`.
- Required PNG maps are beside the models; use the GLBs and maps already staged there rather than importing duplicate FBX/OBJ exports.
- The source pack and a Godot import/scale probe were previously checked. The selected model/map payload is roughly 181 KiB; these are already counted in the project and adding instances adds no duplicate mesh payload.

## Fit and use

The models are small utility props, not a replacement for Thatchmere's authored architecture or story landmarks. Prior isolated review found the kit's default palette and assembled buildings too toy-like for hero structures. The corridor now instantiates `pulley-crate.glb` as a secondary ferry-work detail; the tollhouse and hamlet use authored geometry with project textures. Avoid stock castle/town assemblies. Preserve uneven placement and a handmade silhouette.

The props should communicate actual work: pulley and rope at the ferry cable, barrels/crates near loading ground, ladder against a service platform. Do not scatter them as decorative clutter. The ferry chain remains a separate authored interaction/audio cue.

## Other local candidates

- `world_assets/kenney_nature_trial/` contains Kenney Nature Kit 2.1, CC0 1.0 with its source license preserved. Prior camera-scale review found its angular trees/rocks too conspicuous up close; use only as sparse distance dressing after visual review.
- `world_assets/kenney_castle_trial/` contains Kenney Castle Kit 2.0, CC0 1.0. Prior review found the modular forms unsuitable as a hero keep. No castle-kit assets are needed for this corridor.
- Project-authored plaster, timber, roof, cobblestone, and earth-path textures in `textures/` can carry the hamlet's material identity; check the asset license register before assuming any texture is third-party or freely redistributable.

## Provenance and release gate

The original Kenney license files remain beside the staged meshes. CC0 does not require attribution, but the project asset registers already credit Kenney. Keep that attribution and the original license in any release source archive. The runtime reference is integrated; final in-game color, scale, collision, and contact-shadow approval remains open.

See `data/asset_license_register_v140.md`, `data/asset_trial_v140.md`, and `data/asset_sourcing_review_v140.md` for the full provenance and prior visual-review notes.
