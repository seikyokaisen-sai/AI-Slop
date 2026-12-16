# v124 — Keep tutorials clear of the objective strip

- Shifted contextual lesson cards from the lower-right corner to the upper-right side, below the regional minimap. This preserves a clear center for the player and leaves the bottom objective/compass strip visible.
- Reduced the card width to 420 px and increased its height to allow long lesson copy to wrap without covering the action area.
- Visual review at the 990×557 embedded game viewport (16:9) exposed the lower objective/compass overlap in v123. The v124 preview confirmed the card sits below the minimap, clear of Kael and the bottom strip; F1 dismissal still works. Native 1280×720, longer lessons, and other aspect ratios need a separate check.
- Godot 4.8 editor import/script scan and 300-frame startup both exited with code 0 and no recognized script/parse errors.
