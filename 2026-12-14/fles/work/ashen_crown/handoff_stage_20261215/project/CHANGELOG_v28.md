# The Ashen Crown v28

## Critical player-camera fix
- Player now enters the active scene tree only after its visual rig, CameraPivot, Camera3D, and collision shape are created. This prevents `_ready()` from resolving `CameraPivot` before it exists.
- Mouse-look and interaction raycasting now guard against a missing camera pivot, preventing null-instance rotation/access errors if a scene is modified later.

## Visual upgrade
- Reworked procedural sky palette for a more layered ash-dusk horizon.
- Enabled restrained glow for emissive lanterns and spell effects.
- Enabled bounded two-split directional shadows with conservative distance/bias settings.
- Tuned atmospheric fog and aerial perspective for more depth between settlements and distant terrain.
- Added three batched ground-cover clusters with deterministic placement, increasing landscape density without creating hundreds of individual scene nodes.
- Added subtle warm directional-light color grading through the day cycle.

## Performance intent
- Ground cover uses MultiMesh batches; shadows are distance-limited. The project remains on the Compatibility renderer.

## Verification
- Static source and resource-path checks only. Godot is not installed in this environment, so this archive has not been engine-imported or runtime-tested here. Please run it in Godot 4.3+ and report any parser/runtime output.
