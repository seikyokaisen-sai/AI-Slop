# Controller support — v142

## Implemented and checked

- Left stick movement and right stick camera look use configurable deadzones and the existing look sensitivity / invert-Y settings.
- A jumps and accepts focused UI; X interacts and exits marked interiors; RB attacks; Y heavy attacks; LB guards; B dodges in play and backs out of menus; L3 sprints; R3 locks on; RT casts; Start pauses; View/M opens and closes the authoritative `WorldMap` field chart; LT mounts or dismounts.
- D-pad and left-stick navigation move UI focus. D-pad directions also select spells/weapons and use supplies while gameplay is active.
- View is removed from `ui_cancel` so it cannot conflict with map use. B remains the controller back action.
- Keyboard and mouse bindings remain: E interact, H mount, M chart, W movement, and left mouse attack.
- The mount refuses to answer within 12 metres of a hostile.
- Focused headless QA covers action mappings, analog move/look, pause-menu focus and cancel, real interior entry/exit, modern map discovery and locked-gate detail, View/B/M/Escape map close/open and pause restoration, the hidden legacy map layer, the hostile mount restriction, and safe mount/dismount. A separate controller UI harness covers title-to-Help navigation, Help topic focus, settings calibration adjustment, save overwrite confirmation/cancel, and all eight Chronicle entries with Chronicle 8 scrolled into view. It passed synthetic controller input at 640×480 and 1280×720.
- The authoritative `WorldMap` now adapts across 640×480, 800×600, 960×540, and 1280×720: stacked layout below 900 px, compact density below 1050×620, and a centered 1160×650 maximum at 1280×720. The fail-fast chart harness checks visible focused-region scrolling and verifies the map remains informational (no teleport).

## Limits still open

- No physical controller hardware or multiple controller brands were tested; the checks use Godot's synthetic pad events.
- Controller button rebinding and in-menu deadzone calibration are not implemented. Current deadzones use project settings with bounded defaults.
- The checked UI focus path covers title, Help, settings, pause, map, and Chronicle save/load. The Journal, shop, every dialogue choice, and other contextual dialogs still need a controller-only pass.
- Several secondary actions remain keyboard/menu only, including relic cycling, direct save/load hotkeys, and F1 tutorial dismissal. Saving/loading remains available from the pause menu and Chronicle stands.
