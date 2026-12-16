# Art Direction — The Ashen Crown

## Visual target
Aim for the readability and compact open-world presentation of an early-2000s 3D action-adventure: clear silhouettes, strong landmarks, distinct districts, tactile materials, and deliberate camera framing. Keep the rendered art in that era's visual language while using modern design in exploration, quest consequences, accessibility, controls, saving, and streaming. The target is an original, optimized retro 3D RPG, not a promise of one-to-one fidelity to another game.

The quality ambition is to exceed classic open-world RPG benchmarks such as Gothic in world coherence, discovery, memorable places, and meaningful quests—not to imitate their content or claim awards. Keep the world, characters, story, music, and effects unmistakably original; use references for finish and clarity, never as templates to copy. Preserve the low-end laptop budget: author strong silhouettes and materials before adding costly effects, density, or draw distance.

## Shape language
- Buildings: broad plaster masses, dark exposed timber, steep roof silhouettes, narrow windows, readable doors and chimneys.
- Characters: recognizable head/torso/limb proportions, signature cloak/headwear, limited material palette, expressive idle poses.
- Props: oversized readable silhouettes for shrines, bells, signs, carts, graves and interactables.
- Terrain: a natural landform hierarchy of watershed ridges, valleys, marshes, escarpments, coast, and passes; roads follow usable grades and settlement needs rather than a regular grid. Use grass verges, distant ridge silhouettes, and landmark framing.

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

## Visual acceptance bar

- Primitive-only silhouettes are blockout or collision, not finished art. Major buildings need a readable roofline, facade depth, openings, structural logic, material separation, and a few region-specific signs of use; avoid toy proportions and repeated kit-built facades.
- A named place must read from the normal gameplay camera before adding more acreage. Review its approach, skyline, street scale, interior, day/night readability, and one representative gameplay screenshot at 1280×720 and 640×480.
- Every reused or licensed pack piece must be selectively reshaped, recolored, or dressed to serve the region. Reject it if the stock asset dominates the scene or weakens the game's silhouette language.
- Characters, creatures, VFX, and UI must remain legible during movement and combat, not only in a still preview. Effects cannot hide attack tells or substitute for animation and authored acting.
- The low-end laptop budget is a quality requirement: preserve the Compatibility renderer, profile dense scenes, and prefer authored shape/material detail over expensive screen effects or large active simulations.
- A scene is not visually complete from a successful import or geometry test. In-engine camera-scale review remains required before calling its art production-ready.

## Performance budgets (low preset)
- Compatibility renderer.
- Target 30 FPS on older integrated graphics; optional 60 FPS on stronger hardware.
- The user's Windows laptop is the primary performance acceptance device: AMD Ryzen 5 5500U, integrated Radeon Graphics, and 8 GB system RAM. Start with a **30 FPS at 1280×720 on Low** target, then measure frame pacing in representative dense scenes on that machine. Integrated graphics share system memory; do not treat the reported 496 MB dedicated allocation as the whole GPU-memory budget. Preserve story and route readability when reducing shadows, effects, foliage, actor density, texture size, or draw distance. Do not promise performance from the specs or art direction alone.
- Keep visible CPU particles below roughly 50 in the village.
- Keep local shadowless lights limited and short-range.
- Use static collision for buildings and simple capsules for characters.
- Avoid real-time global illumination, volumetric fog, screen-space reflections and heavy post-processing.

## Audio identity
- Ambient beds should be quiet and sparse, with distinct regional layers.
- Important story moments can use silence instead of music.
- Character voice performance should be natural, restrained and emotionally specific; avoid generic fantasy narration.
