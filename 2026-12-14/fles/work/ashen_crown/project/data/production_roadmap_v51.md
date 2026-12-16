# Production roadmap — v51 onward

## v51: Campaign continuation (this archive)
- Turned the existing Buried Chime discovery into a playable post-Chapter-I mission, **A Bell Without a Hand**.
- Added a character-led start, dusk timing, cellar reveal, heirloom recovery, mission HUD/navigation, and save/load continuity.
- Persisted stamina and migrated older saves safely.

## v52: Town life and social simulation
- Add a named resident roster per settlement with home, work, meal, worship, leisure, sleep, and emergency-shelter schedule anchors.
- Use NavigationRegion3D/NavMesh for authored town routes, local steering, and collision avoidance; throttle distant decisions for low-end hardware.
- Add dialogue response choices, relationship/faction consequences, rumor propagation, crime witnesses, guard investigation, surrender, arrest, and escape loops.
- Add usable inn beds, meals, blacksmith services, merchant stock/prices, tavern games, jobs, and household interiors.
- Persist resident home, routine phase, disposition, known facts, and important quest state.

## v53: Campaign and cinematic language
- Convert the remaining story bible missions into playable objective graphs with non-combat alternatives, companion scenes, branching outcomes, and regional aftermath.
- Add a reusable cutscene director: camera rails, shot timing, actor blocking, subtitles, animation cues, music stingers, and skip handling.
- Add dialogue presentation with speaker portraits, response choices, quest journal, codex, and subtitle accessibility settings.
- Commission/author original voice performances only after dialogue is locked; keep every line fully subtitled.

## v54: World art and traversal
- Replace remaining primitive-only hero assets with authored low-poly meshes, UV textures, consistent material atlases, Skeleton3D rigs, AnimationLibrary clips, and retargetable locomotion/combat sets.
- Build modular architecture kits per region, hand-authored landmarks, interior kits, roads, bridges, caves, and dungeon pieces.
- Improve terrain composition with authored heightmap/mesh regions, drainage basins, ridgelines, passes, river crossings, cliff walls, and road grades.
- Add streaming world cells and level-of-detail tiers before expanding map size.

## v55+: Combat, magic, sound, and world events
- Add weapon-specific move sets, hit reactions, stagger, poise, blocks/parries, enemy archetypes, spell synergies, telegraphs, and boss phases.
- Add staged spell VFX: cast, travel, impact, status, and environmental response.
- Add biome-specific ambience, weather layers, surface-specific footsteps, creature calls, interior reverbs, positional sound, and adaptive score layers.
- Add seasonal/regional events, patrol encounters, caravans, hunts, faction clashes, rescue events, and persistent consequences.

## Quality gates
- Every quest objective must be completable, save/load safe, and recoverable after interruption.
- Every named NPC needs an identity, role, schedule, dialogue set, readable threat response, and post-quest reaction.
- Every interactable must provide feedback and a state change, information, service, or deliberate narrative payoff.
- Every road, bridge, stair, doorway, and terrain transition must be traversable without collision traps.
- Measure performance on the intended low-end target before increasing NPC, shadow, particle, or world-cell counts.
- Do not claim runtime validation unless the project has actually been imported and played in Godot.
