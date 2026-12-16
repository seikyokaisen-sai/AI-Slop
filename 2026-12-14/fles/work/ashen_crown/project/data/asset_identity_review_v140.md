# Asset identity review — v140

## Source reviewed

The Kenney Retro Fantasy Kit 2.0 was downloaded from the [official asset page](https://kenney.nl/assets/retro-fantasy-kit) and staged outside the runtime project at `work/ashen_crown/asset_sources/kenney_retro_fantasy_kit/`. Its included `License.txt` identifies the pack as CC0 1.0 and permits commercial use. The archive contains 105 models in each of GLB, FBX, and OBJ formats, plus previews and textures; treat those formats as duplicate exports, not 315 distinct assets. The whole pack is not imported into the game.

The current art direction calls for broad plaster walls, dark exposed timber, steep roof silhouettes, soot-and-slate colors, and readable landmarks. The pack is coherent with the game's low-poly era target, but its repeated masonry modules and clean kit presentation could make settlements feel like a generic block kit if used as finished buildings.

## Recommended selective trial

Use a small first batch only for secondary world dressing and traversal silhouettes:

- `barrels.glb`, `detail-crate*.glb`, and `detail-crate-ropes.glb` for docks, market yards, quarry storage, and readable breakable/loot containers.
- `ladder.glb`, `stairs-wood.glb`, `stairs-stone.glb`, and `pulley*.glb` for climbable service routes, quarry dressing, and small traversal landmarks.
- `dock-corner.glb` and `dock-side.glb` for Westreach/Southwatch piers, ferries, and shore work areas.
- `tower*.glb` and `wall*.glb` only as a source of silhouette/assembly pieces for a single watchpost or ruined fort test, not repeated as complete town facades.
- `roof*.glb` and `wall-pane*.glb` are candidates for a later Valdris facade prototype if recolored and combined with the game's exposed-timber/plaster language.

Keep authored hero structures, named character models, bosses, and story landmarks project-specific. No pack asset should be placed until collision, scale against the player, and normal-camera look have been checked in the target scene.

## Import and performance guidance

1. Import only GLB files for the first trial; do not keep FBX and OBJ copies in the runtime tree.
2. Make a dedicated `world_assets/kenney_retro_trial/` folder and preserve a local attribution note and untouched `License.txt` with the selected files.
3. Recolor/retexture the trial pieces into Valdris soot-brown, slate, moss, and warm-amber accents. Avoid using the default clean kit palette unchanged beside authored assets.
4. Reuse meshes/materials, keep collision to simple static shapes, and avoid one unique material per prop. Use low-resolution texture settings and check the game's compatibility renderer.
5. Stage one test cluster (a pier or watchpost) before broad deployment. Compare the cluster in motion and at the normal gameplay camera distance; reject it if its seams, scale, or style read as snapped-together blocks.
6. Preserve CC0 source notice and record any material/mesh edits in the project asset register. Attribution is not required by CC0, but a credit is welcome.

## Decision

**Candidate, not integrated.** The props and dock/traversal pieces are the best low-risk content-density trial. The modular masonry/building set should not replace the game's bespoke town silhouettes. The project currently has four authored regional mechanism models; adding a dozen carefully placed utility props can improve lived-in spaces more than importing the full kit.
