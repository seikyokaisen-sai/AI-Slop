# The Ashen Crown — v84

## Visual quality pass: settlement architecture

This milestone responds directly to the visual-quality concern: the world must read as a deliberately art-directed early-2000s fantasy action RPG, not a pile of default primitive shapes.

- Added a reusable architectural finish pass to starter-village houses and frontier-town house shells.
- Added exposed gable rafters, deeper eaves, ridge caps, stone corner quoins, dressed thresholds, door lintels, warm recessed window glazing, timber cross-rails and restrained iron fittings.
- Reused the project's existing timber and stone texture/normal-map pipeline rather than introducing unrelated material styles.
- Kept the additions static and collision-free to avoid changing walkability or actor navigation.
- Preserved the Compatibility renderer, low-poly silhouette language, existing house interiors, quests, NPC schedules, combat and save data.

## Art direction guardrails

- No default Roblox-like plastic materials, primary-color blocks, or toy-like proportions.
- Keep a restrained soot, slate, weathered timber, moss, ash and amber palette.
- Favor silhouette, material response, layered construction and readable lighting over raw polygon count.
- This is a visual foundation pass, not a claim that all placeholder meshes have been replaced by final authored assets. Kael, NPCs, creatures and major landmarks still require dedicated production models and in-engine review.

## Validation

- Source-level structural checks completed: balanced delimiters, one helper definition, and required texture assets present.
- ZIP integrity check completed after packaging.
- Godot 4.3 executable is unavailable in this environment; editor import, GDScript parsing, rendering and gameplay QA remain outstanding.
