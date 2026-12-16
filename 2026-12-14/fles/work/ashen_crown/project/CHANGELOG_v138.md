# v138 — persistent wildlife, reward correctness, and expanded vision

## Gameplay reliability

- Fauna are rebuilt from loaded world flags on Continue and after New Journey clears them. Hunted species stay gone in a continued save; a fresh journey brings back all 52 once. New Journey now resets the player to baseline class, starter gear, consumables, progression, and combat state; the original 9 seeded reset assertions passed; a follow-up source audit added starter-coat ownership and mount/traversal cleanup, followed by clean Godot parse and startup validation.
- The one-time Hollowborn cache is now tied to defeating Hollowborn only. Ordinary enemies and hunted animals cannot create that story cache; their established direct rewards still apply.
- Road Resonance now consumes its mark only on a live spell-origin hit when the skill is owned. Weapon hits preserve the next-spell mark.
- The Field Bestiary records temperament and hunted state for species the player has seen. Help / Field Manual explains passive, territorial, aggressive, and protected behavior and clarifies that E inspects while weapons hunt.

## Production scope

- The full-release target is now about 100 completionist hours, with a 90–110 hour working range after blind playtests. The planning split is 40–50 hours main story, 30–40 regional/side stories, plus optional discovery, dungeons, and build/mastery content. These time lanes overlap; don't count one activity twice.
- Keep roughly 100 main-story and 150 regional/side authored missions as flexible production estimates. Each episode must earn its time by changing knowledge, relationships, access, tactics, or a place. No repeated errands or forced travel padding.
- *The Elder Scrolls III: Morrowind* is now an explicit reference for authored regional identity, observation-led discovery, layered lore, and flexible character approaches. Translate these lessons through Ashen Crown's own witness-record mystery, architecture, and music; do not copy its assets, names, factions, interface, or visual motifs.

## Verification and limits

- Combat: 33 formula assertions plus 4 Road Resonance assertions passed.
- Wildlife: focused temperament/drop checks passed; a restore/reset check confirmed hunted fauna stay absent after Continue and all 52 return exactly once for New Journey.
- Hollowborn cache eligibility: 3/3 cases passed (Hollowborn, standard enemy, hunted animal).
- Environment probes: 173 ground-sampled dressing objects, 330 landward coast rocks, and four terrain-following tide pools passed.
- Godot 4.8 editor import/script scan and bounded 300-frame startup passed without recognized script errors. The audio teardown stops world audio/tweens and clears streams; a verbose 300-frame run no longer reported the prior four ObjectDB instances or two retained WAV resources. Longer interactive memory behavior remains unverified.
- No manual visual review of the new shoreline/water pass was performed. Current world footprint is about 0.375 km²; four sectors all load together and runtime streaming is absent. The 100-hour campaign and map targets are future work.

See `data/playtime_scope_v138.md`, `data/campaign_architecture_v138.md` (future planning only), `data/production_readiness_v138.md`, and the v137 combat/design audit files.
