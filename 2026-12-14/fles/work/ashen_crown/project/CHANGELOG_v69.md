# v69 — Character Motion & Presentation

## Implemented
- Added alternating swing-foot lift to Kael's procedural locomotion so the moving boot rises during its swing phase while the opposite boot remains planted.
- Added subtle upper-body counter-sway tied to the player stride.
- Added secondary breathing and head-settle motion to NPC character rigs without taking ownership of axes animated by the existing AnimationPlayer locomotion clips or NPC gaze behavior.
- Updated project display name and README milestone notes.

## Compatibility
- No new external assets, plugins, input actions or save fields.
- Existing low-poly rigid-pivot character construction and Compatibility renderer retained.

## Validation
- Static source review and archive integrity checks are performed for this package.
- Godot 4.3 editor import, parser, animation appearance, combat pose transitions and in-engine foot contact still require validation on a machine with Godot installed.
