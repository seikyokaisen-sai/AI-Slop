# v50 Combat & Protagonist Direction

## Kael — signature character
Kael is a youthful, slender male protagonist with an androgynous, delicate face, pale skin, cool blue eyes, and layered silver-white hair. His long side locks and rear fall create a distinct silhouette at the third-person camera distance. His clothing is fitted and mobile: a dark tailored coat, narrow silver trim, restrained leather protection, and a moonstone clasp. The goal is memorable PS2-era stylization, not realism or generic bulky plate armor.

## Current playable combat loop
- Light attack: left mouse. Three-step combo with stamina cost and a follow-up window.
- Heavy attack: F. Higher stamina cost, slower recovery, increased damage and knockback.
- Guard: hold R. Slows movement, drains stamina, and reduces frontal damage when sufficient stamina remains.
- Perfect parry: press R shortly before a frontal strike lands. The 0.22-second window negates the hit, staggers the attacker, restores a little stamina, and plays a metallic cue.
- Dodge: Q. Existing directional evade and brief invulnerability remain available.
- Magic: right mouse, with C cycling Heartfire Bolt, Winterbind and Heartward.

## Next combat production requirements
1. Replace procedural limb pivots with a true Skeleton3D and AnimationPlayer/AnimationTree while preserving the existing named action interface.
2. Author separate one-handed, two-handed, dual-wield, staff, bow and mounted move sets.
3. Add enemy telegraph variety, hit reactions, poise, stagger thresholds, guard breaks, armor response and readable damage feedback.
4. Add spell-specific casting poses, projectile impacts, status VFX, sound layers and environmental reactions.
5. Add lock-on camera framing, target switching, attack buffering, input remapping and controller support.
6. Add accessibility options for parry timing, camera shake, combat text and hold/toggle controls.

## Art/production guardrails
- Prefer hand-authored low-poly silhouettes, coherent proportions, painted texture atlases and strong material separation.
- Avoid solving character quality with lighting alone or stacking generic cubes.
- Keep the world readable and atmospheric at the intended 2000s console visual target.
