# Production Roadmap — v77

## v77 — Scenario animation foundation
- Shared one-shot clips for hit, stagger, attack, heavy attack, block, dodge, cast, interact, death, talk, work and celebrate.
- Actor animation dispatch helper for player/NPC/hostile/boss rigs.
- Preserve existing idle/walk/run loops and procedural movement.

## v78 — Combat event integration
- Wire enemy hit, stagger, death, attack wind-up, attack recovery and boss phase animations to actual combat events.
- Add interrupt priorities, animation locks, recovery windows and safe fallback if a rig lacks a clip.
- Ensure death is one-shot and cannot be overwritten by idle/walk.

## v79 — Living NPC animation
- Talk gestures, work loops, sit/stand, greet, fear, flee, injured idle, sleep and interact animations.
- Tie clips to daily schedule and occupation props.

## v80 — Creature-specific motion
- Quadruped locomotion, flying, swimming, burrowing, crawling and large boss attacks.
- Separate animation profiles rather than forcing every creature into the humanoid rig.

## v81 — Production QA
- Godot 4.3 parser/import/runtime verification, animation track path audit, save/load, combat regression, boss state regression and performance profiling.
