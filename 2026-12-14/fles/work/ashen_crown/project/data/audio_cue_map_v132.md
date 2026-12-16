# Ashen Crown — audio cue and mix map (v132)

## Opening score pass

`audio/music_opening_cinematic.wav` is now a 56.67-second, 22.05 kHz mono PCM score for the current Valdris ensemble prologue. It is composed locally by `tools/compose_opening_cinematic_v132.py` using synthesized bowed strings, bass, harp and bell tones. The recurring A-minor witness motif becomes more unsettled at Kael's missing census entry, returns as a bell memory, then settles into a restrained cadence for Mira's last line.

The cue intentionally has no loop: the prologue is linear. `_set_region_music("opening_cinematic")` plays it once; the existing two-player 2.8-second crossfade hands back to the looping Valdris region theme when player control returns. The extra tail gives that handoff room and fades to silence if scene timing changes. Music settings continue to drive the same player gain. Replacing the music request during a fade now cancels the older transition, so skipping the intro cannot leave a delayed stop callback that cuts off Valdris.

Approximate musical landmarks follow the current cutscene timing in `scripts/world.gd`:

| Scene moment | Approx. time | Music treatment |
| --- | ---: | --- |
| Title and the Crown's cost | 0–6 s | Low, spare A/E bed; an isolated witness motif starts without a fanfare. |
| Valley, bell and first strike | 6–13 s | A little warmth and harp motion; no extra bell hit over the in-world bell SFX. |
| Nessa, Bram and Elowen | 13–24 s | Thin sustained texture leaves room for the three distinct observations. |
| Aldric's order; Mira's brother | 24–34 s | Low strings rise, then soften for Aldric's answer. |
| Kael's missing record | 37–44 s | The motif fragments rather than resolving. |
| Bell memory and Mira's final thought | 44–53 s | Motif returns high and quiet, then resolves with a lingering fifth under the chapter handoff. |

The timestamps are arrangement guides, not audio-triggered events. The current cinematic uses timed shots, and skipping compresses the visual sequence while the score fades through the normal music transition.

## Runtime routing

The world currently selects music and ambience by region in `scripts/world.gd`. Regional scores remain looping; battle music is a separate adaptive player. Ambience has its own crossfade player, with rain handled as an additional weather layer.

| Region / situation | Music | Ambient bed |
| --- | --- | --- |
| Opening cinematic | `music_opening_cinematic.wav` (one-shot) | Valdris remains the ambient bed. |
| Valdris | `music_valdris.wav` | `ambience_valdris_ward.wav` |
| Greyfen | `music_greyfen.wav` | `ambience_greyfen_peatwater.wav` |
| Cinderwatch | `music_cinderwatch.wav` | `ambience_cinderwatch_forge.wav` |
| Blackpine | `music_blackpine.wav` | `ambience_blackpine_canopy.wav` |
| High Crown | `music_highcrown.wav` | `ambience_highcrown.wav` |
| Westreach | `music_westreach.wav` | `ambience_westreach.wav` |
| Sunmere | `music_sunmere.wav` | `ambience_sunmere.wav` |
| Southwatch | `music_southwatch.wav` | `ambience_southwatch.wav` |
| Crownscar | `music_crownscar.wav` | `ambience_crownscar_gate.wav` |
| Vesper | `music_vesper.wav` | `ambience_vesper_gate.wav` |
| Heartfire / Vaelor arena | `music_vaelor_theme.wav` | `ambience_crownscar_gate.wav` |
| Veyron cellar | `music_veyron_cellar.wav` | Interior routing uses `ambience_interior.wav`. |
| Any region in combat | `music_combat_orchestral.wav` (fallback: `music_combat.wav`) layered by the combat mix | Existing region bed remains active. |
| Any interior | Existing regional score | `ambience_interior.wav` |
| Rain outdoors | Existing regional score | Region bed plus `ambience_rain.wav`, attenuated inside. |
| Proposed Briar March / Thatchmere | `music_briar_march.wav` (generated v143, not yet routed) | `ambience_briar_march.wav` (generated v143, not yet routed); `sfx_briar_ferry_chain.wav` is a separate one-shot |

`music_prologue.wav` remains available in the route table. `music_heartfire.wav` is also present as an unselected alternate; the current Heartfire route deliberately uses Vaelor's dedicated theme. Older biome ambience files without `_ward`, `_peatwater`, `_forge`, `_canopy` or `_gate` are retained assets and are not the active routes listed above.

## Voice and asset boundary

This is synthetic instrumental composition, not voice acting. It contains no generated spoken lines, samples, or borrowed game music. The existing memory-echo audio remains a stylized effect, not a natural character performance. Natural emotional voice acting still requires recorded or separately generated dialogue assets and a performance pass.

The cue is about 2.5 MB on disk and plays as a single mono stream; regional music and ambience retain their existing low-cost loop formats and fades.
