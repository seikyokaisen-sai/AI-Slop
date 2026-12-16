# Production Roadmap — v75

## Current milestone: v75 Living World
Eight regional micro-locations extend the authored world beyond settlement centers. The new sites use inspect interactions as narrative breadcrumbs and add four wildlife actors.

## Next milestones
- **v76 — Creature ecology:** expand the bestiary toward 50+ genuinely distinct enemy archetypes; add passive wildlife, predators, territorial behavior, spawn regions, drops and encounter budgets. Avoid cosmetic recolors as separate entries.
- **v77 — Settlement production:** expand Valdris and frontier towns with district identity, resident schedules, shops, service interiors, upper floors, roofs/occlusion and interior navigation tests.
- **v78 — Items and economy:** weapon/armor silhouettes, regional materials, crafting loops, relics, consumables, readable inventory icons and balanced loot tables.
- **v79 — Combat and campaign:** unique telegraphs and movement profiles, guardian story dependencies, Prince Vaelor encounter phases and campaign consequences.
- **v80 — Character/creature art pipeline:** imported low-poly skinned GLB assets, retargeting, creature rigs and bespoke animation while preserving modular background rigs.
- **v81 — Production candidate:** Godot 4.3 import/parser/runtime regression, save/load, traversal, interiors, combat, all regions, performance and visual/audio polish.

## Quality gates
1. Every new POI must be reachable, readable at the intended camera distance and not block primary routes.
2. Every interior must have a clear entrance/exit, collision-safe furniture and a tested roof/camera strategy.
3. Every enemy entry must differ in at least two meaningful dimensions: silhouette, locomotion, attack pattern, range, defense, habitat or encounter role.
4. Keep the early-2000s low-poly look, controlled fog, elevation and region-specific material language coherent.
5. Do not mark a milestone production-ready until Godot 4.3 import and gameplay checks have actually run.
