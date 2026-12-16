# v132 — Blackpine's upper watch

## Playable route

- The Blackpine signal beacon now has a hand-authored ladder route. Stand at its foot and use the existing **E** interaction to climb to the collision-backed lookout deck. From the upper landing, **E** on the ladder anchor descends to the same lower landing. This is a designed landmark route; ordinary walls are not climbable.
- Kael plays the integrated GLB `climb` animation while moving along the route. The existing procedural arm-and-leg pose remains as a fallback.
- The climb lesson appears on first use. The Help / Field Manual also includes a **Ladders & High Routes** page, and the tutorial can be dismissed with F1 and revisited through Help.

## Story hook

- The upper splice is part of **The Last Watch**. If the quest is active, examining its cut and caught Crown sealing ribbon records `blackpine_rope_examined`, one of the existing three evidence beats. It does not add a fourth requirement. It awards 60 exploration XP, a Chronicle entry, and the **The Watch Above** achievement.
- Before the quest begins, the clue points Kael toward Brother Cael. After the evidence is recorded, the splice can be revisited for its established summary.

## Saving and recovery

- A save made during the short route tween resumes at the route's safe lower landing. A completed high-landing save reloads at the actual authored platform coordinate, including after Blackpine's frontier spacing offset.
- The route calls the existing below-world recovery if a fall crosses terrain. Recovery snaps Kael to solid terrain and applies the existing one-second cooldown.

## Focused validation

- Godot 4.8 editor import: `Godot_v4.8-stable_win64_console.exe --headless --editor --path . --quit` (exit 0; one stale temporary-WAV import warning came from a separate validation artifact already removed from disk).
- Headless focused runtime check: `Godot_v4.8-stable_win64_console.exe --headless --path . --script res://tools/qa_climb_route_tmp.gd` (all checks passed). It exercised route anchors, Kael's clip, upper deck collision, ascent/descent, the unchanged 3/3 evidence threshold, XP/achievement, top and mid-route save/load, and below-world recovery. The temporary QA script is removed from the deliverable after validation.

## Limits

- Traversal is an authored short tween along a ladder, not free-form climbing, vaulting, ledge-grabbing, or a general parkour system. Only explicitly marked route anchors are supported.
- The traversal tween is intentionally collision-guided by its authored endpoints; it does not simulate hand contact with each rung. The upper deck and rails are collidable, but the visible ladder rungs are art-only.
- The route uses the project's current global movement and saving conventions. A full controller/camera and fresh-save playthrough remains part of the wider production pass.
