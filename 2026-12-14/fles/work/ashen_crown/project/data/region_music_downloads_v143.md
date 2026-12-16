# Regional music from the Downloads folder — v143

The nine supplied regional WAVs were copied into `audio/` under distinct `_download.wav` names. The source files in `C:\Users\aaron\Downloads` were left untouched. Existing smaller project tracks were preserved so the new mixes can be compared or rolled back without recreating files.

| Region | Game asset | Original source | Runtime format | Approx. size |
|---|---|---|---|---:|
| Blackpine | `audio/music_blackpine_download.wav` | `Blackpine.wav` | 48 kHz, stereo, 16-bit PCM, 75.0 s | 14.3 MiB |
| Cinderwatch | `audio/music_cinderwatch_download.wav` | `Cinderwatch.wav` | 48 kHz, stereo, 16-bit PCM, 75.2 s | 14.6 MiB |
| Crownscar | `audio/music_crownscar_download.wav` | `Crownscar.wav` | 48 kHz, stereo, 16-bit PCM, 77.3 s | 14.6 MiB |
| Greyfen | `audio/music_greyfen_download.wav` | `Greyfen.wav` | 48 kHz, stereo, 16-bit PCM, 72.7 s | 14.2 MiB |
| High Crown | `audio/music_highcrown_download.wav` | `High Crown.wav` | 48 kHz, stereo, 16-bit PCM, 73.7 s | 14.5 MiB |
| Southwatch | `audio/music_southwatch_download.wav` | `Southwatch.wav` | 48 kHz, stereo, 16-bit PCM, 71.0 s | 13.9 MiB |
| Sunmere | `audio/music_sunmere_download.wav` | `Sunmere.wav` | 48 kHz, stereo, 16-bit PCM, 75.1 s | 14.5 MiB |
| Vesper Strand | `audio/music_vesper_download.wav` | `Vesper Strand.wav` | 48 kHz, stereo, 16-bit PCM, 75.1 s | 14.7 MiB |
| Westreach | `audio/music_westreach_download.wav` | `Westreach.wav` | 48 kHz, stereo, 16-bit PCM, 75.2 s | 14.5 MiB |

Total source WAV size is about 136.3 MB. These are uncompressed source assets; Godot imports them using QOA (`compress/mode=2`), and the nine imported `.sample` files are about 26.0 MB total. Their numerical first/last sample seam is quiet (maximum jump measured 0.000519, about −65.7 dBFS), but numerical seam checks do not prove musical phrase continuity. Human audition at low laptop-speaker volume remains part of the acceptance check.

The supplied WAVs were user-provided from the local Downloads folder. No external asset repository was used for this set. Attribution/licensing metadata was not present in the filenames; retain the user's source files and any music-service license/creation records with the project.

## Runtime status

The assets are routed in `scripts/world.gd` and loaded on region changes through the existing two-player crossfade. The focused harness passes all nine paths and verifies `loop_end = roundi(get_length() * mix_rate)`, which avoids the previous compressed-stereo byte-count error. The user-provided files have not yet been subjectively auditioned; keep musical continuity and loudness approval open. Briar March uses its separate generated `audio/music_briar_march.wav`; Valdris keeps its existing cue. Watch for a brief synchronous load hitch at region boundaries in the exported laptop build; do not preload every track preemptively.

## Production follow-up — open items

- **Source rights and provenance:** the supplied tracks' authorship, origin, and license are unknown from the files and names. Preserve the original files and obtain or record source/author, creation or service records, applicable license/permission, and any required attribution before release.
- **Planned transition regions:** Embergrass Reach and Sable Downs do not yet have dedicated cues. Add and route them only when those regions exist in the world.
- **Boss score:** runtime combat currently layers one generic combat cue over the regional theme. The plan calls for region-compatible boss motifs/layers; these are not implemented yet.
- **Heartfire atmosphere:** the final arena currently reuses Crownscar ambience. Review or create a distinct Heartfire ambience when the finale mix is developed.
- **Human listening gate:** audition every regional and Briar track in context before release. Check musical identity and loop phrasing, dialogue/SFX headroom, region transitions, mono playback, and laptop-speaker clarity. Numeric seam, routing, and import tests do not approve the music or final mix.
