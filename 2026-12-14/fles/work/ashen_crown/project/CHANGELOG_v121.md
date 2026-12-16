# v121 — Frame the opening around its people

- Replaced Mira's two fixed-coordinate prologue close-ups with actor-relative camera framing based on her live transform and facing. The shots now keep the open face, copper braids, bell pin, and expression inside the frame if town placement changes.
- Added a measured close-shot lens and offset composition, easing between the established story views and the actor portrait before returning to the wider prologue lens.
- Preserved the fallback composition if an actor is unavailable, along with the existing skip controls, captions, timing, and story dialogue.
- This is a framing pass, not a finished cinematic or a complete character-animation pass. Review the opening in the normal game window for placement, expression, subtitle timing, and actor blocking.
- Godot 4.8 editor import/script scan and a 300-frame headless startup both exited successfully with no recognized script or parse errors. Restricted `user://` writes, a RichTextLabel image warning, and shutdown resource warnings were still reported by the environment.
