# v116 — Improve shadow and material readability

- Raised the broad ambient fill range and slightly relaxed contrast while retaining a restrained regional palette. This helps faces, plaster, timber, and terrain retain readable form under roofs, in shadow, and around dusk without adding more realtime lights.
- Kept the original warm sun / cool Heartfire direction and unsaturated dark-fantasy treatment; verify the result in multiple regions and at night before further tuning.
- v115 title screen now hides HUD layers and reveals the live world behind the menu; v114/v115 changes remain part of this snapshot.
- Godot 4.8 import/startup validation and a fresh 1280×720 renderer capture should be performed before packaging.
