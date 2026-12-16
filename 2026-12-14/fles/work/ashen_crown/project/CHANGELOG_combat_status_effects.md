# Combat status effects — v131 follow-up

- Burn and bleed previously set duration/damage metadata without any code ticking the damage, so their weapons and skills only created the appearance of a status effect.
- Added a low-frequency hostile status pass that applies one damage tick per second while burn or bleed is active, refreshes duration without resetting the current tick cadence, and keeps the strongest active application.
- Status ticks use the existing hostile damage/death pipeline but suppress repeated combat text, preserving normal loot and defeat handling.
- Rune Knight's **Living Etching** now applies its described bleed on heavy hits even when its weapon has no bleed affix. Veil Dancer's third-hit bleed, bleed weapons, and Cinderwake/fiery weapon burns use the same tick path.
- Hardened the player's world-flag lookup when the current scene does not expose `world_flags`, and removed a failing boolean conversion in the interaction prompt query.
- Scope: this implements player-facing damage over time for burn and bleed. It does not add new status types, unique enemy resistances, or status-specific animation sets.
