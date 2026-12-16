# The Ashen Crown — v94

A compact but substantial handcrafted open-world dark-fantasy action RPG. The island spans eight distinct regions and prioritizes authored routes, memorable landmarks, fogged sightlines, elevation, walk-in interior slices, regional stories and systemic NPC life over empty acreage. Its visual target remains coherent, atmospheric low-poly 3D with a deliberate early-2000s character.

## Open the game
Open `project.godot` with Godot 4.3 or newer (Compatibility renderer). On Windows, `tools\\validate_godot.bat` runs the project's headless import/script checks and a bounded startup test, writing logs under `validation_logs/`.

## v94 highlights
- Hostile rigs select idle, walk and run animation clips from AI movement speed instead of sliding in idle.
- Attack and stagger clips retain priority over locomotion until their action window expires.
- Kael now performs a dedicated fall/death pose before safe respawn.
- Player action timing is centralized for consistent transitions.
- Existing v93 save format and the eight-region world are preserved.

## Browser companion
Open `browser_demo.html` for the Silt Cathedral mechanics slice. Controls: WASD/arrows move, E interact, Space dodge, F strike, Esc pause. This is a companion prototype, not a Godot Web export; the Godot project remains authoritative.

## Validation status
Source-level delimiter checks and browser-demo JavaScript syntax checks pass. Archive integrity is checked in `data/static_review_v94.txt`. Godot 4.3 is not installed in the build environment, so engine parsing, imports, runtime animation review, and full save/load gameplay regression remain pending. Do not treat source checks as runtime certification.

See `CHANGELOG_v94.md` and `data/production_roadmap_v94.md` for this milestone and the next production gates.
