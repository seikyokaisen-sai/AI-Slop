# The Ashen Crown — v19: The Living Village

## Narrative and world content
- Added three named villagers: Sister Elowen, Bram, and Nessa, each with context-sensitive dialogue.
- Added lightweight villager routines. NPCs periodically choose small destinations and drift between home/work locations; no navigation mesh or per-frame pathfinding is used.
- Added the Noticeboard side story, **The Uncounted**, with three memory fragments placed around Valdris and a reward from Elowen.
- Added the Ashen Memorial and Wayfarer Shrine, each with a one-time persistent interaction.
- Added the Old Bell / Cellar Hatch secret chain. Ring the bell during the dusk window, then return to the sealed hatch to uncover the Veyron reliquary.
- Added reactive dialogue for Tomas, Bram, Nessa, Mira, and the Hollowborn.

## Persistence and compatibility
- Bumped save data to version 6 while retaining loading of older v5 saves.
- Persisted side-quest state, memory-fragment count, discovered secrets, and one-time world interactions.
- World pickups are rebuilt from saved collection state.

## Low-end performance
- NPC routines run on the existing throttled AI tick and use direct low-speed movement, not NavigationServer pathfinding.
- New world props use primitive meshes and simple collision shapes. No new shaders, dynamic shadows, or particle systems were introduced.

## Validation
- Archive structure and source edits were checked. Godot is not installed in the build environment, so editor import and runtime playtesting remain required.
