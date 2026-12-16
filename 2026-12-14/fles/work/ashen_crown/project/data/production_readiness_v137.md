# Production readiness snapshot — v137

Updated 15 December 2026. This is a work-in-progress prototype and is not ready for production release.

## Verified in this batch

- Godot 4.8 editor import/script scan and bounded 300-frame startup completed successfully.
- 33 deterministic combat formula assertions plus four Road Resonance checks passed, covering armor/guard ordering, discipline affinities, stamina affordability, spell-versus-weapon bonus scope, and spell-mark consumption.
- Focused wildlife checks passed for passive, defensive, and aggressive temperaments, regional drops, save restoration, and a clean New Journey reset with all 52 animals restored exactly once.
- Deterministic cache eligibility checks confirm the one-time Hollowborn cache is not spawned by a standard enemy or wildlife defeat.
- Environment probes passed for 173 ground-sampled dressing objects, 330 landward coast rocks, and four terrain-following tide pools.

## Open before production

- Run visual in-engine review of the shoreline shader, tide pools, prop placement, camera composition, and collision silhouettes.
- Playtest combat across all six disciplines and representative levels/builds; record time-to-kill, deaths, stamina use, healing, and boss telegraph readability. Current values were not comprehensively balanced.
- Playtest animal response ranges, warning readability, loot rates, and persistence across save/load and eventual streaming.
- Review memory and object lifecycle during a longer interactive session; the latest bounded startup validation log reports no recognized script error, while temporary focused harnesses did report four ObjectDB references and two resources in use at forced shutdown. This does not establish long-session stability.
- Complete critical-path walking/interactions, long-session laptop performance, UI scaling, dialogue pacing, and quest reward review.
- Expand beyond the current ~0.375 km² land footprint and implement runtime streaming before claiming the 40–42 km² target. Four sectors currently load together.
- Most of the requested large campaign, regional cast, creature roster, unique assets, item catalog, and cinematics remain planned or partial; current named catalog counts do not mean every entry is a bespoke production asset.

## Design quality gate

Keep the world stylized and laptop-friendly while making its systems believable. Every mechanic, creature, item, building, and dark story beat must provide readable player choice, place identity, consequence, or a useful reward. Mature material should deepen character and world consequences; graphic detail alone is not a quality target. See `design_rationale_and_balance_v137.md` for system-by-system “why/if” checks.
