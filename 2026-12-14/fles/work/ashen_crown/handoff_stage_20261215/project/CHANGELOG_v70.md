# v70 — A Living World

## Implemented
- Added role-specific low-poly props for named residents to make occupations legible in-world before dialogue.
- Attached each prop to the existing right-arm pivot so it inherits the established rigid-pivot rig and animation clips.
- Added props for farmer, healer/priest, archivist, fisher, blacksmith, miners, tracker, herbalist and noble roles.
- Retained the existing NPC schedule/movement system, dialogue, disposition tracking, enemy logic and save pipeline.

## Art direction
- Props use existing character materials and primitive meshes; proportions and detail remain intentionally PS2-era and readable at gameplay distance.
- No new external assets, plugins, input actions or save fields.

## Validation
- Static source review and ZIP integrity checks performed for this package.
- Godot 4.3 editor import, parser, prop attachment appearance, animation clipping and in-game visual tuning still require validation on a machine with Godot installed.
