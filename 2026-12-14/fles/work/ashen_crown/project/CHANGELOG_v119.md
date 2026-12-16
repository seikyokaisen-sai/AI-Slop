# v119 — Blend Valdris's spawn plaza into the ashland

- Added a 512×512 seamless Valdris ash-soil tile and its standard-library generator at `tools/make_ashen_ground.py`. The palette uses subdued ash, charcoal soil, and restrained lichen variation; the tile remains compact at 173 KB.
- Replaced the high-frequency world-ground tiling with broad, quieter variation sized for gameplay-distance readability.
- Rebuilt the starter spawn apron as a UV-matched mesh using the same ground material and world-scale texture coordinates as the heightfield terrain. It retains the safe collision footprint while removing the conspicuous rectangular patch with a mismatched tint.
- Godot 4.8 import/script scan and 300-frame startup passed after v119 without recognized script errors. A 1280×720 renderer capture shows the plaza blend, though the wider starter settlement remains sparse and its architecture still needs substantial art work.
- Godot cannot write its `user://` log/snapshot storage here. Editor RichTextLabel and shutdown resource warnings remain; the capture also printed shader-cache warnings because that same user folder is unavailable.
