# UI accessibility note — v132

## Reduced menu and loading fades

- **Location:** Settings / Calibration, under Sound & Display.
- **Control:** `REDUCE MENU / LOADING FADES` check button.
- **Saved config:** `user://ashen_crown_settings.cfg`, section `[settings]`, key `reduce_menu_motion`.
- **Default:** `false` (existing installations and fresh configs retain the normal 0.20-second menu fade).
- **When enabled:** title, pause, settings, and Help overlays appear without the menu fade; the loading-screen close transition also becomes immediate. The setting is stored on every change and applied for the next transition.
- **Scope:** This only removes UI transition fades. It does not alter gameplay, the camera, cinematics, or world lighting.

The control uses the existing ink/brass settings style and standard Godot UI widgets; it adds no runtime processing. The setting is implemented in `scripts/retro_ui.gd`. Project-wide import/parse validation and visual review are pending in the parent integration pass.
