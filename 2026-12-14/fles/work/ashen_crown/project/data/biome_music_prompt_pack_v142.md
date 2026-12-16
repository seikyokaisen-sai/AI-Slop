# Ashen Crown — biome score prompt pack (v142 proposal)

This is a production prompt set for original music, not a record of imported or approved tracks. It extends `music_production_brief_v139.md` for the larger 20–25 km² world plan. A **biome** is an ecological and sonic zone; a **region** such as Blackpine or Greyfen is a named cultural and political territory; a **settlement** is a lived-in hub within or between regions. Blackpine and Greyfen therefore need a musical journey through their intervening country, not a single track stretched over every mile.

## Shared composition brief

Use an original dark-fantasy RPG score with the melodic clarity and expressive orchestration of an authored early-2000s game soundtrack. Let it be intimate enough for footsteps and dialogue, then capable of a memorable emotional rise when the scene earns it. Do not imitate any named game, composer, song, melody, arrangement, or recognizable sound. A broad reference to sweeping emotional JRPG orchestration is about dynamic range and character, never a request to copy a specific score.

Carry the established Ashen Crown motif family through the score:

- **The question:** three rising notes, heard when a record or memory is incomplete.
- **The bell interval:** a falling fourth, associated with testimony and the village bell; leave space for the actual bell SFX.
- **The answer:** two slower notes that can sound fearful, evasive, tender, or chosen, depending on harmony and instrument.

Use a regional theme as the source for related town, night, story, and boss arrangements. Reorchestrate or add a short stem rather than generating unrelated cues for every street. Let music follow the people who live there: a town theme should sound worked-in, not like a tourist postcard or a generic capital-city fanfare.

## Generation and integration limits

For each exploration prompt, request an **instrumental 60–90 second loop** with a recognizable A theme, a restrained B variation, and a soft loop or crossfade ending. Request no vocals, words, sound effects, field recordings, or embedded ambience. Ask for distinct low, middle, and high parts, controlled dynamics, and intelligible stereo that still works on inexpensive laptop speakers. Keep low-frequency energy restrained so small speakers do not turn into mud.

For scene prompts, request a 35–70 second composed cue with a beginning, one emotional turn, and a soft exit instead of a loop. For combat, request a separate 45–75 second loop or compatible layer that can crossfade in without changing the region's harmony. Do not use loud trailer impacts, constant tremolo, nonstop battle drums, generic choir pads, or sudden maximum loudness.

Keep the original generator export outside the runtime folder until it has been auditioned and edited. Record prompt, service, generation date, export format, and applicable usage terms. Review at low volume on laptop speakers, check the loop seam and dialogue space, then export the selected game copy as Ogg Vorbis around 80–112 kbps, 44.1 kHz, stereo where useful. Keep mono for intimate low-bandwidth interiors if it survives review. Stream long music from disk in Godot; do not decode every regional track into simultaneous memory. Preserve a source WAV only when its size is practical. None of these prompts guarantees a usable or licensed output; verify each generated result and service terms before shipping.

## Biome exploration prompts

### 1. Ashen Vale — Valdris and the starting farms

Compose an instrumental dark-fantasy village-road theme for the Ashen Vale, where the small mill settlement of Valdris lies under ash-grey hills. A worn fiddle and low strings answer a lonely handbell interval; a small wooden flute carries warmth from neighbors who keep working. At first the place feels familiar, then one expected note fails to arrive. Let the missing census entry haunt the harmony without declaring what caused it. Measured walking pace, human-scale orchestration, no heroic fanfare. Leave room for wind, birds, voices, and the in-world bell. 60–90 seconds, gentle loop ending.

### 2. Briar March — Blackpine-to-Greyfen transition (proposed)

Compose an instrumental travel theme for the Briar March, a proposed wet woodland and upland-peat corridor between Blackpine and Greyfen. Its bracken lanes, half-sunk toll road, ferry rope, and working town of Thatchmere should feel inhabited, not empty wilderness. Begin with a two-note wooden flute call over pizzicato strings; answer it with a patient low cello pulse and a soft frame drum like distant ferry work. Introduce the three-note question, then let it resolve differently on the return journey, hinting that two honest regional accounts disagree about one crossing. Watchful, curious, damp, and quietly communal; not horror music. No literal water, animal, or rope sounds. 60–90 seconds with a breathable loop.

**Procedural draft available (v143):** `music_briar_march.wav` uses the two-note reed call, three-note question, bowed answer, and distinct harmonic return described above. `ambience_briar_march.wav` and separate `sfx_briar_ferry_chain.wav` are generated as independent streams. They pass the numerical format/peak/loop test but have not been listened to or routed in game; see `briar_march_audio_v143.md`.

### 3. Greyfen Mire — the raised archive and flooded lanes

Compose an instrumental exploration theme for Greyfen's peat pools, reed courts, raised homes, drowned chapel, and archive sluices. Use low cello, breathy bass clarinet, bowed glass, and widely spaced plucked notes like small ripples. Keep a human warmth beneath the unease: the people are still living and arguing here. The melody should sound like someone deciding whether a record may be made public, not like a haunted swamp. Sparse opening, patient middle lift, unresolved but compassionate ending. No horror stingers, water recordings, vocals, or SFX. 60–90 seconds, loop/crossfade ending.

### 4. Blackpine Firshadow — watch roads and root hollows

Compose an instrumental forest-road theme for Blackpine, a northern region of fir valleys, watchposts, root hollows, and old warning roads. Use high string harmonics, solo wooden flute, low bowed strings, and a distant two-note horn call. Let the tree line feel vast, but make the tune attentive to people listening for a signal and deciding whom it might expose. One warm phrase suggests a community trying to warn one another. No constant danger pulse, vocals, animal calls, or wind effects. 60–90 seconds with quiet space and a soft loop ending.

### 5. Ironroot Escarpment — Cinderwatch's quarry and chain lift

Compose an instrumental theme for the Ironroot Escarpment and Cinderwatch's working quarry town. A restrained low-string ostinato and muted hammered dulcimer suggest measured labor; cello and low brass carry the dignity and frustration of workers who depend on the furnace. Give the chain lift a repeating rhythmic figure that can recur in a short lift scene cue, but do not use literal metallic impacts or machinery samples. Industrious and communal, never villainous. Avoid battle drums and triumphant brass. 60–90 seconds, steady movement, soft loop ending.

### 6. Embergrass Reach — Cinderwatch-to-Sunmere transition (proposed)

Compose an instrumental road theme for the proposed Embergrass Reach, a dry grass and irrigation corridor between the iron uplands and Sunmere's terraces. The region should sound open and wind-shaped, with water channels that determine where life can gather. Pair warm plucked strings and a clear reed melody with a low, slow drum pulse; let the harmony turn when a diverted channel is heard. A well-used work song rhythm may be implied instrumentally, but use no lyrics or voice-like choir. The tension is about who controls water and work, not an approaching monster. 60–90 seconds, soft loop ending.

### 7. Sunmere Terraces — farms, aqueduct, and seed vault

Compose an instrumental theme for Sunmere's terraced fields, granaries, roadside shrines, aqueduct, and seed vault. Start with warm plucked strings and a restrained woodwind melody that suggests a season of shared work. Add a minor turn and deeper cello as the failed harvest becomes visible, then return to cautious—not carefree—warmth. Let a measured pulse hint at irrigation wheels without imitating a machine. Beautiful, practical, and socially tense; avoid pastoral fantasy wallpaper or triumphant harvest clichés. No effects or vocals. 60–90 seconds, moderate pace, crossfade ending.

### 8. Saltglass Coast — Vesper Strand (region-locked late game)

Compose an instrumental late-game coast theme for Vesper Strand, a wind-worn settlement on a saltglass shore reached when the First Door changes the tide route. Begin with isolated glassy tones and a cautious solo melody. Gradually let warm low woodwinds and restrained strings join, as people decide what may be kept and what may leave. The recurring answer motif should sound freely offered, not extracted. Emotional and quietly expansive, never a victory parade. No singing, wordless choir, water recording, or glass-breaking effects. 60–90 seconds, contained loop/crossfade ending.

### 9. Saltwind Bight — Southwatch's storm coast and tide caves

Compose an instrumental theme for Southwatch's windward sea walls, tide caves, salt houses, and fishing stairs. Use low bowed strings, a restrained frame-drum heartbeat, airy reed, and occasional high glass tones. Let the pulse ebb and return like the tide while a human melody rises only when testimony is shared. Mood: weathered, watchful, navigational, compassionate. This is a working coast, not a pirate cliché. No wave or gull recordings, shanty imitation, vocals, or constant percussion. 60–90 seconds with a gentle loop ending.

### 10. Westreach Salt Cliffs — Gullwatch harbor country

Compose an instrumental coastal-road theme for Westreach's salt cliffs, ferry slips, ropewalks, signal forts, and Gullwatch's harbor districts. Let low strings roll under solo fiddle or reed; use soft harp-like notes to suggest a remembered route without copying a sea shanty. A clear three-note question should belong to the harbor's missing passenger records, while the falling-fourth bell motif belongs to the signal tower. Hope and loss coexist. No literal gulls, waves, rope creaks, lyrics, or fanfare. 60–90 seconds, flowing dynamics, quiet loop ending.

### 11. Frostspine Snowline — High Crown observatory and passes

Compose an instrumental high-altitude exploration theme for the Frostspine snowline, slate bridges, observatory ridges, and High Crown's starless vault. Use cold sustained strings, glassy bell tones, a lone horn, and widely spaced harp or piano notes. Suggest wonder and isolation together: the sky chart is altered, but the people who protect it have reasons beyond simple malice. Gradually reveal a humane melody beneath the chill. No sparkling-magic cliché, weather effects, choir, or constant high shimmer. 60–90 seconds, quiet crossfade ending.

### 12. Crownscar Ash Barrens — the census complex

Compose a restrained instrumental theme for Crownscar's burnt royal road, ash field, abandoned administrative districts, and monumental census complex. Low strings, muted brass, the falling-fourth interval, and one fragile solo woodwind should make the buildings feel like public decisions made permanent. The music asks who can admit responsibility; it does not label every survivor a villain. Grow toward a difficult question, then withhold easy resolution. No generic evil-fortress cue, choir words, percussion spectacle, or SFX. 60–90 seconds with a quiet tail for dialogue transitions.

## Shared settlement, scene, and combat prompts

### Settlement arrangement template

Create a 45–70 second instrumental **settlement arrangement** based on the parent biome's theme. Keep its motif and harmony recognizable. Add a few human-scale acoustic colors—fiddle, dulcimer, lute-like plucks, or a wooden flute—to suggest local work and gathering. Make the settlement sound like its own place through rhythm and orchestration, not through a brand-new unrelated melody. Avoid crowd recordings, lyrics, or environmental effects. Request one quieter interior version with fewer high frequencies and a soft fade for dialogue.

Use this template with specific local context:

- **Thatchmere, Briar March (proposed):** ferry rope and toll-road rhythm; two regional motifs meet without resolving their disagreement.
- **Gullwatch's Harbor, Westreach:** tide-signal motif over ropewalk pulse, with movement from the lower harbor toward the signal tower.
- **Cinderwatch's Lift Ward:** chain-lift ostinato softened into a workers' gathering theme; maintain warmth and dignity.
- **Greyfen's Raised Archive:** sparse, dry interior version in which the melody is clear enough to accompany close reading and quiet conversation.
- **Crownscar's Census Court:** strip away percussion; make the civic space intimate enough to hear a witness hesitate.

### Story scene template

Compose a 35–70 second instrumental story cue for a conversation that changes what a character is willing to admit. Begin sparsely, let the established three-note question appear in a character's instrument, and turn the harmony only after a concrete choice. Leave a breath of near-silence for the spoken line, then end with either the falling-fourth bell interval or the two-note answer. No voice, choir words, or extra bell SFX. The cadence should preserve the possibility that the character's account is incomplete.

### Regional boss template

Compose a 50–75 second instrumental boss cue compatible with the named biome's harmony. Begin with a short, readable motif that leaves room for the boss's wind-up and impact SFX. Add low strings and restrained hand percussion in the middle; reserve brass and fuller rhythm for a phase change, not every bar. End the loop without a final cadence. The boss must feel tied to a local dilemma or history, not a random monster color swap. No impacts, monster roars, vocals, or trailer braams in the music file.

The regional music should make a boss recognizable without changing its story meaning: if a guardian can be understood, released, or fought, avoid telling the player through music that only killing it is correct.

## Proposed adaptive cue map

| Gameplay state | Music treatment |
| --- | --- |
| Open travel | Parent biome exploration loop; keep ambience and wildlife SFX on separate buses. |
| Enter a town district | Crossfade to a short parent-theme settlement arrangement, then return to the region loop on departure. |
| Interior | Lower, reduced arrangement of the same local theme; preserve room for natural emotional voice performances and subtitles. |
| Investigation clue | Brief motif response or instrumentation change, not a loud success jingle. |
| Boss encounter | Crossfade or layer a regional combat stem; preserve the terrain/region motif underneath where practical. |
| Story choice | Use the same scene cue with one of compatible answer harmonies, so choices affect emotional meaning without requiring a wholly separate score. |
| Long return journey | Reintroduce the main regional motif with a different orchestration after a major consequence, signaling that the place has changed. |

## Scope and canon safeguards

- Treat Briar March, Thatchmere, Embergrass Reach, and any further transition lands as **proposed content** until built and reviewed in the project.
- Do not use a new biome as an excuse to raise the existing bestiary targets. Allocate its wildlife and enemy identities within the current minimum target of 50 distinct wildlife species and 150 combat archetypes including bosses; prioritize distinct silhouettes, behavior, and authored encounters over padded recolors.
- The current planned item catalog target remains at least 500 useful records, not 500 new items per region.
- Keep the Heartfire's nature uncertain until the story earns its answer. The score may raise theories; it must not confirm one through a supposedly supernatural choir or a single cue.
- Do not make every regional crisis Vaelor's direct action. Music should reflect local responsibility, labor, affection, and disagreement as well as the larger erased-census mystery.

## Review checklist before game integration

1. Listen for a distinct regional identity at laptop-speaker volume and a recognizable shared motif across all themes.
2. Confirm loop seams, crossfades, dialogue headroom, mono compatibility where relevant, and no hidden effects or voice-like artifacts.
3. Check each musical clue against the current story scene: the cue can invite a theory but must not spoil a later reveal.
4. Record generation prompts and service terms; keep rejected outputs out of the runtime project.
5. Add approved tracks only when adaptive routing and regional ambience are assigned to a named biome/settlement in the audio cue map.
