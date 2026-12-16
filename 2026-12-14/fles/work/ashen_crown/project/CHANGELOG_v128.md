# v128 — First-session readability and presentation

This batch addresses the first playtest impression as one connected pass: land readability, the UI's screen layout, and contextual feedback.

- Procedural island terrain and its starting apron now disable face culling. This protects the generated surfaces from appearing absent on renderers that disagree with the winding of the generated triangles.
- The terrain albedo is brighter and warmer, and distance fog density/aerial perspective are reduced. Region-specific haze remains, with lighter values so it gives atmosphere without washing out the ground.
- The minimap moves to the lower-right corner, leaving the tall quest/status panel clear. The old bottom-left control plaque is hidden because it covered the map at the tested compact height; controls remain in Help / Field Manual and their contextual interaction prompt.
- Tutorial cards size themselves for short preview windows, and the bottom interaction/navigation/subtitle areas no longer stack on top of one another.
- The subtitle background is hidden when no caption is active and appears only while a message is shown.
- v127's grounded boot placement, human scale and target-matched E prompt remain in this build.

## Review status

The previous rendered review identified the land as a flat blue-gray, water-like sheet and showed HUD/map overlap at 990×557. These changes address the likely face-culling and fog causes and the known UI collisions. Godot 4.8 editor scan and 300-frame headless startup passed. Rendered gameplay captures at 1280×720 and 990×557 show the land clearly and the minimap/lesson card separated. These captures do not verify every terrain/building collider or the full title-to-campaign session; retain those checks for playtest.
