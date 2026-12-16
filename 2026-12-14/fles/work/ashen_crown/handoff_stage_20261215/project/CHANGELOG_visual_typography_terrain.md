# Visual typography and terrain pass

## Changes

- Added three distinct UI type roles: a heavier serif display face, a readable sans-serif body face, and a monospaced inscription face for labels and navigation.
- Applied display and inscription styles across the title screen, pause/settings/loading screens, field compendium, HUD, map location plate, and opening title cards.
- Added low-cost terrain vertex tinting so the existing marsh, Sunmere, pine uplands, and high exposed ridges have clearer regional and elevation color cues.
- Replaced the implicit terrain mesh collider with a grid-aligned `HeightMapShape3D`; the old setup left some elevated regions with no physics hit and let the player fall to the safety floor.
- Moved the safety floor well below the playable terrain so it no longer hides a missing ground collision.
- Updated the playtest notes to describe the current character and world presentation honestly: it remains below the intended PS2-era reference.

## Current limits

- Character forms still use procedural primitive meshes and rigid-segment rigs. They need authored silhouettes, proper skinning, expressive faces, and bespoke locomotion/combat animation before they approach the GTA: San Andreas / Vice City benchmark.
- The typefaces use Windows system-font fallbacks rather than bundled font files, so exact family selection can differ on other operating systems.
- Terrain tints and typography still need visual review in the interactive playtest.

## Validation

- Ran a temporary Godot 4.8 physics probe: the player landed on four sampled ground elevations and a building wall ray hit its static collider.
- Ran Godot 4.8 headless against the project after the collision change; startup completed without script errors.
- The forced-quit scene check reports resource cleanup warnings because it stops the running scene early.
