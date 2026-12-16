# The Ashen Crown — v91

## Settlement depth pass
- Added Valdris and Cinderwatch watch residents with short, looping patrol routes.
- Patrol targets are terrain-height sampled and use the existing lightweight actor movement and awareness system; no NavigationServer or new physics bodies were introduced.
- Added four low-energy, shadowless settlement light pools that fade in at night and fade out during daylight.
- Guard occupations are explicitly identified so their patrol behavior is distinct from civilian work schedules.

## Compatibility and validation
- Existing NPC, quest and save data structures remain unchanged.
- Source-level delimiter and targeted integration checks passed.
- Godot 4.3 import/parser/runtime/visual QA remains outstanding; no engine validation is claimed.
