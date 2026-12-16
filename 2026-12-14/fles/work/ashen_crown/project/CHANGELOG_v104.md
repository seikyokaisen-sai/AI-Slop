# The Ashen Crown — v104

## Opening cinematic pass
- Replaced the opening's hard camera snaps with eased camera and focus travel across the established shots, with a short hold after each move for dialogue and world detail to land.
- Added restrained caption and caption-panel fades and an unobtrusive skip hint. Esc, Space, or Enter fast-forwards the intro while allowing its normal cleanup, chapter card, player camera restore, objective, and save initialization to finish.
- Moved Nessa, Mira, and Kael's talk gestures ahead of their respective dialogue framing so the performances read during the line rather than after it.
- Added a bespoke slow prologue score cue and a music update guard so normal biome changes do not interrupt it. The cue crossfades back to Valdris when control returns.
- Kept the sequence in the existing 3D scene, UI layer, procedural character rigs, and generated audio pipeline to avoid heavyweight cutscene assets.

## Validation
- Godot 4.8 headless editor scan and 300-frame startup completed without script parse or startup errors.
- The scene reaches the opening camera sequence during the bounded startup. Full visual review of framing, aspect ratios, skip input, and music transitions still needs an interactive playtest.
- Godot could not create its `user://` log and snapshot directories in this environment; forced exit also reported the existing ObjectDB/resource-in-use warnings. These environment warnings did not fail the script scan or bounded startup.
