# Vaelor at Frostspine — v140 implementation note

## Trigger and staging

- The encounter becomes available after the player preserves the High Crown Starless Vault testimony.
- It instantiates only while Kael is within 76 world units of the observatory approach, at a ground-sampled overlook near the Vault route. This avoids spawning an off-screen NPC across the map.
- Vaelor uses the existing authored boss model as a non-hostile character and plays its gesture clip. He is not spawned as a second boss and has no combat collision role.

## Scene and choice

Vaelor admits that he gave Aldric the winter rationale and knew how Aldric would interpret it. The testimony still says Aldric wrote the villages into the blank order; the scene does not transfer his authorship to Vaelor or excuse Vaelor's silence.

The player chooses one of two requests:

- **Answer before the witnesses:** adds a Chronicle/codex account and changes the finale introduction to say Vaelor agreed to face them.
- **Show the winter readings:** adds a codex account of evidence that the ward was failing but that cannot prove the harvest was the only answer. The finale introduction reflects that knowledge.

Neither choice gives XP, gear, coins, or an ending advantage. Both set persistent `world_flags`, save through the normal choice-resolution path, and cannot be chosen again. A pre-choice save reconstructs the encounter when the player returns to Frostspine; a resolved save suppresses it. The focused probe verified that the selected `world_flags` outcome is written to disk, but a full second-process Continue test has not yet been run.

## Verification boundary

The focused headless probe passed the proximity/testimony gate, authored model attachment, no duplicate spawn/Chronicle event on repeated ensure, first conversation, the winter-readings choice, its serialized save flag, and the resolved repeat line. The accountability choice and its ending introduction are source-audited but were not exercised by this probe. A full Continue cycle and a live visual pass should confirm save restoration, the overlook staging, ground placement, gesture readability, and modal choice clarity. No scripted test establishes visual quality.
