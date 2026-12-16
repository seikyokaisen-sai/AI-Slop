# Changelog v160 — Valdris Mill Opening

- Replaced the Valdris mill's sealed front shell with a collision-backed doorway and added an enterable, compact mill interior.
- Kept the mill barred until the Hollowborn encounter is resolved. The Memory Seal now appears inside the mill for the opening's post-fight interaction; trying to advance the objective outside directs the player indoors.
- Added a marked exit, safe exterior return, working mill scenery, and a distinct worker-memory note recorded in the Chronicle.
- Extended `work/qa_opening_combat_v142.gd` to cover the physical entry, in-room Memory Seal interaction, exit, and return to Mira.
- Added `work/qa_valdris_mill_interior_v160.gd` for the entrance gate, room collision/floor, unique note, and safe return.

## Validation

- Godot 4.8 headless: `work/qa_opening_combat_v142.gd` passed.
- Godot 4.8 headless: `work/qa_valdris_mill_interior_v160.gd` passed.
- `git diff --check` passed.

The opening harness still teleports between major story beats. Continuous human traversal, save/Continue/recovery/New Journey coverage, in-game visual review, and target-laptop performance acceptance remain outstanding.
