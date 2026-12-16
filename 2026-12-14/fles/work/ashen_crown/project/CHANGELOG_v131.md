# v131 — The village remembers

This batch deepens the opening cast, adds regional life and turns several landmark mechanisms into visible story-state changes.

## Characters and story

- Added original, textured, skinned models for Sister Elowen, Magistrate Ysabet Rook and Nessa. Together with the already-integrated Mira and Sir Aldric, five recurring story characters now use authored rigs and idle, walk, run, talk, interact and gesture animation clips. Existing NPC interaction areas, colliders, markers, positions, dialogue and procedural fallback remain in place.
- Reworked the opening cinematic into a short ensemble scene: Nessa interprets the bell through family folklore, Bram checks its mechanism, Elowen listens beneath its note, Aldric tries to contain the danger, and Mira reveals that her brother vanished three nights earlier. Kael learns that the census has no record of him. A voice in the bell introduces a separate memory of a sister who never came home.
- Added novel-quality requirements for scene turns, sensory detail, character voice, fair clue planting and relationships that change across visits. The former 25-mission outline is explicitly identified as an early spine; the intended scope remains around 100 substantial main missions plus 150 regional/side stories.
- Documented the story's current unresolved continuity question: why the former royal courier Kael came to Valdris and why the census cannot find him. Candidate explanations remain theories until playable evidence establishes a cause.

## Ecology and regional environments

- Expanded the regional fauna catalog from 42 to 50 distinct named species. Eight new originals include a millstream otter, soot moth, pine marten, scree skink, harvest badger, keel crab, snow grouse and ash-shouldered crow.
- Added eight compact textured skinned GLB models with 14–22 bones and looping idle/walk/run clips. Sixteen of 50 fauna records now use bespoke animated models; the rest use the established procedural fallback. Nearby fauna motion is limited to the twelve nearest actors.
- Added a waterwheel, sluice, quarry lift and signal beacon as original animated GLB props. Their action clips now respond to the Memory Seal, Greyfen's record choice, Cinderwatch's lift decision, Blackpine's signal choice and saved world state. The lift remains a visual lift mechanism; it does not yet carry the player.

## Validation

- Godot 4.8 headless editor import and main-scene startup reached exit code 0 without script parse/runtime errors.
- The wildlife batch's runtime checks confirmed a 50-entry catalog and all eight new models attached to in-world fauna actors with their rig and clips.
- Character and mechanism integration checks confirmed their rigs/animation paths and preserved interaction colliders. Environment `user://` logging and shutdown ObjectDB/resource warnings remain in the managed runner.

## Still not complete

- The playable world is still approximately 0.375 km² including the small detached story areas; the 40–42 km² kingdom-scale target is not built. Most content still loads eagerly; terrain streaming and the full sector architecture are not implemented.
- Gullwatch is only a small settlement, not the complete first-city review milestone. Do not ask the player to inspect a major city until its architecture, collision, interiors, chapter/side stories, activities, cast, ecology, audio, UI and fresh-save playthrough are all complete.
- Most wildlife still uses shared procedural fallbacks. The 150 distinct enemy archetypes, roughly 250 substantial quests, finished main-campaign ending path, natural recorded voice performances and laptop production pass remain future work.
