# Voice pipeline review — v140

## What the build has today

`data/voice_direction.md` is a detailed performance and writing brief: it specifies distinct voices for Kael, Mira, Aldric, Elowen, Rook, Nessa, Bram, Tomas, and Vaelor, and gives scene-specific emotional direction. The spoken script is authored project dialogue and should remain the source of truth. The document itself says the build is subtitle-led and does not have a performed opening or full cast recording.

The audio folder contains eight `voice_echo_*.wav` files, each about 4.5–7.8 seconds, mono 22.05 kHz / 16-bit. `world.gd` plays these as regional memory echoes; it does not implement voiced NPC conversations. The current eight echoes total about 51 seconds. These are explicitly placeholders, not final cast performances. Other music, ambience, and SFX do not constitute spoken character dialogue.

## Recommended free, offline authoring pipeline

Use **Kokoro-82M** as an offline *dialogue scratch/performance prototype* candidate, not as an in-game runtime dependency. The upstream model card identifies the weights as Apache-2.0, gives an 82-million-parameter model, and lists a 327 MB checkpoint. It offers multiple preset voices. That is a manageable one-time download for making the audio, but it is not a tiny dependency; only ship finished audio, not Python, PyTorch, or the model. Generate on CPU in batches and check speed/memory on the target laptop before adopting it as the regular authoring tool. [Kokoro model card](https://huggingface.co/hexgrad/Kokoro-82M/blob/main/README.md) · [checkpoint size](https://huggingface.co/hexgrad/Kokoro-82M/blob/main/kokoro-v1_0.pth)

For a free lightweight alternative, **Piper** is an offline neural TTS engine described upstream as fast/local. It may be useful for utility or placeholder reads, but the engine is GPL-3.0-or-later and voice model rights vary independently. Piper's own licensing page warns that many familiar Lessac-derived voices exclude commercial synthetic use; check the exact voice's full `MODEL_CARD` training chain and preserve its notices. Do not select a voice by name alone or bundle it before rights review. [Piper](https://github.com/OHF-Voice/piper1-gpl) · [voice licensing](https://github.com/OHF-Voice/piper1-gpl/blob/main/docs/LICENSING.md) · [commercial-use voice list](https://github.com/OHF-Voice/piper1-gpl/blob/main/docs/COMMERCIAL_USE.md)

### Suggested production steps

1. Keep the authored line and character/scene direction in a dialogue manifest; record line IDs, pronunciation notes, intended emotion, and chosen speaker preset. Never generate dialogue by cloning a real actor or by feeding unrelated copyrighted scripts.
2. Generate short lines offline, varying punctuation, sentence breaks, and speaking rate modestly to suggest hesitation, urgency, grief, or restraint. Listen to every line in context and reject robotic, mispronounced, or emotionally false takes. Kokoro is a voice generator, not a dependable emotion-performance system; don't assume its voice selection or punctuation guarantees acting nuance.
3. Edit breaths, pauses, room tone, and fades; normalize and export the accepted lines as game audio. Keep dialogue subtitles synchronized. Keep the TTS model and authoring dependencies outside the shipped game. Add a spoken line only when it materially improves a scene; retain subtitles for accessibility.
4. Before a commercial release, re-check the exact model/voice/data licenses and rights to generated output. The Kokoro model is Apache-2.0, but its card also discloses some CC-BY training audio, and the project does not make the generated performances equivalent to human actor consent or performance rights. Piper explicitly says voice rights depend on their training sources and that derivative-work treatment is unsettled. For high-stakes emotional scenes, a consented human performance is the quality and rights benchmark.

## Limitations and review gate

- There is no full voiced cast, no natural emotional dialogue pipeline integrated into the game, and no evidence that current memory-echo WAVs meet the character brief. The eight files are short placeholders; a model recommendation is not a completed voice pass.
- Kokoro's checkpoint alone is about 327 MB, before Python/runtime dependencies and voice/style data. This is suitable to evaluate offline, not to add to the laptop game's runtime footprint. CPU generation speed and peak memory have not been measured on Aaron's laptop.
- Synthetic voices may sound clear but still flatten subtext, timing, and character distinction. Dialogue needs per-line human listening/editing, especially in the prologue, major reveals, and Vaelor scenes.
- Next gate: create a small, non-shipped voice test from project-owned lines (Mira's warning, Bram's practical observation, and Vaelor's restrained admission), compare Kokoro and one fully license-checked Piper voice, then decide whether the rendered result is acceptable before expanding to a full script. No software or model was installed for this review.
