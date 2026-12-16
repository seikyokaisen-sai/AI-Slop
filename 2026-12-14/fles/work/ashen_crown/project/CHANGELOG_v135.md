# v135 — Boss reactions

This art batch completes two missing reaction states on the four major boss rigs so their authored models can respond to combat and defeat instead of relying on a static pose or improvised procedural fallback.

## Models and animation

- Added authored `hit` and `death` animation clips to the Root-Eater, Bell-Mire Bride, Kiln Warden, and Prince Vaelor GLBs.
- Regenerated those four models from the project's existing procedural model tools. Their low-poly silhouettes, palette and original model identity remain intact.
- Each imports with a skeleton and non-empty `idle`, `walk`, `attack`, `hit`, and `death` clips. The focused Godot runtime check played the death clip on every model.

## Validation

- Godot 4.8 editor import/script scan: pass.
- Godot 4.8 300-frame headless main-scene startup: pass.
- Four-boss skeleton/clip import and death playback check: pass.
- The previously completed v134 terrain-sector seam, choice-aware guardian aftermath, and rapid five-region ambience tests remain part of this source build; see `CHANGELOG_v134.md`.

## Still needed

- Review hit/death pose timing, foot/weapon alignment, camera framing, and transition blending in the running game.
- Connect every regional guardian model to its complete combat animation/state machine; verify all bosses use hit/death responses, audio, VFX, and defeat cinematics.
- Bosses are improved prototypes, not final-quality animation or a complete bestiary. The larger campaign, world, and art remain unfinished.
