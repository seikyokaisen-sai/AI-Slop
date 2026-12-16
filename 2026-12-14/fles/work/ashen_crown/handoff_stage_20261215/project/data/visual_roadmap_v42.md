# Production Roadmap — v43 and beyond

## What v42 and v43 actually change
The v42 source pass improves scene dressing, regional wayfinding, character costume silhouettes, and the compatibility-renderer color grade. v43 adds a first playable spellblade layer with three Aether attunements, distinct costs/cooldowns, frost slow, healing, HUD selection, and save persistence. Both passes retain the existing node/script architecture and avoid external asset dependencies.

## Target: early open-world console-era readability
The requested GTA: San Andreas comparison is treated as a target for visual clarity, world density, animation responsiveness, and authored mission spaces—not a claim of equivalent asset volume or fidelity. The practical target is a coherent stylized 3D RPG that runs on modest hardware.

## v44–v46 highest-value production work
1. **Animation production (v44). Replace the player and horse rigs.** Create a humanoid skeleton with retargetable walk, run, sprint, stop, turn-in-place, jump, land, dodge, sword combo, hit-react, death, mount, dismount and mounted locomotion clips. Horse needs walk/trot/canter/gallop cycles, turning, braking, hoof contact and rider alignment. Use AnimationTree blend spaces and root-motion only where tested.
2. **Architecture production (v45). Build a modular architecture kit.** Author wall, corner, doorway, window, beam, roof, chimney, stairs, foundation and interior prop modules. Make 3–4 building families per region, with unique silhouettes and material palettes.
3. **Material production (v45). Create a material atlas.** Use consistent texel density, 512px tiling albedo/normal/roughness maps, trim sheets, vertex color variation, and decals for dirt, damp, soot, moss and repairs. Hero props can use 1K textures.
4. **World production (v46). Upgrade terrain and vegetation.** Use terrain chunks with distance-based LOD, biome-specific ground blends, tree billboards at distance, rock clusters, grass cards near paths, and hand-authored skyline silhouettes.
5. **World production (v46). Author interiors.** Replace repeated box rooms with bespoke layouts: inn common room, archive stacks, working smithy, granary, barracks, tavern and story dungeons. Each needs lighting, clutter, readable navigation and a reason to enter.
6. **Combat production (v44). Improve camera and combat feel, then add enemy reactions and readable spell counterplay.** Add camera collision, shoulder offset, lock-on, hit-stop, attack recovery, enemy telegraphs, stagger, guard-break, and readable enemy silhouettes.
7. **Optimization production (v46). Add world streaming.** Split the island into cells with visibility ranges and asynchronous scene/resource loading. Keep quest-critical NPCs and save-state objects persistent across cell transitions.
8. **Every milestone. Use a real QA gate.** Test Godot 4.3+ import, parse, startup, collision, save/load migration, every quest branch, mount/dismount, 30-FPS low preset and long-distance traversal.

## Art quality gate
A region is not complete until its skyline, road approach, landmark, settlement center, interiors, ambient sound, NPC schedule, and quest aftermath are visually distinct. Do not inflate polygon counts before silhouettes, lighting, materials, animation and composition are working.

## Magic roadmap after v43
- Add an authored tutorial encounter that teaches the three current attunements through play, not a menu dump.
- Add unlockable techniques only when a story character, memory site, or regional quest gives them narrative meaning.
- Add enemy counterplay and readable telegraphs before adding more spell types.
- Later evaluate fire/ice/lightning/life/shadow disciplines, but do not treat all five as implemented.
