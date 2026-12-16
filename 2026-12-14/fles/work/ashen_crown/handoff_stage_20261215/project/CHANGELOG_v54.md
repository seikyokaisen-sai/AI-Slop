# The Ashen Crown — v54

## Retro interface and presentation pass
- Added a unified application Theme using an available system serif font stack (Georgia / Palatino Linotype / Book Antiqua / serif fallback) for a classic fantasy-RPG identity.
- Theme applies at the SceneTree root so HUD, inventory, prompts, labels and newly created controls share consistent typography and control styling.
- Added a pause menu with Resume, Save, Load, Field Journal / Inventory and display preset controls.
- Added dark parchment/iron panel styling, restrained brass borders, high-contrast hover/pressed button states and consistent spacing.
- Pause overlay remains interactive while the game tree is paused.
- Existing HUD and inventory layout retained to avoid breaking gameplay references; their controls inherit the global theme.

## Notes
- Font selection uses OS-installed serif fonts with fallback; no third-party font files are bundled.
- Display preset currently changes the preset indicator only; per-resolution layout scaling and a full options page remain future work.
- Static source review only. Godot runtime validation was unavailable in this environment.
