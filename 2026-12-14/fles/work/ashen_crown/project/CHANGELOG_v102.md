# The Ashen Crown — v102

## Original character materials
- Added a reproducible Godot texture generator at `tools/make_story_fabrics.gd` and created five 128×128 tileable original fabric textures: Kael's burgundy braid, Mira's reedweave, Aldric's ash uniform, Rook's archive cloth, and Marden's refuge wool.
- Applied each texture to the corresponding costume and Kael's scarf. These small assets preserve the project's low-poly, laptop-friendly art target.

## Equipment presentation
- The Equipment page now shows weapon style and lore, armor defense and perk, both relic effects, and the Underfurnace set resonance when its armor and accessory are paired.
- The Cinderwatch and Greyfen quest journals now use clearer return-to-character states after their witness steps.

## Validation and limits
- Godot 4.8 headless editor import and bounded startup completed with no script errors. The sandbox still blocks Godot's `user://` logs/snapshot storage and reports its known shutdown resource warnings.
- Image-generation service tooling was not exposed in this workspace, so this pass uses deterministic, editable game-native texture generation. The project's model, animation, portrait, and cinematic art pipeline still needs a larger original asset pass.
