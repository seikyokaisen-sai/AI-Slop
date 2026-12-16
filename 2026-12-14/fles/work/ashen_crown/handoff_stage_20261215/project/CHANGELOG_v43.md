# The Ashen Crown v43 — Spellblade Combat Foundation

- Added three selectable Aether attunements: Heartfire Bolt, Winterbind, and Heartward.
- Added spell-specific Aether costs and cooldowns, an attunement cycle input (C), and HUD feedback for the selected spell.
- Winterbind slows a struck hostile's pursuit movement for a short duration; Heartward restores vitality and produces a brief golden aura.
- Persisted selected spell attunement in save metadata version 12; older saves safely default to Heartfire Bolt.
- Added a dedicated magic-system design document that distinguishes implemented mechanics from future scope.
- Updated the roadmap and controls to identify the next major production priorities: authored animation rigs, modular settlement assets, and terrain-cell streaming.

## Honest status
This is a gameplay foundation pass, not a completed magic progression system or a graphics-equivalent replacement for GTA: San Andreas. Spell visuals are lightweight procedural effects. Godot runtime validation was not available in this environment; editor import and in-game combat/save testing remain required.
