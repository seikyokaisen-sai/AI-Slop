# v110 — Kael's first skinned character asset

## Character model and motion

- Added `characters/kael_whitewake.glb`, an original low-poly white-haired courier with a fitted midnight coat, burgundy scarf, silver trim, moonstone clasp, satchel, and a named 20-joint skeleton.
- The mesh is skinned and ships with authored idle, walk, run, jump, block, dodge, attack, heavy attack, cast, hit, stagger, and death clips. Player movement, airborne state, guard, and combat action select the corresponding imported animation.
- The existing procedural character remains as a visible fallback if the imported model or its animation player fails to load. Its rig is retained for current weapon attachments and gameplay effects.
- Added `tools/make_kael_model.py`, a standard-library-only reproducible source generator for the GLB.

## Validation and remaining art work

- Godot 4.8 editor import/script parsing and a 300-frame headless startup passed without recognized script errors.
- The restricted `user://` environment still prevents Godot from writing user logs/snapshots. The editor also reports an image-display warning while printing an error, and forced headless shutdown may report resource cleanup warnings. These did not fail the startup check.
- This is the first integrated skinned hero asset, not a claim of GTA: San Andreas/Vice City fidelity. Its proportions, face readability, animation transitions, weapon alignment, and lighting still need an in-game visual review. Other characters, animals, enemies, bosses, and most world assets remain interim procedural art.
- No interactive playtest was performed in this pass.
