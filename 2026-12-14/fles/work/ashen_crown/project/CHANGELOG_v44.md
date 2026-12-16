# The Ashen Crown v44 — Animation & Combat Readability Pass

## Implemented in this source pass
- Rebuilt the procedural horse legs as shoulder/hip pivot assemblies so they can animate as articulated limbs.
- Added speed-responsive horse gait motion, a subtle head motion, tail sway, and a small body bounce while moving.
- Added a more stable player animation recovery blend so both arms return toward their locomotion pose after attack, cast, dodge, and hit actions.
- Preserved the existing mount/dismount input, save data, world coordinates, and spell selection systems.

## Validation status
- ZIP archive integrity and source-level checks are performed for this package.
- Godot editor import, GDScript parser, live animation, collision, and save/load regression tests have not been run in this environment.
- Horse motion remains procedural and uses the existing low-poly placeholder horse mesh. It is not a skeletal horse asset or motion-captured animation.

## Still outstanding
- Replace the procedural humanoid and horse meshes with authored, skinned models and animation clips.
- Add full locomotion state machine, stop/turn/land transitions, sword combo clips, hit reactions, mount/dismount clips, and rider IK.
- Add camera collision and lock-on; improve enemy telegraphs and combat reactions.
- Build unique modular settlement kits and hand-authored interiors.
- Implement world-cell streaming and performance budgets.
- Turn the 25-mission campaign outline into playable missions with branching outcomes and QA.
