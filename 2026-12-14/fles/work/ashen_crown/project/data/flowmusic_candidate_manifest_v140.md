# FlowMusic soundtrack candidate manifest — v140

Original candidate cues generated for Ashen Crown through the user's FlowMusic session. This is a review manifest, not a claim that these files have been approved for release or integrated into the runtime mix.

## Masters

Source WAVs are staged outside the Godot project at `work/ashen_crown/music_sources/FlowMusic/` so they do not inflate the playtest package before review. Each unique master is PCM WAV, 48 kHz stereo, 16-bit, and approximately 71–78 seconds long.

| Region | FlowMusic title | Candidate file | Song record |
| --- | --- | --- | --- |
| Valdris | Shaded Haven | Existing project cue; original export remains in the FlowMusic session | [Song](https://www.flowmusic.app/song/916b7e75-b1a2-4ef9-ae35-5603deb0b370) |
| Greyfen | Greyfen | `Greyfen.wav` | [Song](https://www.flowmusic.app/song/873e2052-4520-4ec0-82a6-53bb565e598c) |
| Cinderwatch | Cinderwatch | `Cinderwatch.wav` | [Song](https://www.flowmusic.app/song/a3d15572-c23d-42cb-a0a1-14e134e22d60) |
| Blackpine | Blackpine | `Blackpine.wav` | [Song](https://www.flowmusic.app/song/caf7989d-9ba2-47a4-b107-eff1c1b94294) |
| High Crown | High Crown | `HighCrown.wav` | [Song](https://www.flowmusic.app/song/5a273011-78e4-4f22-98e4-77a0c660eaf5) |
| Westreach | Westreach | `westreach.wav` | [Song](https://www.flowmusic.app/song/61f1a2e8-6efd-4fc1-9ccf-d94b46f50fe6) |
| Sunmere | Sunmere | `sunmere.wav` | [Song](https://www.flowmusic.app/song/589bada3-55a0-4d43-8f20-8d86ccc1ea73) |
| Southwatch | Southwatch | `southwatch.wav` | [Song](https://www.flowmusic.app/song/568702ae-44a9-4b92-9c81-a4d637feab6a) |
| Crownscar | Crownscar | `Crownscar.wav` | [Song](https://www.flowmusic.app/song/5a1ee449-d960-4fae-a8ee-efa25fb25bd2) |
| Vesper Strand | Vesper Strand | `VesperStrand.wav` | [Song](https://www.flowmusic.app/song/74b39760-3c4a-4b8d-8101-329e0ce63d70) |

## Review and release gate

- The prompts follow the region's story and the original shared Ashen Crown motif family. They request instrumental writing, no baked-in ambience/SFX, clear dialogue space, and a gentle loop/crossfade tail.
- Files were verified as readable WAV containers with matching sample rate/channel count. This is technical metadata verification only; no listening review was performed in this pass.
- Treat the sound as provisional until a human listens for artifacts, vocal-like noise, clipping, loudness jumps, dialogue masking, and loop seams. Keep the current music in place until then.
- Verify FlowMusic's then-current account/plan terms for game distribution and commercial release before publishing or selling a build. The session's Starter account status alone does not establish distribution rights.
- Keep the generated master archive outside the runtime package. If a cue is approved, preserve its source and prompt record, make a runtime copy in the correct regional format, and update `audio_cue_map_v132.md` plus the asset license register.
