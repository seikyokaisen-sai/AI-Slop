# The Ashen Crown — v103

## Guardian silhouettes and motion
- Added bespoke low-poly mesh features for all seven regional guardians: the Bell-Mire Bride's reed crown, bells and veil; Kiln Warden's burning chest and vents; Root-Eater's forked antlers and split jaw; Pale Astronomer's rotating orbit and moving stars; Drowned Admiral's bicorne, hook and ship-rib cape; Harvest King's grain crown and seed mask; and Saltbound Colossus's salt spires and tide core.
- Added Vaelor's broken diadem, Heartfire gauntlet, and winter mantle to distinguish the human antagonist from ordinary hostile residents.
- Added restrained motion to the signature pieces during idle and attack wind-up, using existing lightweight profile animations.
- The additions are mesh and material details under the existing character rigs. They are art direction progress, not final skinned source models or motion-captured animation.

## Validation
- Godot 4.8 headless editor scan and bounded startup completed without script parse or startup errors.
- `user://` snapshot and log output remains unavailable in this workspace; forced shutdown reports the known four ObjectDB instances and two resources in use.
- Interactive camera-distance checks are still needed to tune the new details at actual gameplay scale.
