# v112 — Region context stays consistent

- Replaced the HUD's three-region X-coordinate shortcut with the same full ten-region resolver used by encounter and music systems. The player HUD now distinguishes Blackpine, High Crown, Westreach, Sunmere, Southwatch, Crownscar, and Vesper Strand as well as the original settlements and Heartfire.
- While inside a building, the HUD, regional chart, and minimap now derive location from the door's saved exterior return point. A house in Cinderwatch therefore remains Cinderwatch while its interior room is instanced at the shared interior coordinate.
- Standardized Cinderwatch's HUD identity to the regional chart name, **Iron March**.
- This correction connects existing content and makes exploration feedback truthful; it adds no new lore or mechanics. Godot import/script and startup validation is required before packaging.
