# Changelog — v58

## Focus: consequential dialogue
- Added a reusable parchment-style dialogue-choice panel.
- Added two early narrative decisions: Kael's first response to Mira, and what to do with the truth revealed by the Memory Seal.
- Stored decision flags in the existing `world_flags` save field so older v16 saves remain readable without migration.
- Added decision-specific chronicle/codex records and follow-up lines for Mira, Elowen and Brother Cael.
- Prevented interaction input while a dialogue choice is awaiting a response.

## Design direction
The project is being shaped as a compact, authored RPG. Production value should come from memorable places, character relationships and consequences, not raw map acreage.

## Validation
ZIP integrity and static source inspection only. Godot runtime/editor validation remains outstanding.
