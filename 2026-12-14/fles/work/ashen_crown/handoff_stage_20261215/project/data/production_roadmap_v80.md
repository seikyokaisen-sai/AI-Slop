# The Ashen Crown — Production Roadmap v80

## v80 — Playability, world collision and interface stabilization

### Implemented in source
- Added a broad, invisible physics safety floor beneath the island to catch the player if a terrain collision triangle is absent or fails to cook.
- Added a dedicated Valdris starting apron with its own collision and matching earth-path surface.
- Raised the initial player spawn slightly above the start surface so the first physics frame can settle cleanly.
- Added a recovery watchdog that returns the player to the starting apron if they fall below the playable world.
- Reduced the oversized left HUD footprint and typography.
- Replaced the detached top-right location and compass labels with one compact, styled location plate.
- Kept the existing save, quest, combat, inventory and world systems intact.

### Still requires Godot runtime verification
- Verify the terrain trimesh cooks and walkable ground is continuous across all eight regions.
- Verify WASD movement, jumping, sprinting, mouse-look and camera collision in a real play session.
- Verify starting apron/terrain visual overlap and collision transitions.
- Verify UI at 1280x720, 1920x1080, ultrawide and UI scaling settings.
- Run parser/import, save/load, quest, combat and performance regression tests.

## v81 — Creature-specific rigs and AI
- Introduce separate quadruped, avian, aquatic, crawler and burrower rig profiles; do not force these through the humanoid rig.
- Add idle, locomotion, turn, alert, attack, hit, stagger, death and interaction states per creature family.
- Add prey/predator, territorial, pack and flee behaviours.
- Add boss telegraphs, distinct attacks, phase transitions and arena rules.

## v82 — Character and creature visual rebuild
- Replace repeated box-heavy silhouettes with coherent low-poly authored meshes and material sets.
- Improve Kael's face, hair silhouette, coat/scarf layers, armor shapes, hand/weapon alignment and proportions.
- Give NPCs occupation, faction, region and social-class visual variation.
- Give each creature family distinct silhouettes, scale, materials, animation proportions and loot identity.
- Add LODs and shared material atlases for performance.

## v83 — World and map reconstruction
- Audit terrain mesh, collision and navigation across the whole island.
- Rework terrain into readable landforms with traversable slopes, ridges, valleys, shorelines and landmark silhouettes.
- Improve biome boundaries, ground materials, foliage density, rocks, roads, bridges and water edges.
- Ensure every settlement and dungeon has a coherent route, entrance, exit and discoverable landmarks.
- Expand walk-in interiors with functional doors, furniture interaction points, lighting and navigation.

## v84 — Settlements and living world
- Complete resident schedules, jobs, routines, home/bed assignments and reactions to weather and danger.
- Add merchants, crafting stations, guards, faction patrols, ambient conversations and local events.
- Add regional economy, supplies, reputation and consequences for settlement quests.

## v85 — RPG systems and campaign
- Complete skill trees, weapon classes, armor sets, magic schools, crafting, gathering and loot balance.
- Expand companions, faction storylines, regional quest arcs and consequential choices.
- Connect all seven regional guardians, Echo Shrines and dungeons to the central Ashen Crown mystery.
- Implement the campaign antagonist, final act and multiple endings.

## v86 — Content completion
- Expand toward 50+ genuinely distinct hostile types with unique silhouettes, behaviour, attacks, drops and regional placement.
- Complete wildlife and non-hostile ecosystem populations.
- Complete all eight regions, seven dungeons, optional encounters, interiors and major landmarks.

## v87 — Production polish and release candidate
- Final UI/UX pass, accessibility, controller support and input remapping.
- Audio mix, regional music, weather, ambient sound and combat feedback.
- Full playthrough QA, save compatibility, bug triage, profiling and optimization.
- Package release candidate only after engine-level verification and a complete campaign playtest.

## Visual direction
A cohesive early-2000s third-person fantasy RPG: readable low-poly forms, hand-authored texture character, restrained post-processing, warm/cold regional palettes, distance fog, atmospheric lighting and strong silhouettes. Promotional concept art is a target for composition and mood, not proof that equivalent in-game assets already exist.
