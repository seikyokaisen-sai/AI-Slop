# The Ashen Crown — v51 Campaign Continuation & Persistence Pass

## Implemented
- Added the first playable campaign mission beyond the existing Chapter I finale: **A Bell Without a Hand**.
- After Chapter I, speaking with Nessa starts the mission and reveals the dusk-bell clue through character dialogue rather than a detached quest marker.
- The Old Bell can be rung during the authored dusk window. Its second tone opens the story path to the sealed cellar.
- The cellar reveals the Veyron reliquary. Recovering it completes the mission, equips the Veyron Heirloom, and records the completion in the save.
- Added mission-specific objective text, HUD progress, and compass navigation for the bell and cellar stages.
- Added save migration for the new mission state. Existing v14 and earlier saves remain loadable; old saves that already discovered the Buried Chime are reconciled into the cellar stage.
- Stamina is now persisted and restored instead of being silently refilled on every load. Old saves default to full stamina.

## Validation and limitations
- Static source review checks resource paths, duplicate function declarations, save-version consistency, and the new mission's state transitions.
- Godot 4.x is not installed in this environment, so engine parsing, import, physics, and a complete playthrough remain unverified. Do not treat this archive as runtime-certified.
- This is one complete playable campaign continuation, not the full 25-mission campaign. Later missions still require authored spaces, branching scenes, NPCs, and aftermath.
