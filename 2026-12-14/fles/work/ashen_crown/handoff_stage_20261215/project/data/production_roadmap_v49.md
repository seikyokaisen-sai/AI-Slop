# Production roadmap — v49 onward

## v49: Living world and story foundations (this archive)
- Persistent authored side story: The Last Watch.
- Contextual dialogue, saved conversation counts, schedule anchors, Blackpine music, and footsteps.
- Existing story bible and regional systems retained.

## v50: Town life and social simulation
- Add a resident roster per settlement with named daily schedules: home, work, meal, worship, leisure, sleep, and emergency shelter.
- Use NavigationRegion3D/NavMesh for authored town routes, with local steering and collision avoidance; retain throttled utility decisions for low-end hardware.
- Add dialogue topics, player response choices, relationship/faction reputation consequences, rumor propagation, crime witnesses, guard investigation, surrender, and arrest/escape loops.
- Add usable inn beds, meals, blacksmith services, merchants with stock and prices, tavern games, jobs, and household interiors.
- Persist each NPC's home, routine phase, disposition, known facts, and important quest state.

## v51: Campaign and cinematic language
- Convert the 25-mission story bible into playable missions with explicit objective states, non-combat alternatives, companion scenes, branching outcomes, and regional aftermath.
- Add a reusable cutscene director: camera rails, shot timing, character blocking, subtitles, animation cues, music stingers, and skip handling.
- Add dialogue presentation with speaker portraits, response choices, quest journal, codex, and subtitle accessibility settings.
- Commission/author original voice performances only after dialogue is locked; keep every line fully subtitled.

## v52: World art and traversal
- Replace remaining primitive-only hero assets with low-poly authored meshes, UV textures, consistent material atlases, proper Skeleton3D rigs, AnimationLibrary clips, and retargetable locomotion/combat sets.
- Build modular architecture kits per region, hand-authored landmarks, interior kits, roads, bridges, caves, and dungeon pieces.
- Improve terrain composition with authored heightmap/mesh regions, drainage basins, ridgelines, passes, river crossings, cliff walls, and road grades; verify roads physically meet bridges and entrances.
- Add streaming world cells and level-of-detail tiers before expanding map size.

## v53+: Combat, magic, sound, and world events
- Add weapon-specific move sets, hit reactions, stagger, poise, blocks/parries, enemy archetypes, spell synergies, telegraphs, and boss phases.
- Add spell VFX built from layered meshes/particles/shaders with distinct cast, travel, impact, status, and environmental response stages.
- Add biome-specific ambience, weather layers, surface-specific footsteps, creature calls, interior reverbs, positional sound, and adaptive score layers.
- Add seasonal/regional events, patrol encounters, caravans, hunts, faction clashes, rescue events, and consequences that persist in the world.

## Quality gates
- Every quest objective must be completable, save/load safe, and recoverable after interruption.
- Every NPC must have a unique identity, role, schedule, dialogue set, and a readable reaction to threat or major world changes.
- Every interactable must provide feedback and a state change, information, service, or deliberate narrative payoff.
- Every road, bridge, stair, doorway, and terrain transition must be traversable without collision traps.
- Every audio cue must have a clear mix priority and volume setting; all music and ambience must support seamless transitions.
- Performance budgets must be measured on the intended low-end target before raising NPC, shadow, particle, or world-cell counts.
