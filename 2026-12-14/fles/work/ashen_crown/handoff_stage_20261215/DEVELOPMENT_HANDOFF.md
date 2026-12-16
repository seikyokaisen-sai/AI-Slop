# The Ashen Crown — Vision and Development Handoff

This document preserves the game's intended direction and records the actual state of the included build. Vision items below are goals, not claims that the current prototype already contains them.

## The vision

### Game and world

The Ashen Crown is an original dark-fantasy action RPG with the freedom, memorable characters, authored missions, and sense of place associated with Grand Theft Auto: San Andreas and Vice City. The comparison is about playability, world activity, readable models, character animation, cinematic introductions, and memorable content. It is not a request for realistic graphics or a copy of GTA's setting.

The world should be expansive and dense with purpose. The current design target is around 36 km² of playable land, with room to be a little larger. Distinct biomes should have their own towns, routes, wildlife, enemies, landmarks, interiors, music, and story arcs. Include open stretches where they serve travel, vistas, pacing, or atmosphere. New areas can be obscured and unlocked through story chapters when that supports the fiction. Towers, ruins, underground sites, homes, shops, and other structures should feel useful: story scenes, characters, discoveries, loot, or secrets should explain why they are there. Make necessary buildings enterable; make additional interiors worthwhile where feasible.

Keep the game practical on a low-end laptop. Favor a stylized early-2000s look, efficient meshes, reusable materials, level of detail, and streamed terrain or region details over realistic rendering and expensive effects. The visual bar is deliberately higher than the current blocky prototype. Avoid generic, toy-like or Roblox-like presentation.

### Story and characters

Build a long, coherent fantasy saga with an iconic opening, a clear beginning and ending, and chapter arcs that make the larger world matter. The central mystery should support interpretation and theories while still resolving into a comprehensible conclusion. Regional plots, side quests, villains, companions, and discoveries must connect to the world's history and the central conflict.

Quests should be multi-stage, character-driven, and memorable. Avoid filler fetch objectives. Choices should affect relationships, local outcomes, or what the player learns. Populate the story with distinctive, lovable, frightening, and morally complicated characters. Reuse ordinary NPC templates where useful, while giving main characters, villains, bosses, and side-story leads unique silhouettes, costumes, voices, and scenes.

Kael, the player character, is a slender young man with white hair. Important characters should have recognizable low-poly models, useful rigs, expressive animation, and clear silhouettes appropriate to a 2000s fantasy game. Bosses include both human and creature designs with distinct encounters and readable actions.

### Play and progression

Offer several classes or combat disciplines, skill trees, experience and leveling, and many weapons suited to different play styles. Add spells, armor, accessories, status effects, and set or item synergies where they support meaningful build choices. The desired content scale is hundreds of complementary items (roughly 500 as a planning ballpark), a broad bestiary (100+ enemy types and 20+ animals as aspirational targets), and a suitable number of story and optional bosses. These numbers are scope goals, not current counts.

Include achievements, unlockable skills, equipment, spells, mounts, secrets, and locations earned through quests, exploration, bosses, and milestones. Animals and enemies should behave appropriately to their habitats and have useful or lore-connected drops. Ground and flying mounts are possibilities when they make the world more interesting and remain controllable.

### Presentation, interface, and accessibility

Prioritize atmosphere: regional and scene-aware music, biome ambience, weather, footsteps, combat sounds, spell effects, environmental VFX, and natural, emotional voice performances. Cinematics need deliberate camera placement, blocking, scene timing, readable subtitles, and character animation.

Use a consistent, legible UI identity across the title screen, loading screen, HUD, inventory, journal, map, menus, settings, and help. Use typography with distinct display, body, and inscription roles. Settings should include camera and input calibration, display options, audio levels, subtitle controls, and accessibility choices. Teach mechanics when they first become relevant, then preserve lessons in a Help / Field Manual that players can revisit.

## Current project status

The downloadable archive is a **work-in-progress Godot project**, not a finished commercial-scale game. It is approximately 28 MiB before compression. It does not yet meet the requested 500 MiB–2 GiB content target, GTA-era art benchmark, target map size, or full content counts.

The current project has a playable prototype with a title and pause menu, settings, an opening scene, early story and side-story content, several regional areas, generated music and sound assets, inventory and progression systems, spells, weapons and armor catalogs, achievements, interiors, environmental detail, character rigs made from procedural low-poly parts, and a regional terrain mesh. Many systems need verification, content expansion, balance, and presentation work.

Recent changes in this snapshot:

- Replaced the ineffective implicit terrain collision with a grid-aligned `HeightMapShape3D`. A temporary Godot physics probe confirmed landings at four sampled elevations and a hit against a building wall collider. This was a small sample, not a complete collision audit.
- Added terrain vertex colors for biome and high-ground distinction.
- Added display, body, and inscription font styles to UI elements.
- Added a Help / Field Manual screen linked from title and pause menus. Its text is an initial guide and has not had an interactive usability pass.
- The planned contextual lessons that appear as story mechanics are introduced are **not yet wired in**. This is the next tutorial task.

Important current gaps:

- The current island is about 0.4 km², far below the 36 km² target. Expansion needs an authored regional layout and terrain/detail streaming plan before content is multiplied.
- Most characters, creatures, and props remain procedural primitive-mesh constructions. Their rigid-segment rigs and basic cycles are prototypes, not polished deforming character models or GTA: San Andreas / Vice City quality animation.
- The world is a prototype and needs an interactive pass for collision, movement, NPC behavior, interiors, quests, and save/load compatibility.
- Story content exists but is not yet a full-length, fully tested campaign. New regions and quests should be planned around a consistent canon and ending.
- Audio assets include generated music and effects; the voice prototypes use a local synthetic voice and do not yet provide a natural, varied cast performance.
- The recent Help interface and typography have only passed a headless startup check; their visual layout and usability have not been reviewed in an interactive play session.

## Recommended next work

1. **Finish onboarding.** Add short, non-blocking lessons at the opening, first combat, first spell, first level-up, and first mount. Save which lessons the player has seen. Add the Help screen as the permanent replayable field manual. Do not turn it into a global tutorial setting.
2. **Playtest the critical path.** Start a new game and test movement, E interactions, the opening, the first quest, combat, spells, journal, saving/loading, and the new Help screen. Fix blockers before adding large amounts of content.
3. **Replace placeholder character art.** Establish a target low-poly style and make a proper Kael model first, then unique story characters and reusable NPC families. Add authored locomotion, attack, hit, death, talk, and boss animations. Keep asset cost low.
4. **Design the expanded map before scaling content.** Break the 36 km² goal into authored, connected regions with travel times, elevation, settlements, landmarks, routes, interior sites, biome tags, and story unlocks. Implement chunked terrain and distance-based detail, then test laptop performance.
5. **Write and lock the story canon.** Map chapter beats, character motivations, chronology, revelations, regional arcs, and endings before adding new quest lines. Make each quest alter a relationship, reveal evidence, change a place, or unlock a meaningful reward.
6. **Develop a content pipeline.** Define reusable schemas for items, enemy families, animal behavior, boss phases, audio cues, quest rewards, and achievements. Add content in deliberate batches and track implemented counts separately from target counts.
7. **Build the audio and cinematic pass.** Assign themes to regions and story states; add transitions, ambience layers, combat intensity, emotional recorded dialogue, and authored camera sequences. Treat synthetic voice tracks as prototypes.
8. **Run a complete regression pass.** Test low-end settings, all terrain edges, building and interior collisions, mounts, combat, save/load, old saves, quest progression, achievements, and ending states. Recheck the complete interactive game, not just startup.

## Run the included project

1. Extract the archive.
2. Open the `project` folder in Godot 4.8 through Project Manager and import `project.godot`, or double-click `The_Ashen_Crown_Playtest.bat` from the extracted archive.
3. Choose **Begin the Chronicle** for a new game. Use **Help / Field Manual** from the title or pause menu for controls and system explanations.

The launcher expects Godot 4.8 at `%USERPROFILE%\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64.exe`. If it is elsewhere, open the project from Godot Project Manager instead.

## Validation record

- Godot 4.8 headless startup completed with exit code 0 and no script errors on 2026-12-15.
- A temporary physics probe sampled four separated terrain elevations and a village wall collider successfully. The probe was removed from the packaged project afterward.
- No complete interactive playthrough was performed for this handoff. Review all listed systems in the actual playtest before treating them as production-ready.
