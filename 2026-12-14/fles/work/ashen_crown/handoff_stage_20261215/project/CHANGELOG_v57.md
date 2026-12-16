# The Ashen Crown — v57 (development build)

## Chronicle and presentation completion pass
- Added a separate FIELD CODEX page to the Field Compendium. Entries reveal as story and regional quest states become known; major recorded chronicle events are also indexed.
- Added subtitle text-size controls (14–28 px) and a three-step subtitle background-opacity setting.
- Persisted accessibility preferences and codex records in the existing ConfigFile save without changing the v16 save schema or invalidating earlier saves.
- Resolved a conflicting keyboard binding: F remains heavy attack and H now mounts/dismounts the horse.
- Replaced the text-only island chart with a stylized illustrated regional chart, route lines, settlement labels, discovered-region treatment, current-region emphasis, and a compact live status footer.

## Validation
- Source-level review and archive integrity checks only.
- Godot editor/runtime validation remains outstanding; no claim is made that the GDScript parser or live gameplay has been tested.

## Next
- v58: authored dialogue choices with persistent consequences, then combat/magic encounter depth.
- v59: systematic traversal and collision audit across roads, bridges, stairs, doors, slopes, and interiors.
