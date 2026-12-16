# v113 — The in-game interface speaks the same visual language

- Reused one shared region resolver for the top-left HUD title, top-right place plate, regional chart, minimap, encounter/music context, and pause-menu location. Interiors now keep their true exterior region across all of these displays.
- Increased HUD panel width and hierarchy; raised health/Aether/stamina labels and bars to readable sizes, added percentage readouts, enlarged quest/gear text, and moved the control legend away from the expanding quest panel to a clear lower-left slot above the minimap.
- Enlarged tutorial type and spacing while retaining the ink, parchment, brass, and crown/bell motifs.
- Settings sliders now show their live numeric value and unit/percentage. This makes camera, volume, and subtitle calibration legible and easier to compare.
- Pause-menu location now shows the actual region when opened.
- Godot 4.8 import/script parsing and 300-frame startup passed. A live renderer capture at 1280×720 confirmed the HUD hierarchy, percentage bars, readable objective, separated controls, and minimap fit. A second capture confirmed all settings rows and value readouts fit on the calibration page at that resolution. Smaller resolutions and longer side-quest stack states still need review.
- Capture showed the current world art still has obvious blockout-like distant buildings and bare expanses around the starting area. The UI pass improves legibility but does not resolve that larger world-art gap; future work should prioritize the starter village's architecture, lighting, and street life against the requested GTA-era authored-world benchmark.
