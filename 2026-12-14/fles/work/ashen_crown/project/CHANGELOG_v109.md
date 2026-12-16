# v109 — protagonist silhouette and Vesper cast pass

## Added

- Replaced Kael's broad box torso with a tapered tailored low-poly mesh, reduced the chest harness and shoulder armor bulk, and tightened the tunic panel so his intended lean courier silhouette reads more clearly.
- Added original tileable cloth textures for Ilyra Venn, Noll Fen, and Sella Marr, plus individual head, lens, sling, spring-key, flask, and eye-color details for their roles.
- Added `tools/make_character_textures.py` to reproduce the three small fabric assets without external packages.
- Corrected the static-part binding so Kael's offset tapered torso remains on the spine instead of being misclassified as a head accessory.

## Validation and limitations

- Godot 4.8 editor import/script parsing passed.
- Godot 4.8 300-frame headless startup passed without recognized script errors.
- Godot cannot write user-data logs and ObjectDB snapshots in this sandbox; forced exit reports resource cleanup warnings.
- This is a targeted code-model polish pass. Human characters still use procedural rigid segments rather than final authored deforming models, and their animation set remains prototype quality. Interactive visual review is required.
