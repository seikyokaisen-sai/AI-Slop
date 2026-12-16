# The Ashen Crown — v105

## Settlement variety and motion
- Broke Valdris's two-row cottage pattern into a staggered village arrangement with varied footprints and roof directions while preserving the established central paths and story landmarks.
- Added four low-cost house families to town buildings: porch-fronted cottages, steep-gable homes, awning-fronted shops, and annexed workrooms. Each uses the existing house-shell and doorway approach.
- Corrected the town-house material tint so the supplied regional wall palette is actually applied. Greyfen uses moss-worn stone with peat-weathered grey-green and driftwood hues; Cinderwatch uses iron-dark stone with quarry-worn plaster and rusted timber tones.
- Repositioned both settlements' homes into less geometric clusters around, rather than directly on top of, their central workspaces and residents.
- Added lightly swaying hanging shop signs. This keeps set dressing active without adding high-cost physics or extra draw-heavy simulation.

## Interface presentation
- Created an original broken-crown and bell sigil and used it across title, pause, loading, settings, help, HUD, and Field Compendium surfaces.
- Unified menus, subtitles, HUD and journal panels around square-cut ink-and-brass surfaces; improved HUD heading and meter hierarchy.
- Added short fade-in transitions for menu layers and the Field Compendium.
- Wrapped the Field Compendium page text in a scroll view so longer quest and lore pages remain readable.

## Validation
- Godot 4.8 headless editor scan and 300-frame startup completed without script parse or startup errors.
- This environment still cannot create Godot's `user://` log/snapshot folders. Forced shutdown reports the known four ObjectDB instances and two resources in use.
- Interactive review is still needed for settlement clearances, roof silhouettes, sign motion, menu timing, UI clipping, aspect ratios, and subtitle readability.
