# Art Direction — The Ashen Crown

## Visual target
Aim for the readability and compact open-world presentation of an early-2000s 3D action-adventure: clear silhouettes, strong landmarks, distinct districts, tactile materials, and deliberate camera framing. The target is a modernized retro 3D aesthetic, not a promise of one-to-one Grand Theft Auto: San Andreas fidelity.

## Shape language
- Buildings: broad plaster masses, dark exposed timber, steep roof silhouettes, narrow windows, readable doors and chimneys.
- Characters: recognizable head/torso/limb proportions, signature cloak/headwear, limited material palette, expressive idle poses.
- Props: oversized readable silhouettes for shrines, bells, signs, carts, graves and interactables.
- Terrain: a clear road hierarchy, stone paths, grass verges, distant ridge silhouettes and landmark framing.

## Palette and atmosphere
- Valdris uses soot brown, cold slate, faded moss, ash grey and small warm amber light sources.
- Warm light belongs to people and remembered places; cold blue-green belongs to the Heartfire's damage.
- Fog should reveal distance layers and hide the edge of the playable region. Avoid volumetric fog on low-end targets.
- Use a restrained amount of ash particles. They should reinforce the setting, not obscure play.

## Asset production path
1. Replace procedural placeholder meshes with authored low-poly models while preserving collision footprints and node names.
2. Use 256–512 px tileable albedo atlases for common materials; reserve 1K textures for hero props and character faces.
3. Prefer baked or vertex lighting and shadowless local lights. Keep dynamic shadow count at zero or one on low preset.
4. Use simple LODs for buildings, trees and large props; disable animation and expensive material features outside the camera range.
5. Character quality should come from silhouette, facial texture, cloth color blocking and animation timing before increasing polygon count.
6. Build a small library of reusable modular wall, roof, beam, window, door, fence and rubble pieces.

## Performance budgets (low preset)
- Compatibility renderer.
- Target 30 FPS on older integrated graphics; optional 60 FPS on stronger hardware.
- Keep visible CPU particles below roughly 50 in the village.
- Keep local shadowless lights limited and short-range.
- Use static collision for buildings and simple capsules for characters.
- Avoid real-time global illumination, volumetric fog, screen-space reflections and heavy post-processing.

## Audio identity
- Ambient beds should be quiet and sparse, with distinct regional layers.
- Important story moments can use silence instead of music.
- Character voice performance should be natural, restrained and emotionally specific; avoid generic fantasy narration.
