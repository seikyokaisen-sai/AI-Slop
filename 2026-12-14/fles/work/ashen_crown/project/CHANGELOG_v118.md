# v118 — Give Valdris's bell a story-worthy silhouette

- Replaced the old bell's sphere-on-posts placeholder with a flared, aged-bronze bell, rim, clapper, suspension loop, visible crack, stone feet, and timber frame. Posts and crossbeam now have static collision; the smaller decorative braces remain visual-only.
- Ringing the bell now gives the bell body a short, eased swing to match the sound and the prologue's central prop.
- Added a direct ground-drop verification after simulating dismissal of the title menu. Kael settled on the heightfield at four separate locations, with body-origin clearance within 0.03 m of sampled ground height. The menu intentionally pauses player physics until gameplay begins.
- Godot 4.8 import/script scan and 300-frame startup passed without recognized script errors. Runtime probes verified four ground drops and confirmed the bell swings about 8° on interaction, then eases back to rest.
- A close 1280×720 renderer capture shows the landmark in context. Godot cannot write `user://` logs/snapshot data here; it printed a RichTextLabel image warning, and movie capture exited with resource-cleanup warnings.
