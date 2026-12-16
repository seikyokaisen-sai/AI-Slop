# The Ashen Crown — work-in-progress playtest

Double-click `The_Ashen_Crown_Playtest.bat` to launch the current project with Godot 4.8. The launcher opens a 1280×720 window and caps the frame rate at 60 for laptop-friendly play.

## Controls

- WASD: move; mouse: camera
- Shift: sprint; Space: jump
- E: interact; left mouse: weapon attack; right mouse: cast
- C: change spell; G: change weapon; Z / X: memory relics
- H: mount or dismount; M: regional map
- I: journal and inventory; Esc: pause, settings, and calibration

The title screen's **Begin the Chronicle** option starts the opening scene. Use **Settings / Calibration** to adjust mouse sensitivity, camera distance and field of view, audio levels, subtitle size, inversion, and fullscreen.

This is an in-progress playtest using the live workspace project. The current character models are procedural, low-poly segment rigs and the terrain, story, audio, balance, and quests remain in development. Their current presentation is below the intended Grand Theft Auto: San Andreas / Vice City era reference; that reference is for readable authored characters, animation, and world presentation, not realistic graphics. The present build is useful for checking controls and prototype systems, not as a finished visual sample.

The current UI typography pass introduces separate display, body, and inscription styles. Terrain already includes ridges, highlands, a marsh basin, ravines, and settlement flats; an added vertex-color pass gives biomes and exposed high ground clearer visual separation. The runtime ground collider now uses a heightfield and was checked at four separated elevations; a building wall collision was also checked. A full interactive collision pass is still needed.

The present island is roughly 0.4 km² of land. The expanded-world target is around the scale of GTA: San Andreas (about 36 km²), but that expansion is not in this playtest yet. It needs authored region layouts, biome-specific content, and terrain/detail streaming to stay laptop-friendly.

Godot 4.8 completed a headless startup pass without script errors. Its forced early shutdown reports resource cleanup warnings; an interactive playthrough and visual check are still outstanding.
