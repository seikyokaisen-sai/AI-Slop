# v141 — Gullwatch, Tavin, regional forging, and ground recovery

This batch advances the first authored regional slice and turns several planned systems into playable game content.

## Changes

- Gullwatch now has a distinct lower-harbor work quarter: the Ropewalk hall/gallery, raised Net Loft, Salt Ledger Shed, three discoverable harbor details, and an enterable Ropewalk interior. The additions use the project's existing materials and static collision helpers, with no additional dynamic lights or actor simulation.
- The optional Mira/Tavin story now has three linked playable beats after the Valdris mill chapter: investigate Tavin's deliberately altered departure, uncover that Crown riders sought the duplicate docket rather than Tavin, and meet Tavin in Greyfen where he chooses how his record will carry the method without exposing families. Jory's Westreach testimony and Tavin's appearance restore from saved world flags. The chain preserves Tavin's agency and leaves the bell's cause uncertain.
- Orin opens the Road Forge after the Cinderwatch debt outcome. Six one-time class patterns create a weapon with a region-specific affix, each for an exact combination of materials. Costs are checked before they are consumed; the result is added to the armory and Chronicle, and automatically equipped only if it matches Kael's current class. The Help / Field Manual explains the loop.
- Player ground recovery now defers to authored sublevel detection in all boss chambers and runs after dodge movement. This prevents the outdoor heightfield fallback from pulling a player out of an underground arena, and keeps the existing recovery behavior active on dodge frames.
- Project window title and README now identify v141.

## Focused playtest probes

- `work/qa_gullwatch_density_v141.gd`: three clues, Ropewalk doorway, clue/door separation, collision nodes, mesh count.
- `work/qa_tavin_arc_v141.gd`: post-mill gate, witness order, Westreach reveal, Greyfen meeting/model, agency follow-up, save/Continue reconstruction.
- `work/qa_ground_recovery.gd`: sublevel, exterior fall, interior, finale, off-island recovery, velocity, and HUD/message cases.
- `work/qa_orin_forge_v141.gd`: Cinderwatch unlock, failed-cost safety, exact material consumption, matching-class equip, Chronicle, and save persistence.
- Combined Godot 4.8 editor import/script parse and bounded 300-frame startup passed after integration: `validation_logs/godot_validation_20261215_214741.txt`.
- These automated probes do not establish a complete fresh-save playthrough, laptop frame-rate, all-route collision, or final visual approval.

## Open work

- Gullwatch still needs full walkability, camera-distance and collision review, more functional activities, aftermath states, and a complete chapter before it can count as the first finished city slice.
- Tavin's Warm Room/final record-custody missions, full survivor-consent outcomes, later callbacks, and an achievement are not yet implemented.
- Road Forge currently uses static authored recipes and no separate crafting screen. Economy balance and material availability across a full playthrough need review.
- Ground fallback checks do not prove every terrain/building collider works. Walk the routes, ladder, interiors, boss chambers, slopes, and coast in a fresh save.
- The story, map, and audio content are still prototype-scale; large-map streaming, full campaign, final voice acting, candidate music review, and hardware performance work remain open.
