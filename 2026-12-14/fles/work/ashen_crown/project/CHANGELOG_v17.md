# v17 — Type Safety & Stability Fix

- Fixed `world.gd` enemy distance inference: `var distance: float = ...`.
- Explicitly typed enemy chase direction as `Vector3`.
- Explicitly typed enemy attack timer as `float`.
- Updated project display name to v17.
- Kept save schema at version 5 for v16 save compatibility.

Validation: inspected the edited source and project configuration; ZIP integrity is checked after packaging. Godot runtime/editor validation is still pending because the Godot executable is unavailable in this environment.
