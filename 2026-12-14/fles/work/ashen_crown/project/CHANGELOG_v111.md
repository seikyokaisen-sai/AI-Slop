# v111 — Character scale and build identity

## Proportion pass

- Reduced Kael's complete visual model to 82% height while keeping his established width and depth proportions. This brings his skinned silhouette closer to the 1.8-unit player collision capsule and makes his height read more naturally against the world.
- Applied the same height convention to residents and human-shaped enemies so the protagonist does not become conspicuously shorter than everyone else. Non-human creature silhouettes retain their authored scale.
- Lowered the third-person camera pivot to 1.42 world units to match the revised human height and preserve a natural shoulder view.

## Cohesion and validation

- Updated the Godot project title to v111 and replaced its stale, feature-packed v107 description with a concise description of the actual setting and prototype.
- Godot 4.8 import/script scan and 300-frame startup passed after this pass with no recognized parse or startup errors. Restricted `user://` log/snapshot writes failed, editor startup emitted a RichTextLabel image warning, and forced shutdown reported resource cleanup warnings; none failed validation.
- Interactive visual review is still needed to confirm doors, camera framing, weapon grip, and boss scale at play distance.
- The project remains an early foundation. This pass establishes a consistent baseline for human scale; buildings, props, mounts, and every region still need a scene-wide proportion audit.
