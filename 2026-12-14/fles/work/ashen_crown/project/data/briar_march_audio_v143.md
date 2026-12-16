# Briar March original audio assets — v143

## Status

Generated locally with the Python standard library by `tools/compose_briar_march_audio.py`. No samples, third-party models, internet audio, or borrowed game material are used. The WAVs are original procedural drafts; numerical file/loop validation is not a human listening or mix approval.

## Assets

| File | Intended use | Format | Duration | Current state |
|---|---|---|---:|---|
| `audio/music_briar_march.wav` | Regional exploration theme for the Briar March/Thatchmere corridor | Mono, 16-bit PCM, 22.05 kHz | 47.86 s loop | Generated, routed, numerical seam checked; not human-auditioned |
| `audio/ambience_briar_march.wav` | Quiet damp alder/bracken field bed with sparse canopy drips | Mono, 16-bit PCM, 22.05 kHz | 35.25 s loop | Generated, routed, numerical seam checked; not human-auditioned |
| `audio/sfx_briar_ferry_chain.wav` | Restrained one-shot ferry chain pull / bridge mechanism response | Mono, 16-bit PCM, 22.05 kHz | 2.20 s | Generated and routed to the route-signal resolution; not human-auditioned |

Total WAV size is about 3.75 MB. The score uses a slow wooden-reed two-note road call distinct from the Valdris bell figure, a later three-note question, a lower bowed answer, open-string harmony, and a brief middle-section work pulse. The phrase returns with a different chord path rather than a victory cadence. No field effects are baked into the score. The ambience and ferry-chain cue remain separate assets for separate mix/player control.

## Rebuild and validation

From the project directory:

```powershell
python tools/compose_briar_march_audio.py
python tools/validate_briar_march_audio.py
```

The fail-fast validator checks all three files are mono 16-bit PCM at 22.05 kHz, verifies expected durations and non-silent RMS, limits peak to below -2.5 dBFS, and checks both regional loops' sample and derivative seam. Last generated metrics:

| File | Peak | RMS | Sample seam | Derivative seam |
|---|---:|---:|---:|---:|
| Music | 0.720 | 0.151 | 0.00049 | 0.00003 |
| Ambience | 0.309 | 0.048 | 0.00043 | 0.00101 |
| Ferry chain | 0.720 | 0.091 | one-shot | one-shot |

## Integration gate

The music/ambience route is integrated into `world.gd` and the local chain SFX fires when the Parish Road signal is released. `work/qa_briar_region_audio_v143.gd` passes route resolution, looping, mute/unmute, player reuse and Valdris crossfade. Listen at low volume through laptop speakers and check dialogue headroom and mono playback before accepting the cues for the release mix.
