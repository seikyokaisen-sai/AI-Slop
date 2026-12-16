# Spell and combat feedback pass — v140

## Changes

- Casting any learned Aether art now creates a brief floor sigil beneath Kael. The authored mask is tinted by spell family: cool blue for tide/winter arts, ember for Rootsnare/Cinderwake, stone-brass for Stonewake, and warm witness-gold for restorative arts. It expands and fades in 0.42 seconds.
- Hit and stagger reactions now create a broken-crown shard flash at the target's upper body. Five shards are instanced in one `MultiMeshInstance3D` draw. Ordinary strikes use pale cold/aged brass; bosses use restrained ember red. It grows and fades in 0.34 seconds.
- Both effects are geometric/lightweight and self-cleaning. No per-particle CPU simulation, large texture, full-screen post effect, or real-time shadow caster is added.

## Asset provenance

- Selected mask: `world_assets/vfx/kenney_particle_pack/magic_01.png` (512×512, 81,687 bytes).
- Source: [Kenney Particle Pack](https://kenney.nl/assets/particle-pack), 80×2D VFX textures; official source page identifies CC0. The pack's original `License.txt` is preserved beside the copied mask.
- The rest of the pack remains in the development staging directory. Only the single `magic_01` mask is imported into runtime content. The shard burst is created from a primitive BoxMesh rather than a generic impact sprite.

## Verification and limits

- A focused Godot 4.8 headless harness instantiated the real main scene, verified one five-shard 3D MultiMesh, confirmed the cast material loaded the selected mask, and confirmed both effect nodes self-cleaned after their short animation. The first harness pass caught a default 2D transform format; the code now explicitly sets `MultiMesh.TRANSFORM_3D`.
- This is a script/resource lifecycle check, not an in-game art review. Review silhouette, ground alignment on slopes/interiors, color contrast over snow/ash/grass, and clarity at the normal camera distance before calling it final.
