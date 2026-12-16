# v122 — Give the prologue a clean frame

- Hide the gameplay HUD while the opening cinematic runs, so status bars, objectives, minimap, and control hints do not compete with the prologue's captions and character shots.
- Restore the same HUD before the opening completes and the first-steps field lesson appears. The title screen's existing HUD visibility and pause behavior remain unchanged.
- Confirmed the overlap in Godot's live play preview before making this correction. Review the opening again after this change to verify its captions stay legible at the project window size.
- Godot 4.8 headless editor scan and 300-frame startup both exited with code 0 and no recognized script/parse errors. In the live Godot game preview, the opening began with the gameplay HUD hidden and Skip returned to the chapter/first-play state with the HUD restored. The editor reported existing restricted `user://` writes and RichTextLabel/shutdown warnings.
