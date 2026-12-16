# The Ashen Crown — v96

## Story guidance and regional chart
- Added brief, persistent tutorial cards for first movement, combat, investigation, leveling, Aether, interiors, mounts, and the regional chart.
- Added a permanent Help / Field Manual entry from both the title and pause menus so players can revisit controls and system explanations.
- Added Crownscar to regional chart discovery and current-region reporting. The route remains marked as sealed and off the minimap until the required four regional testimonies open it.
- Updated exploration help to explain the actual eight-open-region plus one-story-gated-region layout.
- Compressed the always-visible control legend into two readable rows and raised tutorial cards so they no longer collide with the objective marker or subtitle area.
- Added original low-cost ambient loops for all nine regions, an interior hearth tone, and a rain layer. Region and interior changes crossfade the ambient bed; a new separate setting controls ambience/weather independently from effects and voices.
- Interior exits now require pressing E while at the marked doorway; the exit prompt responds when Kael approaches, matching the tutorial and avoiding accidental exits while exploring rooms.

## Compatibility and validation
- Tutorial completion flags use the existing saved `world_flags` array.
- No save-schema change or new asset dependency was introduced.
- Godot 4.8 headless editor import/script parsing passed. A bounded headless startup exited with code 0; forced shutdown emitted resource-leak warnings. Interactive visuals and full save/load regression still need review.

## Production status
This remains a playable prototype. The larger world, extensive handcrafted campaign, unique production-quality character and creature models, full animation set, and several-hundred-item content target remain future work.
