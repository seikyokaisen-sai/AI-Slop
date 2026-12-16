# Ground recovery correction — v141 work pass

## Finding

`_recover_if_below_world()` in `scripts/player.gd` samples the outdoor terrain height. The project already has seven regional boss chambers authored below that terrain and `world.gd` exposes `_player_is_in_authored_sublevel()` to identify those spaces. The player-side recovery guard skipped interiors and the finale, but not the other boss chambers. If the player fell more than one meter below the outdoor heightfield while in one of those chambers, the fallback could move them to the outdoor terrain and interrupt the encounter.

A second gap was that the dodge branch returned immediately after `move_and_slide()`, bypassing the existing recovery helper. A missed collider during a dodge could therefore avoid the player-side fallback for that frame.

## Change

- Player recovery now defers to the world's authored-sublevel predicate before comparing the player with outdoor terrain.
- The dodge branch runs the same recovery helper after its movement step, before returning.
- Existing outdoor terrain sampling, off-island return to the authored Valdris spawn, velocity clear, cooldown, and player-facing message behavior are unchanged.

## Focused checks

`work/qa_ground_recovery.gd` passed six cases in Godot 4.8: a below-surface sublevel position stays put; an outdoor fall snaps to sampled terrain; interior and finale guards remain; an off-island fall returns to Valdris; recovery clears velocity; and HUD/message behavior remains scoped to successful recovery paths.

Combined editor import/script parse and 300-frame headless startup passed at `validation_logs/godot_validation_20261215_213639.txt`.

## Remaining review

This verifies recovery branches but does not simulate a human-controlled traversal through every chamber or prove that all terrain/building collision is correct. A laptop playtest across a ridge, a ladder route, an interior, and each low chamber is still required.
