# The Ashen Crown — v88

## Regional ecology and ambient wildlife

This milestone builds on the v87 navigation and landmark work. It adds ten named, non-hostile ambient fauna actors distributed across the established regions: Greyfen marsh heron and reed hare; Blackpine fox and forest deer; Sunmere field hare and grazing goat; Westreach cliff goat; High Crown snow hare; Southwatch shorebird; and a Cinderwatch rock lizard.

Fauna use lightweight procedural silhouettes and a low-cost home-range roaming behavior. They select small wander targets around authored home positions, move along the existing terrain heightfield, and flee from the player at close range. They are not combat encounters, do not enter the hostile group, and do not modify quest/save state. This is a foundation for regional ecology rather than a claim of a full animal simulation.

## Validation

- Source edits checked for balanced delimiters and expected function/call presence.
- Archive integrity checked with `unzip -t`.
- Godot 4.3 import, parser, runtime, animation and in-engine visual checks remain outstanding because the engine executable is unavailable in this environment.
