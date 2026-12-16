# Gullwatch lower-harbor density pass — v141

## What changed

The existing Gullwatch builder now adds a distinct working quarter between Market Row and the ferry route:

- **The Ropewalk** is a long, low timber work hall with an exterior loading gallery, hemp-twisting crank, roof bracing, and a separate interior entry.
- **The Net Loft** is a narrow two-storey stone-and-timber building with an offset upper room, projecting shutter bay, and covered exterior stair.
- **The Salt Ledger Shed** is a lower flood-marked store with stone footings, a shed roof, stacked account boxes, and a covered counter.
- Three interactable details tell small local stories about worker pay, paired courier knots, and a passenger list erased after a flood.

These pieces use the game's existing material palette and static box collision helpers. They add no dynamic lights, imported meshes, or actor simulation. The new interior and clue interaction points are separated so one prompt does not mask the other.

## Verification

- Godot 4.8 editor import/script parse and bounded 300-frame startup passed after the city-builder edit; see the latest `validation_logs/godot_validation_*.txt` entry.
- `work/qa_gullwatch_density_v141.gd` exercised the new builder with a lightweight world stub. It confirmed all three discovery points, the ropewalk interior entry, separation between that entry and the closest clue, 23 static collision shapes, and 45 mesh instances.
- This checks script construction and collision-node presence, not player walkability, collider fit, terrain contact on the real heightfield, camera readability, or FPS.

## Scope still open

Gullwatch is not yet a finished city slice. The district still needs an in-game scale/grounding review, interior-specific furnishing, useful shop/activity loops, story missions with visible aftermath, and a fresh-save playthrough. The larger-world distance and terrain-streaming goals are unchanged.
