# The Ashen Crown — v89

## Living settlements: occupation spaces

This milestone adds authored workspaces to complement the existing NPC daily schedules and occupation-specific animation states. Valdris receives market stalls; Orin’s smithy receives an anvil and quenching station; Greyfen receives a fish-drying rack; Cinderwatch receives ore sorting bins and a shift board; and Pella’s route receives an herb-drying frame.

The props use the project’s existing low-cost procedural mesh/material helpers and follow the existing terrain heightfield. They do not introduce new collision bodies or alter quest/save formats. The existing NPC schedule/AI remains in place; this pass improves the visual connection between occupations and the settlements.

## Validation

- Confirmed the v89 builder is called during world initialization.
- Confirmed all added geometry uses the existing `_v75_prop` helper.
- Godot import/parser/runtime and in-engine visual checks remain outstanding.
