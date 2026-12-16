# The Ashen Crown v40 — Open-World Consolidation

This archive consolidates the planned v33–v40 direction into one deliverable, based on the supplied v32 project.

- Expanded the island footprint and added distinct Westreach, Sunmere, High Crown, and Southwatch regions.
- Added regional roads, river corridors, waterfalls, bridges, ridges, cliffs/coast dressing, farms, forts, lighthouse, observatory, and settlement hubs.
- Added six enterable building destinations with generated furnished interiors and return triggers.
- Added settlement sentinels and light-weight wandering wildlife.
- Added merchant supply purchases, currency, faction reputation state, regional discovery tracking, minimap, and island chart.
- Persisted v40 currency, discovery, and faction values in save metadata version 10.
- Retained the existing central story, quests, combat, equipment, save/load, ambience, and three original settlements.
- Expanded the `_box()` call sites continue to use the typed helper signature `(Node3D, Vector3, Vector3, Color, bool)`; no `StandardMaterial3D` is passed as the fourth argument in the project scripts.

## Validation status
- Static project resource references and script delimiter checks are included in `data/static_review_v40.txt`.
- Runtime/editor validation remains outstanding because no Godot executable is available in the build environment.
