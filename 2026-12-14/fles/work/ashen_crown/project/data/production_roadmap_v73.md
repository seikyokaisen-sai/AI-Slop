# Production roadmap — v73 onward

## v73 — Regional environment production (implemented; engine validation pending)
- [x] Add distinct regional prop kits across the island without changing save state.
- [x] Preserve the PS2-era low-poly material language and traversal sightlines.
- [ ] Inspect placement, collisions, terrain fit and frame time in Godot 4.3.

## v74 — Walkable architecture and settlement life
- [ ] Replace selected sealed house shells with true walk-in interiors: entrance gaps, collision-safe walls, floors, stairs/upper floors where appropriate, furnishings, lighting and exit paths.
- [ ] Give Valdris, Greyfen, Cinderwatch, Westreach, Sunmere, High Crown and Southwatch distinct street plans and landmark silhouettes.
- [ ] Add ambient work loops and resident routines at farms, docks, forges, markets, shrines and inns.
- [ ] Keep interiors hand-authored and compact; not every background building needs to be enterable.

## v75 — Wildlife and 50+ enemy bestiary
- [ ] Build at least 50 distinct hostile archetypes across common, elite, dungeon, regional, aquatic, nocturnal and boss families.
- [ ] Differentiate each archetype through silhouette, material treatment, attack pattern, movement, audio cue, habitat and loot; avoid recolor-only variants.
- [ ] Add regional wildlife with passive, skittish, territorial and predator behaviors, including ambient movement and simple flee/return logic.
- [ ] Add spawn budgets, encounter composition rules and distance-based activation to protect performance.

## v76 — Items, crafting and world assets
- [ ] Expand weapons, armor, tools, consumables, relics, quest objects, readable books and environmental pickups.
- [ ] Give important items authored meshes, icons, descriptions, rarity, sound and consistent inventory/equipment behavior.
- [ ] Add region-specific resources and dungeon rewards tied to story and progression.

## v77 — Combat, magic and campaign antagonist
- [ ] Add enemy-specific telegraphs, combo logic, resistances and counterplay.
- [ ] Integrate the seven regional guardians and Prince Vaelor into the campaign's story dependencies and multi-phase encounters.
- [ ] Expand Aether magic with readable effects, costs, upgrades and environmental interactions.

## v78 — Character and production art pipeline
- [ ] Produce/import low-poly skinned GLB hero, guardian and major NPC models with mapped skeletons and retargeted animation.
- [ ] Preserve modular rigs for background residents where appropriate.
- [ ] Add facial/upper-body acting for story scenes, plus coherent creature rigs and locomotion sets.

## v79 — Production candidate and regression
- [ ] Validate import and parser in Godot 4.3.
- [ ] Test the complete playable route, all regions, interiors, combat, dungeons, bosses, quests and save/load.
- [ ] Profile dense settlements, wildlife and enemy encounters across all eight biomes.
- [ ] Complete audio, UI, texture, lighting, accessibility and packaging review.

## Art and quality rules
- The protagonist Kael is a youthful, slender, white-haired man with an uncovered head and face; no hood or helmet.
- Maintain a coherent early-2000s / PS2-era dark-fantasy look: readable silhouettes, restrained texture resolution, atmospheric fog, strong lighting and dense authored spaces rather than photorealism.
- Every new feature must fit the story, biome and gameplay loop.
- Never call a feature complete until it has been inspected and tested in Godot.
