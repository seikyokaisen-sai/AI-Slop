# The Ashen Crown — v65

## Production validation workflow and project consistency

### Implemented
- Corrected the Godot project display name from v63 to v65 so the editor/project identity matches the packaged build.
- Added `tools/validate_godot.ps1` and a double-clickable `tools/validate_godot.bat` launcher for Windows.
- The validation script runs two bounded checks using the installed Godot executable: headless editor import/script parsing, then headless main-scene startup for 300 frames.
- The script captures output and exit codes in timestamped `validation_logs/` reports, with an explicit nonzero result when a stage fails.
- Supports `-GodotExe` or the `GODOT_BIN` environment variable; it does not silently download or install software.

### How to use on Windows
1. Install the Godot 4.3 Standard build (not the .NET build; this project uses GDScript).
2. Open the project folder and double-click `tools/validate_godot.bat`, or run it from PowerShell with `-GodotExe` pointing to the Godot executable.
3. Send the newest `validation_logs/godot_validation_*.txt` file back for diagnosis and fixes.

### Validation limits
- The launcher is included but has not been executed in this packaging environment because no Godot executable is installed here.
- A successful headless startup is not proof of visual quality, complete quest progression, combat balance, controller support, save/load integrity, or performance on target hardware.
- This remains a development build, not a release candidate.
