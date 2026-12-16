# The Ashen Crown — v85

## Kael hero silhouette and cloth animation pass

- Added a reusable tapered low-poly cloth mesh generator with generated surface normals.
- Rebuilt Kael's scarf tail as a separately pivoted cloth element rather than a rigid block-like panel.
- Added split, tapered coat-tail panels with restrained silver hem accents to reinforce the protagonist's silhouette.
- Added secondary motion to the scarf and coat tails, driven by locomotion and sprint state.
- Preserved the existing named limb pivots, hand attachment, sword mount, collision capsule, combat calls, camera and save format.
- No NPC or hostile models are changed by this protagonist-specific pass.

## Art direction

The goal is a deliberate early-2000s dark-fantasy action-RPG presentation: readable silhouette, layered costume construction, restrained silver/burgundy accents, and cloth motion that supports the character rather than adding noisy decoration. This remains a procedural low-poly production asset and is not yet a final sculpted/weighted hero model.

## Validation

- Source-level checks: patch anchors found, helper defined once, required node names and animation references present, balanced delimiters.
- ZIP integrity checked after packaging.
- Godot 4.3 executable is unavailable in this environment; engine import, GDScript parse, rendered appearance, animation deformation and gameplay QA remain outstanding.
