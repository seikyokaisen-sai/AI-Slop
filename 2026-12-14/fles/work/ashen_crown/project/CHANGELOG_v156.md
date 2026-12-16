# v156 — gameplay HUD layout and legibility

## Changed

- Grouped combat and field meters, level/experience, loadout, and purse in one primary status plate.
- Removed the repeated game/region header and placed the objective and bearing inside a framed navigation inset beneath current location context.
- Framed the minimap and kept currency inside the status panel rather than floating over the world.
- Made region-discovery feedback generic so it does not repeat the current region name shown in the location panel.
- Separated tutorial, interaction-prompt, subtitle, and achievement-toast lanes.
- Added HUD layout checks for 1280×720 HD and supported smaller windows: 960×540, 800×600, and 640×480.

## Verification

- `work/qa_gameplay_hud_redesign_v156.gd` passed all four viewport sizes, including bounds, grouping, and overlap checks. Screenshots at 1280×720 and 960×540 were captured and reviewed; user visual approval is still pending.
- `work/qa_retro_ui_skin_v154.gd` passed after its loading-panel check was corrected to inspect the panel child directly instead of relying on a generated node name.
- Regression gates passed for Last Watch outcomes and recovery, Gullwatch's signal story/platform, recovery/manual-save isolation, controller mappings, interaction-target caching, regional map marker updates, loading cancellation, settings persistence, subtitle contrast, and terrain cache/streaming. The Last Watch QA now accounts for related milestone rewards without masking repeat payouts; the interaction-cache QA models the authored camera hierarchy, checks its refresh against monotonic time, and exits cleanly on failures.
- Godot 4.8 completed a bounded 300-frame main-scene boot with exit code 0. It reported ObjectDB/resource cleanup warnings at shutdown.
- Target Ryzen 5 5500U performance has not been measured. The display target is HD 1280×720, not Full HD.
