# The Ashen Crown — Production Roadmap v82

## Milestone v82 — Species identity and creature silhouette refinement

### Implemented
- Extended v81 creature profile prototypes with species-level visual details while preserving the shared low-poly art direction and lightweight procedural construction.
- Aquatic profile receives dorsal fin, paired pectoral fins and gill plates; fins animate during locomotion.
- Root/burrow quadrupeds receive dorsal thorn details; other quadrupeds receive contrasting mane plates.
- Wraiths receive a floating halo and trailing shroud ribbons.
- Armored brutes receive a chest crest and layered rib plates.
- Existing profile-aware chase/combat logic, actor metadata, NPC schedules, rig animation and save/load data remain unchanged.

### Limitations
- Geometry remains procedural blockout art, not final authored/UV-mapped/weighted creature assets.
- Aquatic locomotion is still a land-based prototype with fin motion; swimming and water navigation are not implemented.
- No Godot executable was available; no engine parser/import/runtime verification is claimed.

## Next milestones
- v83: terrain/collision/navigation audit, slope traversal, bridge and road continuity, biome transitions, and interior traversal.
- v84: NPC schedules, role interactions, settlement services, guards, patrols and local events.
- v85: connect combat, magic, progression, crafting, faction reputation, companions and campaign quest flags.
- v86: expand toward 50+ genuinely distinct enemies, wildlife ecology, eight-region content and dungeon roster.
- v87: audio, accessibility, controller support, performance, save/load regression and release-candidate QA.
