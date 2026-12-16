# Production Roadmap — v78

## v78 — Combat event animation integration (implemented; engine QA pending)
- Hostile/guardian attack wind-ups and boss heavy attacks.
- Enemy hit/stagger reactions and boss phase response.
- Per-actor action locks to protect one-shot clips from locomotion overrides.
- Defeat state, collision/AI shutdown, death animation, then loot/campaign notification.

## v79 — Living NPC animation
- Wire talk gestures to dialogue start/stop.
- Add occupation loops (work, gather, smith, pray), sit/stand, greet, fear, flee, injured idle and sleep.
- Drive animation selection from daily schedule and occupation props without fighting locomotion.

## v80 — Creature-specific motion
- Add quadruped, flying, swimming, burrowing and crawling animation profiles.
- Add boss-specific attack telegraphs, area attacks, stagger resistance and phase transitions.
- Keep non-humanoid creatures out of the humanoid rig path.

## v81 — Production QA and regression
- Godot 4.3 parser/import/runtime verification.
- Animation track path audit for every shared rig clip.
- Combat, boss-state, death/loot, save/load and quest regression.
- Performance profiling, spawn budgets and cleanup checks.

## v82 — World and content production pass
- Expand authored biome landmarks, walk-in interiors, dungeon rooms and traversal routes.
- Expand the bestiary toward 50+ distinct enemies with role-specific silhouettes, behaviors and drops.
- Tie regional bosses, dungeon discoveries and companion arcs into the central campaign.
