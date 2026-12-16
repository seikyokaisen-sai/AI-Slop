# v16 — Stability & Combat Fixes

- Restored missing gear state declarations in player script.
- Added missing inventory/equipment UI and defeated-enemy state declarations in world script.
- Repaired malformed final input action line in project.godot.
- Locked movement and enemy combat while Field Journal is open.
- Full consumable stacks no longer destroy pickups without granting the item.
- Save loading clamps health to at least 1.
- Delayed respawn checks player validity after its timer.
- Avoids duplicate named loot nodes.
- Save format version 5; earlier versions remain accepted.

## Validation
Static source checks and archive integrity only. Godot runtime validation remains outstanding.
