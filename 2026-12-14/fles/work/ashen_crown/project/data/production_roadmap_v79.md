# Production Roadmap — v79

## v79 — Living NPC animation (implemented; engine QA pending)
- Added persistent ambient animation clips for sleep, greet, fear, prayer, gathering, smithing, sitting and injured idle.
- Schedule states now select occupation-appropriate work loops while retaining walk/run locomotion when travelling.
- Residents play talk gestures when their dialogue interaction begins.
- Fear state uses a looping defensive pose while fleeing from nearby hostiles.
- Existing action-animation locks remain authoritative, so dialogue/combat one-shots are not overwritten by routine animation selection.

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
