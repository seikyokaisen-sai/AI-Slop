# Tavin route-runner model — v132

## Asset

- Model: `characters/tavin_route_runner.glb`
- Generator: `tools/make_tavin_model_v132.py`
- Purpose: first authored 3D model for Tavin, Mira's younger brother and a future regional-story character.
- Story reference: `data/mira_brother_arc_tavin_v130.md` and `data/story_bible.md`.

## Visual and rig brief

Tavin is a 17-year-old wiry route-runner, shorter than Mira and not a smaller copy of Kael. His design uses an uneven self-cut fringe, ink-marked fingers, a repaired cross-body dispatch case, and route cord with paired knots plus one unpaired knot. The generator includes a named articulated skeleton and authored `idle`, `walk`, and `run` clips. The model is a lightweight stylized prototype; face readability, material quality, normal-camera scale, gestures, and animation transitions still require review.

## Narrative placement

Tavin does **not** appear as a captive or a visible NPC in the opening. The canon says he left Valdris by choice three nights before the bell calls him. This asset is prepared for the later *Road That Wouldn't Keep Him* quest chain. That chain is currently narrative design, not a playable quest. Do not put Tavin into the starter scene until an earned encounter has been implemented without contradicting his voluntary disappearance.

## Validation and status

Godot 4.8 imported the GLB as a scene; runtime QA confirmed its `AnimationPlayer` exposes `idle`, `walk`, and `run`. This confirms rig/clip availability only. There is no current world spawn or dialogue hookup. A later story implementation should add a first playable mission, integrate Tavin at the correct chapter gate, and capture a normal gameplay camera review before calling the model production-ready.
