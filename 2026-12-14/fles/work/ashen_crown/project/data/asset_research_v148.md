# Asset and Design Research — v148

**Purpose:** Shortlist only. No external files were downloaded or added in this pass. A free pack is not automatically suitable for this game's identity or cleared for release.

## Source-checked candidates

| Source | Verified rights | Fit decision |
|---|---|---|
| [RPicster's Godot particle/VFX textures](https://github.com/RPicster/Godot-particle-and-vfx-textures) | Repository `LICENSE` is CC0 1.0; its README says the whole project is CC0 and attribution is optional. The author describes particle/light/lens-flare textures at 1024, 256, and 64 px. | Strong candidate for a small number of original spell/impact masks after camera-scale and low-end profiling. Do not copy the demo project wholesale or use its assets as a substitute for authored effects. |
| [KayKit Adventurers Character Pack 1.0](https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0) | The repository's `LICENSE.txt` identifies CC0 1.0, allows commercial use, and makes credit optional. | Rights are clear, but the pack's clean, cute proportions are not a fit for named Ashen Crown characters. Do not integrate without a deliberate style transformation; it is not a shortcut to final cast art. |
| [Kenney Retro Fantasy Kit 2.0](https://kenney.nl/assets/retro-fantasy-kit) | The project's isolated review files and preserved `License.txt` record CC0 1.0. See `asset_license_register_v140.md`. | Keep as a limited secondary-prop source. Its stock modular facades must not define the game's towns. |
| [Kenney Castle Kit 2.0](https://kenney.nl/assets/castle-kit) and [Nature Kit 2.1](https://kenney.nl/assets/nature-kit) | The project's isolated review files preserve the packs' CC0 notices. See `asset_license_register_v140.md`. | Existing trials judged stock castle pieces too toy-like for hero structures and foliage too angular at close range. No gameplay integration approved. |

## Existing source pipeline

- **Architecture and props:** build distinctive hero buildings, named landmarks, weapons, and story objects as original meshes. Use only a few licensed secondary props, recolored and composed into the region.
- **Materials and foliage:** Poly Haven and ambientCG are identified in the existing v142 shortlist as CC0 sources. Use small, filtered selections as studies or painted/reworked material bases, not raw photoreal scans across a stylized world.
- **Sound:** the existing v142 shortlist records the Sonniss GDC bundle as a commercial-use source under its bundle license, and Kenney RPG Audio as CC0. Keep the exact bundle/version license and audition any selected recording in its scene.
- **VFX:** prefer authored Godot particle scenes and low-resolution masks. Keep an effect's cast, travel, impact, and recovery readable at the normal camera distance.
- **Design references:** learn from broad craft principles such as strong silhouettes, district readability, memorable themes, and world reactivity. Do not copy another game's characters, story, maps, music, animation, or proprietary assets.

## Research limitations and release gate

GitHub source files were reachable for the two repository checks above. Direct asset websites did not resolve from this session, so their current terms were not independently revalidated here; rely on the already preserved local license files and re-check official terms when acquiring anything new. Search results and aggregators are discovery aids, not proof of rights.

Before any asset enters the runtime project, record its exact creator, source URL, version, license file, acquisition date, attribution, modifications, target scene, and file size. Then review it at gameplay camera scale, test collision/rig/import behavior, and profile it on the target low-end device. Reject assets whose stock style weakens the game's authored early-2000s identity.
