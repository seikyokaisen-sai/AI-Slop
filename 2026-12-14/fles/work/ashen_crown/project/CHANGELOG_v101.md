# The Ashen Crown — v101

## Equipment that changes play
- Applied armor defense to incoming damage (after guard reduction, with one damage minimum) so armor strength matters in combat.
- Watchkeeper's Mantle now restores additional stamina on a perfect parry.
- Underfurnace Plate extends burn duration. Coal-Eye Bead increases fire damage; wearing both expands Cinderwake's radius and impact.
- The Underfurnace secret now unlocks the actual Underfurnace Plate armor entry as well as Cinderwake, XP, and the existing recovery.
- The Ashguard pickup now records its catalog armor and equips it only when it improves the player's current defense.

## Direction
- The item system follows JRPG progression principles: signature gear should have a source, mechanical identity, and a role in a build. The current catalog has a broad base-plus-affix structure, but its unique base pieces, acquisition stories, and visuals still need substantial expansion.
- The full-release challenge target calls for preparation, readable boss patterns, regional hazards, and optional mastery, with fair hitboxes and viable build options.

## Validation and limits
- Godot 4.8 headless editor scan and bounded startup completed after these code changes without script parse or startup errors.
- The sandbox cannot write `user://` logs/snapshot storage; forced shutdown reports four leaked ObjectDB instances and two resources still in use.
- The new damage mitigation and equipment synergies need live balance testing across classes and enemy tiers.
