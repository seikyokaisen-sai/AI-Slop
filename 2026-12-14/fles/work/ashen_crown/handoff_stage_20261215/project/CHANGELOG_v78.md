# The Ashen Crown — v78

## Combat event animation integration

- Wired hostile and guardian attack wind-ups to the shared attack/heavy-attack clips.
- Wired incoming hits to hit/stagger reactions and boss phase transitions to a stronger action pose.
- Made actor animation dispatch accept the actual Area3D combat actor as well as visual Node3D rigs, resolving the parent CharacterModel when needed.
- Added per-actor one-shot animation locks so the NPC locomotion selector and hostile procedural arm posing do not immediately overwrite scenario clips.
- Added defeated-state guarding, removed defeated enemies from the hostile AI group, disabled their interaction/collision, and allow the death clip to finish before removing the actor.
- Delayed loot and campaign defeat notification until the death presentation completes.
- Preserved the existing modular 20-bone rigid-segment rig, procedural movement, combat values and PS2-era art direction.

## QA status

- Source-level checks completed for edited scripts and integration points.
- Godot 4.3 is not installed in this environment. Engine parser/import, animation-track path, runtime combat, save/load and visual QA remain outstanding and are not claimed as passed.
