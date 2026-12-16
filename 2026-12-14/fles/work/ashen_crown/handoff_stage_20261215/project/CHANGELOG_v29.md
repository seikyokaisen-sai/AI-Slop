# The Ashen Crown — v29

## Character models and animation
- Rebuilt the low-poly tree silhouette with tapered trunks, overlapping irregular crowns, and exposed roots.
- Added layered costume details to humanoid models: shoulder pieces, belt, metal buckle, and boots.
- Added procedural player locomotion: alternating leg/arm swing, body bounce, subtle camera bob, and sword idle sway.
- Added light NPC limb cycles while they follow their daily routines.

## UI
- Added a live regional location heading and compass/day-phase readout.
- Refined the center reticle to a subtle diamond glyph.
- HUD title now reflects Valdris, Greyfen, or Cinderwatch based on the player's position.

## Visual tuning
- Reduced excessive glow and distant fog density for clearer silhouettes and less washed-out scenery.
- Kept GL Compatibility rendering and inexpensive procedural meshes for low-end hardware.

## Validation
- Checked GDScript edits for expected function boundaries and project resource references.
- ZIP integrity checked after packaging.
- A Godot editor/runtime was not available here, so engine parsing and gameplay remain to be verified in Godot 4.3+.
