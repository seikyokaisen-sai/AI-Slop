# Ashen Crown — regional music prompt brief (v139)

This brief is for creating a coherent original soundtrack through text-to-music tools. It describes musical goals, not delivered audio. Generated tracks must be reviewed, edited, and checked for export/use terms before integration.

## Shared sound identity

Dark-fantasy orchestral writing with an intimate, human center: lyrical strings and woodwinds, restrained low brass, hand-played percussion, and a few memorable acoustic colors. Let the music carry grief, wonder, dread, and hard-won warmth through melody and harmony rather than constant loudness. Keep the late-1990s/early-2000s game sensibility: strong themes, clear motifs, expressive orchestration, and room for the scene to breathe. Use an original Ashen Crown motif family: a three-note rising question, a falling fourth associated with the bell, and a slow two-note answer that can change from fearful to compassionate.

Do not imitate a named game, composer, song, melody, or recognizable arrangement. No lyrics or synthetic choir words. Avoid trailer braams, generic bombast, perpetual tremolo, busy percussion, and bright major-key fantasy clichés.

## Prompt construction

For regional exploration cues, request an instrumental 60–90 second piece with a clear A/B development and an ending that can crossfade or loop without a dramatic cadence. For scene cues, ask for a composed beginning, middle turn, and restrained ending. Keep a clear foreground theme, sparse accompaniment, low noise floor, and no environmental sound effects baked into the music; the game owns ambience and SFX separately. Ask for a stereo mix that remains intelligible on laptop speakers. If the service cannot produce loopable instrumental cues reliably, generate a longer theme and edit a loop after listening.

## Map-region prompts

### Valdris — Ashen Vale

Compose an instrumental dark-fantasy village exploration theme for Valdris, a lived-in mill settlement beneath ash-gray hills. A lonely handbell answers a warm, worn fiddle and low strings; a small woodwind phrase suggests neighbors still carrying on. Let the tune feel welcoming at first, then reveal a missing note and a quiet unresolved shadow. Measured walking pace, organic acoustic sound, no vocals, no sound effects, no heroic fanfare. Build and resolve gently; leave space for wind, birds, and dialogue. 60–90 seconds, seamless loop or soft crossfade ending.

### Greyfen — Drowned Marsh

Compose an instrumental exploration theme for Greyfen, a peat-water marsh with drowned records and homes still lived in. Use low cello, breathy bass clarinet, bowed glass, and a few widely spaced plucked notes that feel like reflections breaking. The melody should be patient and searching, with small human warmth under the unease; avoid horror stingers and literal water sounds. No vocals or sound effects. Sparse opening, subtle middle lift, unresolved but calm tail for a 60–90 second loop.

### Cinderwatch — Iron March

Compose an instrumental theme for Cinderwatch, a working quarry and iron town whose people depend on the furnace. Let a muted low-string ostinato and measured hammered dulcimer suggest labor; restrained brass and a rough cello melody add dignity and frustration. It should feel industrious, communal, and burdened rather than villainous. Avoid industrial noise samples, metal impacts, and battle drums because gameplay SFX provide those. No vocals. 60–90 seconds, steady motion, soft loop/crossfade ending.

### Blackpine — Northern Wilds

Compose an instrumental forest-road theme for Blackpine, a northern woodland of watchposts, old trails, and uneasy neighbors. Use high string harmonics, solo wooden flute, low bowed strings, and a distant two-note horn call. Create alertness and scale without turning every moment into danger; let one warm phrase suggest a community trying to warn one another. No vocals, no animal or wind sound effects, no huge percussion. 60–90 seconds with a breathable loop ending.

### High Crown — Frostspine Observatory

Compose an instrumental high-altitude theme for the High Crown and Frostspine observatory. Use glassy bell tones, cold sustained strings, a lone horn, and widely spaced piano or harp notes. The feeling is wonder complicated by isolation: star charts, hard weather, and knowledge withheld for understandable reasons. Avoid sparkling magic clichés and constant high shimmer. No vocals or weather effects. Gradually reveal a humane melody beneath the chill; 60–90 seconds, quiet crossfade ending.

### Westreach — Broken Coast

Compose an instrumental coastal-road theme for Westreach, a wind-worn broken coast with ferries, manifests, and people waiting for ships. Use low strings in a rolling pulse, solo fiddle or reed, and soft harp-like notes that evoke a remembered harbor without imitating any existing sea shanty. Let hope and loss coexist. Avoid literal gulls, waves, or rope creaks; keep those for ambience. No vocals. 60–90 seconds, flowing dynamics, unobtrusive loop ending.

### Sunmere — Farmlands

Compose an instrumental theme for Sunmere's terraced farms and buried granary. Begin with warm plucked strings and a simple woodwind melody that feels seasonal and communal; introduce a minor turn and heavier cello as scarcity becomes visible, then return to cautious warmth. The region is beautiful and practical, not pastoral fantasy wallpaper. No lyrics, no harvest sound effects, no triumphant fanfare. 60–90 seconds, moderate tempo, loop/crossfade ending.

### Southwatch — Salt Coast

Compose an instrumental exploration theme for Southwatch, a salt-weathered coast of tide channels, old lighthouse routes, and contested names. Use low bowed strings, a restrained frame drum heartbeat, airy reed, and occasional high glass tones. The pulse may ebb and return like a tide, but do not use wave recordings or sound effects. Mood: watchful, weathered, compassionate. No vocals. 60–90 seconds with a gentle ending suitable for crossfade.

### Crownscar — Ashen Reach

Compose a restrained story-region theme for Crownscar, an administrative district scarred by fire and a history of erased households. Use a low string ensemble, muted brass, a distant bell interval, and a fragile solo voice-like woodwind (instrumental only). Make the music feel like facing public responsibility, not exploring a generic evil fortress. Grow toward a difficult question, then withhold easy resolution. No choir words, percussion spectacle, or sound effects. 60–90 seconds, quiet tail for a dialogue transition.

### Vesper Strand — Saltglass Coast

Compose an instrumental late-game theme for Vesper Strand, a saltglass coast where separated witnesses build a shared refrain. Begin with isolated glassy tones and a cautious solo melody; let strings, warm low woodwinds, and a restrained horn gradually join without becoming triumphant. It should suggest trust assembled by choice, remembrance with consent, and the possibility of repair. No vocals or sound effects. 60–90 seconds, emotional but contained, soft loop/crossfade ending.

## Non-region cues

- **Combat layer:** short original orchestral action cue that can sit over any region: clear pulse, hand percussion and low strings, a rising three-note motif, no full-cadence ending, no constant maximum intensity. Keep an exploration-to-combat version that adds percussion/brass without changing the harmonic identity.
- **Opening scene:** a composed 45–75 second cinematic piece: sparse bell, intimate strings, one human melody, a single orchestral swell around the reveal, then leave silence for the first controllable moment.
- **Vaelor:** a character theme with a credible protective instinct and coercive certainty in the same melody. Begin with dignified low brass, expose the theme's flaw through a dissonant interval, and avoid cartoon-villain cues.
- **Heartfire / ending:** a quiet choice cue that can branch into three compatible endings. The shared motif should remain recognizable, but instrumentation and final harmony change with the player's decision. Do not resolve the mystery through sound alone.

## Integration and review gate

Before importing a generated file, keep an untouched source copy outside the runtime audio folder, record its generation prompt/date/export format and applicable terms, then check it by ear at low volume and on laptop speakers. Confirm no voice-like artifacts, clipped transients, obvious loop seam, sudden loudness jump, or conflict with dialogue. Convert to the game's supported WAV format only after listening. Track-level review is required before replacing existing `music_*.wav` assets; the present tracks already provide regional coverage, so compare before swapping.
