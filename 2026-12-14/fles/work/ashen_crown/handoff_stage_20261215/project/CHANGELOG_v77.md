# The Ashen Crown — v77

## Scenario animation foundation

- Expanded the shared modular humanoid AnimationLibrary with one-shot scenario clips: hit, stagger, attack, heavy attack, block, dodge, cast, interact, death, talk, work and celebrate.
- Added `trigger_actor_animation(actor, action_name)` so player, NPC, hostile and boss callers can request the same authored pose vocabulary.
- Connected `trigger_player_animation` to the player's rig AnimationPlayer while retaining the existing procedural locomotion/combat response as a fallback layer.
- Kept the existing idle/walk/run loops and PS2-era rigid-segment art direction.

## Integration note

The animation library is available on actors created through the shared character-model path. This milestone establishes reusable clips and dispatch; not every gameplay event is yet wired to an actor-specific clip. Death/corpse persistence, enemy-specific hit reactions, boss phase transitions, NPC emotes and animation blending require in-engine integration and QA.
