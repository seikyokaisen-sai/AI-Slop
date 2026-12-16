# The Ashen Crown — v55

## Field Compendium and input-flow refinement
- Rebuilt the inventory window as a larger field-compendium layout with CHARACTER, EQUIPMENT, SUPPLIES and JOURNAL tabs.
- Added live character vitals, current weapon and armor, spell attunement, coin purse, quick-use reminders, active quest progress and discovered side-story threads.
- The compendium reads actual player, quest and expansion-currency values rather than introducing duplicate inventory data.
- Refined the tab controls for keyboard/mouse use and retained the parchment, iron and aged-brass visual language.
- Fixed Escape routing so the in-game pause menu is handled by the retro UI while paused, the compendium closes before pausing, and the older player pause panel is only a fallback when the retro UI is unavailable.

## Validation
- Static source review and ZIP integrity check completed.
- Godot runtime/editor validation was not available in this environment; launch and gameplay checks remain required.
