# The Ashen Crown — v56 (in progress)

## Chronicle, subtitle and chart pass
- Expanded the JOURNAL page into a chapter record with a live objective, regional side-story states, completion progress and a concise record of major events.
- Added a bounded, save/load-persistent quest-history list. Existing v16 saves migrate safely with an empty history; current quest and side-story state remains authoritative.
- Recorded key main-chapter and regional-story completion beats without creating duplicate quest state.
- Restyled interaction text as a dark, framed subtitle panel with longer display time for longer dialogue lines.
- Expanded the island chart with an active-chronicle readout, route notes and a compact legend while preserving the existing discovered-region and faction information.

## Remaining v56 work
- Add explicit player response choices with meaningful branch outcomes and persistence.
- Separate the codex from quest history and add subtitle size/background accessibility controls.
- Add a visual regional map rather than relying only on the existing chart text and minimap.

## Validation
- Static source and archive checks only. Godot is not installed in this environment, so editor import, GDScript parser validation and live gameplay checks remain outstanding.
