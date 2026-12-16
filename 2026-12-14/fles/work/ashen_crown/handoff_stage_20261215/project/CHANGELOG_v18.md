# v18 — Combat Mobility & Low-End Performance

## Gameplay
- Added a stamina resource and HUD bar.
- Sprinting drains stamina; stamina regenerates while not sprinting.
- Added a directional dodge on Q with a short burst of movement and brief damage immunity.
- Dodge costs 25 stamina and has a short recovery cooldown.
- Respawning restores stamina; loading a save starts with full stamina.
- Explicitly typed the quest dialogue result as `String` to avoid the dynamic-call inference error shown in the supplied screenshot.

## Performance
- Reduced HUD refresh frequency to approximately 8 updates per second instead of rebuilding its text every frame.
- Throttled enemy AI updates to 12.5 updates per second while scaling movement by the elapsed AI step.
- Disabled real-time directional shadows by default to reduce GPU cost on integrated graphics.
- Disabled 3D MSAA and retained the Compatibility renderer.

## Compatibility
- Kept save format version 5; existing v16/v17 saves remain compatible.
- No external assets or heavyweight plugins were added.

## Validation
- Source and project configuration were statically inspected.
- ZIP integrity checked after packaging.
- Godot executable was not available in this environment, so editor import and live gameplay testing remain outstanding.
