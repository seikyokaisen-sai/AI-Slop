# World, Environment, Traversal and Art/Audio Production Plan (v142)

**Status:** Pre-production plan only. Proposed terrain, settlements, mega-structures, underground places, transport, art, animation, VFX, SFX, and VO below are not completed game content. Use `story_canon_v97.md`, `production_baseline_v142.md`, `world_atlas_biome_and_quest_plan_v142.md`, and `biome_music_prompt_pack_v142.md` together. If a later map or mission exposes a conflict, revise the plan deliberately before implementation.

## 1. World scale and naming

The current production target is **20–25 km² of connected traversable land**, with later offshore additions only if the finished base map supports them. A roughly **5 km by 4.5 km irregular envelope** is a planning shape, not a rectangle to fill with empty terrain. The playable prototype is still about 0.375 km²; do not imply that the full map is present.

Keep geography names at three different scales:

- A **region** is a human and political territory: Blackpine, Greyfen, Westreach, Sunmere, Cinderwatch, and so on.
- A **biome** is an ecological/visual/sound zone: fir forest, peat mire, chalk downs, salt cliff, snowline, or the proposed Briar March transition belt.
- A **settlement and district** are inhabited places inside or between regions: Valdris, Thatchmere, Gullwatch's Ropewalk, a work hamlet, a market quarter, or a mine camp.

The trip from Blackpine to Greyfen crosses the proposed **Briar March**, with a settlement and working crossing; the trip from Cinderwatch toward Sunmere crosses the proposed **Embergrass Reach**; the trip from the Ashen Vale toward Westreach crosses the proposed **Sable Downs**. These spaces must have their own ground, weather, plants, structures, inhabitants, ambient sound, local stories, and optional route discoveries. They cannot be a thin strip of differently tinted grass or blank mileage.

The complete proposed biome list and identity map live in `world_atlas_biome_and_quest_plan_v142.md`. This file defines how to build that map without flattening its terrain or overwhelming the laptop.

## 2. Terrain shape and route graph

### Regional landform plan

Build an irregular island-continent shaped by coasts, river basins, ridges, watersheds, old infrastructure, and weather exposure. Give each region a physical reason to sit where it does:

- **Ashen Vale:** a shallow river valley and farm apron protected by low ridges; the mill road, channel, bell frame, and village well form the prologue's small navigational center.
- **Briar March:** a lower watershed, alder breaks, peat shelves, floodplain, and drier winter road. Routes alternate between raised causeways, ferry, and bracken uplands.
- **Blackpine:** steep fir valleys and branching ridgelines; watch posts occupy lines of sight while root hollows and charcoal roads give cover.
- **Greyfen:** a broad low basin cut by distributaries and flood shelves. Raised lanes, stilt homes, and sluices follow believable high ground; dry routes emerge when water falls.
- **Cinderwatch / Ironroot:** a shale escarpment with quarry benches, ore rails, mine mouths, and lower work terraces. Height changes connect the city; they are not decoration around a flat plane.
- **Embergrass Reach / Sunmere:** dry open ground feeds terraced agriculture. The aqueduct follows contours, crosses the low road at visible spans, and descends into irrigation courts.
- **Westreach:** sea cliffs protect a working harbor and ropewalk. Gullwatch climbs from the tide stairs toward the signal tower and upper wall.
- **Southwatch:** storm shoreline with reef flats, an elevated seawall, cliff stairs, and tide caves. Tide level changes which route is safe.
- **High Crown / Frostspine:** mountain passes, snow shelves, avalanche fans, and slate bridges lead to the observatory. Wind exposure and snow depth shape buildings and routes.
- **Crownscar:** a burnt administrative basin on the old road, with broad view lines interrupted by ash ridges, collapsed canals, and census structures.
- **Vesper Strand:** a separate late-game coast reached by a causeway/ferry route after the First Door changes navigation. Its warm springs and saltglass flats explain its small refuge settlements.

### Height and terrain rules

- Use a hand-authored elevation plan before making terrain meshes: coastline shelves, riverbeds, hill saddles, ridges, cliff paths, pass height, and settlement plateaus. Gameplay routes follow plausible grades; do not use random noise as a substitute for landform design.
- Terrain height, visible surface, collision, water surface, and navigation boundaries must derive from the same authored source. No floating props or water sheets, no walkable-looking slope with no collider, no invisible pit at a shoreline, and no height mismatch when sector seams meet.
- Create natural terrain transitions with material and vegetation bands: marsh sediment rises to bracken, bracken to fir, shale to thin grass, and dry grass to cultivated terrace. Blend by height, moisture, and region rule rather than painting one abrupt color line.
- Preserve some quiet ridges and valleys for silhouette, pacing, and music. A quieter space still has readable path logic, weather, and at least one optional point of interest or wildlife clue; it does not need a quest icon every few metres.
- Build distant skyline meshes separately from near collision geometry. Use fog/haze to make distance legible and hide streaming edges, never to conceal missing near terrain or hide route blockers.

### Travel rhythm and distance

Major hubs should take several minutes to reach on foot for a first-time player. A long corridor can contain a far landmark, a working stop, one authored event or environmental clue, and an optional route, separated by stretches where footsteps, weather, and music can breathe. Avoid exact repeated spacing such as a ruin every fixed distance. Use route curves, elevation and sightlines so two settlements cannot be seen as adjacent blocks on a flat plane.

Plan hubs along a connected route graph with meaningful alternatives: road, ridge path, ferry, lift, culvert, or later-discovered pass. A shortcut becomes available only after the player reads or traverses its obstacle once, unless story geography makes first-time access plausible. Locked routes need a visible, understandable cause (flood, collapsed pass, dangerous signal, guardian, tide window, chapter authority), and a journal explanation. Do not use invisible story walls.

## 3. Sector and performance strategy

### Build the map as authored sectors

- A planning envelope near 5 km × 4.5 km implies roughly 10 × 9 cells if using the existing 512 m ownership groundwork. This is a map-design estimate, **not** a commitment to load or simulate 90 detailed scenes.
- Before authoring all routes, demonstrate one full corridor as separately owned sectors, with stable IDs for terrain, quest flags, doors, NPC choices, pickups, discoveries, atlas state, music, and world changes.
- Load detailed collision and props only close to the player. Keep one or two neighboring sectors at reduced detail and use simple horizon terrain, skyline silhouettes, and fog beyond them. Active combat and NPC routines stay close.
- Persist world facts independently of sector nodes. Unloading a district must not respawn a recovered clue, forget a key choice, or erase an NPC consequence.
- Profile on the actual laptop before fixing final sector size, actor caps, texture memory, view distance, mount speed, or particle limits. The user has asked for low-end playability; no throughput claim is valid until measured there.

### Low-cost density

Use pooled modular architecture, repeated material atlases, prop variation, occlusion by turns and elevation, and small active actor groups. Distant animals can be silhouettes or sounds; they do not need full AI. Interior detail is built or activated when entered, not simulated while it is kilometres away. Draw calls, material count, transparent overdraw, skeletal actors, and audio decoding all receive budgets after the first vertical slice.

## 4. Settlement architecture and building library

### Scale hierarchy

Valdris remains a village, Thatchmere a work hamlet, Greyfen and Sunmere substantial towns, Southwatch a compact port, and Vesper a small refuge. **Gullwatch and Cinderwatch are cities**, each with several connected districts and more than a single landmark street. A city must contain civic, residential, work, market/service, and traversal spaces that the player can navigate and revisit. District boundaries should be visible in grade, paving, roofline, materials, occupation, sound, and lighting.

The current build is not yet a complete city. Do not call a city complete until its street graph, district set, skyline, interiors, population routines, work cycle, services, story interactions, collision pass, and visual review all exist.

### Regional building language

| Region/biome | Main building types | Material and layout logic |
|---|---|---|
| Ashen Vale / Valdris | Farm cottages, mill, barn, well, village hall, shrine, small inn, bridge shelters | Dark timber, fieldstone, patched slate, water channels, slightly irregular plots, work yards behind homes |
| Briar March / Thatchmere | Ferry huts, raised homes, reed sheds, peat store, toll house, bridge keeper's room, market awnings | Alder/coppiced timber, peat roof, plinths above flood marks, boardwalk network, dry high road |
| Blackpine | Watch huts, charcoal kilns, resin sheds, hunter shelters, root shrines, signal posts | Fir frame, dark resin wood, stone footings, narrow clearings, sightline spacing and wind breaks |
| Greyfen | Stilt homes, reed market, sluice workshops, ferry stations, raised archive, chapel remains | Reed mat, water-resistant timber, peat brick, elevated walk loops; buildings cluster around high ground rather than a grid |
| Cinderwatch / Ironroot | Worker terraces, foundry rows, quarry winches, smithies, counting offices, bunkhouses, lift stations | Soot brick, shale, iron braces, vent stacks, tiered streets linked by stairs and lift cages |
| Embergrass / Sunmere | Canal-side homes, seed exchange, granary, irrigation court, roadside inns, farmsteads | Slagstone and warm plaster, terraced walls, shade cloth, water channels that visibly divide fields |
| Sable Downs / Merecross | Coach yard, toll ruin, shrines, roadsteads, stone shelters, windmills | Chalk and basalt, low wind-sheltered walls, open yard, roadside visibility and distance markers |
| Westreach / Gullwatch | Dry dock, warehouses, ropewalk, tide market, barracks, shipwrights, harbor inn, signal stations | Salt-stained timber, cliff stone, ropes, cranes, close lanes that rise from water to upper wall |
| Southwatch | Net lofts, salt houses, storm shelters, fish stairs, lighthouse stores, boat repair sheds | Salt-worn stone, tarred timber, roof ties, compact vertical construction with flood exits |
| High Crown / Frostspine | Observatory, pass inn, winter store, avalanche shelter, bridge keeper's post | Slate, thick doors, enclosed walkways, low windows, roof geometry that sheds snow |
| Crownscar | Counting offices, petition court, barracks, registries, census halls, abandoned apartments | Civic stone and brick, monumental but human-scale door/counter proportions, neglected repairs, later refuge conversions |
| Vesper | Listening house, spring house, tide shelter, common kitchen, guest rooms | Pale warm stone, saltglass, low wind screens, shared access and communal key customs |

### Enterable building policy

Every prominent building must explain itself visually, even if it is not enterable. Give enterable places a person, service, clue, activity, shortcut, rest point, or story purpose. Core hubs need enough interiors to feel inhabited (inns, shops, civic/work sites, and signature homes). Not every anonymous background cottage needs a full bespoke interior; it may have a lit window, reachable porch, visible interior dressing, resident routine, and a clear locked-door response. Do not create an open door that sends the player to a blank box.

Use a small set of modular exterior kits per climate, then change roof pitch, foundation, facade, trim, signs, shutters, repairs, additions, and local materials. Important buildings get unique silhouettes and silhouettes must read at distance. Ground and exterior stairs remain solid; doors have safe interaction volumes and cannot trap or immediately re-trigger Kael.

## 5. Mega-structures and interiors

Mega-structures are civic machines, not oversize props. Each should connect at least three layers of play: silhouette/navigation, a working or social function, and a story/traversal interior.

### Gullwatch — Nine-Lantern Signal Tower

- **Exterior:** stepped cliff foundation, beacon gallery, counterweight hoist, lightning rods, visible light shutters. Its light must be legible from the outer harbor road.
- **Interior route:** lower salt store → keeper's room → counterweight chamber → lantern stair → shutter gallery → roof platform.
- **Play:** climb and operate shutters while the tide moves; inspect the signal log; an alternate rope-lift route helps return trips. The Blank Census arc changes which light pattern is trusted.

### Cinderwatch — Chainlift and Quarry Galleries

- **Exterior:** multiple ore cages, counterweight stacks, worn platforms, ore rails, vent stack. Visible movement grounds the industrial city skyline.
- **Interior route:** worker platform → loading floor → chain tension gallery → lift cage → upper quarry switchback → guild hearth. Deep galleries connect only when story-safe.
- **Play:** time a crossing, change a lift route, rescue a trapped worker, compare actual shift wear to the written rota. The lift continues serving workers after the quest choice.

### Greyfen — Sluice Ring and Raised Archive

- **Exterior:** channels and locks encircle a set of dry, connected neighborhoods. Water levels affect lower and upper routes visibly.
- **Interior route:** flood court → maintenance catwalk → sluice chamber → archive ramp → dry record room → chapel basement. Each route has a readable waterline and exit.
- **Play:** player actions alter which path stays dry and who can reach the archive. The archive stores evidence with access controlled by residents, not a loot key.

### Sunmere — Seven-Span Aqueduct and Seed Vault

- **Exterior:** aqueduct spans terrain contours and carries water through visible settling pools. The seed vault is a protected civic building with service access rather than a hidden treasure chest.
- **Interior route:** water court → tower inspection stair → aqueduct walkway → settling chamber → seed exchange → vault consultation room. Reaching the archive does not grant ownership of its stock.
- **Play:** change a channel schedule; the player must confront competing uses. Roof/terrace traversal gives a view and alternate route.

### High Crown — Crown Orrery

- **Exterior/interior:** ridge observatory, slate bridge, instrument dome, staff quarters, chart room, and the Starless Vault below.
- **Play:** the instrument still works while the official chart conflicts with its observation. The player inspects calibration, marks, and archived readings; no single puzzle proves the supernatural answer.

### Crownscar — Census Spire and Counting Galleries

- **Exterior/interior:** public approach, petition court, counting hall, record vaults, staff stairs, administrative undercroft, and a later refuge room.
- **Play:** explore where names were received, categorized, and removed. The route includes testimony, altered signage, and physical workflow, not only combat. Aldric's responsibility remains explicit.

### Underground scope

The game should have several distinct below-ground places: the Veyron cellar, the Cinderwatch Underfurnace, Greyfen's drowned chapel basement, a Crownscar undercroft, a Frostspine vault, and regional lairs/ruins. Keep these readable and connected to their surface structures, ventilation, water, labor, or historical use.

An optional **Underwake** settlement beneath Cinderwatch is a candidate, not locked canon: a living workers' refuge grown inside disused ventilation galleries after a mine collapse. It would be a compact undercity of workshops, sleeping alcoves, a meeting platform, and a shared water source, not an ancient hidden empire or a new people who explain the Heartfire. It belongs only if the vertical slice can show its surface access, air/water logic, residents' independent problem, and meaningful route/reward. If implementation or story budget cannot support that, keep it to one inhabited chamber rather than implying a full city.

No dungeon exists solely to pad the map. Each has an entry reason, understandable route, environmental grammar, encounter role, at least one discovery or choice, and aftermath/reward. Secret doors should be inferred from building logic or evidence, not pixel hunting.

## 6. Travel and mounts

### Core travel

- Foot travel, running, jumping, dodging, climbing authored ladders/routes, swimming or wading where terrain supports it, ferries, and working lifts form the first release movement language.
- A **ground mount** (horse-like animal) is the primary long-distance speed option. It should have clean mount/dismount, turning, idle, travel, obstacle response, combat-safe behavior, and stable collision. It has stamina if balancing requires it, but no hunger, injury, stable tax, or upkeep chore.
- Mount access comes through a named handler/quest or a clear stable, after the player learns basic foot routes. Early chapters must remain completable without the mount. In dense towns, mounting is disabled near crowded interiors and automatically dismounts only at readable barriers.
- **No fast travel:** do not add a map command, menu option, or node-to-node teleport between settlements, even after routes are discovered. The player traverses the world in real time on foot, mount, or a physical transport route.
- Ferries, public carriages, bridges, and chainlifts are embodied routes: show boarding/operation, movement through the landscape, arrival, and reliable control handoff. They can make a route safer or easier but cannot silently skip geography. Keep journey duration, camera control/comfort, dismount, and save recovery clear; never force a one-way ride that traps the player.
- Earned convenience comes from improved roads, opened gates, maintained bridges, safe shelters, route knowledge, mount access, and working lift/ferry services. Return trips should be more legible and less hazardous when the world changes, while remaining traversable.
- A **limited glide mount** or wind-glider is a late optional unlock if vertical gameplay and performance work. It can cross gaps and descend from ridges but cannot fly freely over gates, oceans, dungeons, or the whole map. Full aerial flight is not a first-release requirement because it bypasses route design and streaming boundaries.

### Travel content

Long journeys use road signs, cairns, skyline, animal tracks, weather, roadside shrines, abandoned work, patrols, tolls, and overheard conversations as guidance. A few routes can be hazardous at certain weather/tide conditions, but present a second route, a local warning, or an earned tool. Mount trials, courier jobs, watch routes, ferry work, and field tracking are authored activities tied to local characters and rewards; do not make each a repeatable grind board.

## 7. Character and creature presentation pipeline

### Scale and model style

Fix a shared human scale before city art: adult actors average about 1.7–1.8 m; doorways, ceilings, work counters, stair rise, furniture, mount saddles, camera framing, weapon reach, and hitboxes use the same convention. Kael is a white-haired, slender young man with a distinctive face, hair silhouette, travel layers, and later armor that remains recognizably his. Preserve his proportions across equipment.

Use an authored early-2000s 3D fantasy style: controlled polygon silhouettes, hand-placed readable detail, tileable materials with unique roughness/color treatment, simple but intentional lighting, restrained texture wear, and strong regional color. Avoid realistic scans, featureless Roblox-like cubes, giant heads/hands, shiny plastic, and repeated identical houses.

### Models, rigs, and animations

- **Unique models:** Kael, Mira, Aldric, Rook, Vaelor, Marden, Nessa, Elowen, Tavin, major witnesses, principal villains, and every story boss. Distinguish by face, silhouette, clothing, movement, palette, and prop.
- **Reusable cast pipeline:** background NPCs may share a body base and skeleton, but vary age, body type, face/hair, regional clothes, wear, job tool, voice set, idle and schedule. Reuse rigging; do not reuse the same visible head to represent named characters.
- **Creature pipeline:** each listed archetype needs a role, threat/temperament, attack tell, locomotion/idle, hit/death or retreat reaction, collision, loot source, and ecosystem reason. Major bosses receive a custom silhouette and mechanics even when sharing a base rig.
- **Animation foundation:** grounded idle (including breathing/weight shifts), walk/run, turn, stop/start, fall/land, hit-stun, knockback/recovery, dodge, guard/parry, light/heavy attacks, spell cast/aim/release, climb up/down, mount/dismount, talk/listen/interrupt, inspect/use, pickup/equip, open/close, carry/repair, victory/defeat, and aftermath. Major characters get signature gestures and relationship-specific reactions; story interactions animate the relevant hands/props instead of relying on dialogue text over a static pose. Boss phases get distinct anticipation, tells, recovery, stagger and resolution. Fauna get species-family idles, feeding/foraging, alert, flee/hide, defensive/attack, hit, and death/retreat where appropriate.
- **Rig and state coverage:** author a reusable body-state matrix and track which clips are shared, blended, or unique. Validate retargeting and animation transitions so weapon grip, hands, feet, gaze, shadow, collider, and camera agree. Named cast cannot reuse another named character's visible performance as a substitute for signature acting. Reactions must remain readable at gameplay distance, not only in close-up.
- **Creature AI and animation handshake:** behavior owns animation requests through stable states (idle/roam, notice, investigate, warn, pursue/stalk, attack wind-up/commit/recover, flee/retreat, return/home, hit, death/quest-resolution). Give each state its exit condition and collision/navigation recovery. Avoid AI switching clips every frame, snapping to the player, hitting before the tell completes, attacking through walls, or resuming hostility after a resolved quest state.
- Use root motion or in-place motion consistently per locomotion system. Foot planting, weapon contact, shadow, collider, and camera must agree. Cutscene pose and animation never leave a frozen character after the scene exits.

Before adding character counts, review a combat animation test room, one story conversation with meaningful prop handling, one NPC schedule transition, one fauna response chain, and a boss phase handoff. Record missing, broken, or reused clips in the animation ledger and reject “model present” as a completion criterion.

### Cinematics and scenes

Stage cinematics in playable spaces whenever the scene benefits from agency. Plan camera marks, target height, lens/FOV, eye line, blocking, focus handoff, lighting, audio cue, subtitle track, skip behavior, and gameplay return position on a scene sheet. Use short establishing shots, cutaways to evidence/gesture, and held silence rather than overlong exposition. Important choices return control cleanly. All scenes need skippable/replayable access or a Chronicle recap where practical.

## 8. Textures, lighting, VFX, and world interactions

### Materials and texture production

Create original tileable ground/stone/wood/fabric/metal/roof materials with controlled repetition and shared atlases. A base material may be reused, but each region changes weathering, trim, color, roof/stone type, and light response. Avoid a global tint as the substitute for biome art. Hero faces/clothing, story props, boss materials, and readable signs get more texel/detail budget than tiny background stones.

Textures should remain recognizable on the actual laptop display and not dissolve under fog. Use normal maps only where they improve readable surfaces; avoid expensive parallax or high-resolution material stacks. Use texture atlases for repeating modular kits and mipmaps for stability at distance. Document source/license for every external reference or asset and replace unlicensed placeholders before release.

### Lighting and atmosphere

Give each biome a calibrated ambient floor, dominant light direction, shadow color, fog distance and local palette. Ashen Vale warm hearth/dawn; Greyfen cool wet greens; Cinderwatch warm kilns against blue shale; Sunmere open golden light with hard terrace shadows; Westreach salt haze; Southwatch storm greens; Blackpine cool canopy with copper clearings; Frostspine pale blue slate; Crownscar cold ash; Vesper silver saltglass. These are targets, not a screen-wide filter.

Use day/night only if its schedule and missions are supported; do not let darkness make exploration unreadable. Weather can change ambience/visibility selectively: low fog near water, passing rain at coast, gusts at passes. Keep distant fog gradual and fade assets before visible clipping. Limit real-time local lights to named hearths, forges, beacons, spell moments, and interiors; bake/static-light most settlement surfaces.

### Effects and interaction

- **Combat VFX:** distinct school colors and shapes; low particle counts; clear attack origin, radius, travel, impact, duration, status, and end. Avoid screen-filling bloom, opaque smoke, or repeated confetti bursts.
- **World VFX:** ash drift, marsh motes, salt haze, snow, sparks, water spray and fireflies as sparse, bounded effects near camera. Stop or reduce particles when off-screen/far.
- **Reactive props:** bells, signal shutters, chains, lifts, sluices, doors, ladders, braziers, breakable or movable quest props have a clear animation/sound/flag change. Core paths remain reachable after a choice.
- **Sound cues:** every important interaction communicates in subtitles and sound where possible; mix environmental sound so it does not obscure dialogue, attack tells, or navigation.

## 9. Music, sound design and voice acting

Each biome needs an original exploration theme. Town, interior, boss, investigation, and cinematic cues should evolve from the same regional motif instead of becoming unrelated tracks. A boss gets its special theme/phase layer when the encounter merits it; sometimes silence, an altered ambient cue, or the region theme with one dissonance is stronger than a full boss track. The boss motif cannot decide whether the player should kill or release a guardian; that meaning comes from the scene.

Use the three established Ashen Crown motif concepts from `biome_music_prompt_pack_v142.md`: an unfinished question, the falling-fourth bell interval, and a two-note answer whose emotion changes with harmony and performance. Keep the music original; use high-level references only for emotional scale, never copied melody or recognizable arrangement. Crossfade at region boundaries and in/out of combat; layer only a few stems so low-end CPUs and laptop speakers can handle it.

SFX need regional surface and interior sets: footsteps by material, doors, ropes, lift chains, tide gates, metal, cloth, spell cast/impact/status, creature calls, armor, UI, menu, scene transitions, and quest-state reaction. Record/model these separately from music. Use randomized, volume/pitch-bounded variations without muddying tell timing.

Voice direction: each character receives an age/timbre/rhythm/emotional range, speech rate, breath/pause notes, and scene-level playable intent. Anger, fear, dry humor, guilt, care, hesitation, and relief should come through natural line reads; avoid every character sounding like a narrator. Time subtitles to delivery; provide subtitle size/background, speaker name, and optional voice volume. Never claim VO is implemented until generated or recorded performances are actually integrated and reviewed.

Use `biome_music_prompt_pack_v142.md` to generate candidate tracks through the authorized web music workflow only after the biome and story cue list is reviewed. Track provenance, prompts, dates, license/usage terms, revisions, mix level, loop points, and approved game export. Keep source files outside the runtime project until selected. A generator output is only a candidate, not a released asset.

## 10. Asset workflow and production roles

For every asset, record: unique ID, name, visual/story role, region/biome, source or author, license/attribution, texture/material needs, mesh scale, skeleton/animation requirement, collision, LOD/streaming class, file size, audio/VO dependencies, gameplay uses, test status, and approval.

External/free assets may inform or fill secondary roles only after license review and art-direction passes. Do not use commercial-marketplace previews or unlicensed models in a release build. Rework imported assets with consistent scale, palette, silhouettes, materials, collision, and naming. Hero characters, story bosses, unique city silhouettes, and signature props should be original or substantially authored to the project's identity.

Build in a vertical-slice order: ground/scale and path → regional material/lighting test → settlement kit and landmarks → collision and route → population/interaction → interior/quest → animation/scene → music/ambience/SFX → VFX → runtime/profile review. Do not decorate broken ground, height, or scale and call it polish.

## 11. Build priority and acceptance criteria

### P0: Pre-production setup (no mass map expansion)

1. Approve the region/biome/district atlas and city district boundaries.
2. Freeze a scale sheet, material palette sheet, route graph, terrain height sketch, landmark inventory, and asset register.
3. Set target-laptop measurements from current build and choose budgets for texture sizes, visible rigs, active wildlife, effects, and audio.
4. Establish save-safe content IDs and world-change triggers before assets reference them.

### P1: Vertical-slice world proof

Build one route from one city district through a fully distinct transition biome to a functioning settlement. Include terrain, elevation, water/bridge/road, close and distant landmark, one optional hidden path, NPC schedule/role, safe interior, one quest change, one fauna behavior, one boss or major encounter, a region-to-town music transition, SFX and one authored cutscene. Human-walk it and test collision at every step.

### P2: Hubs, cities and later regions

Complete one full city as a multi-district slice. Only after the user has reviewed it, apply the kit to the other city while retaining unique identity. Expand the routes and biome list in map order, not as disconnected test islands. Add undercity only after the surface Cinderwatch and Underfurnace routes work.

### Acceptance checklist per location

- Can a player identify region, biome, settlement, and likely destination from terrain and silhouettes without reading a UI label?
- Does topography explain the roads, water, buildings, and settlement location? Can one understand the local livelihood?
- Are paths, stairs, ladders, docks, water edges, doors, mounts, and fallback routes physically solid and accessible?
- Does the place have a cast member, routine, purpose, and a clue or activity? Does it change after at least one relevant story outcome?
- Do its ambient light, materials, plants, wildlife, weather and music feel distinct while matching the established motifs?
- Are building types and facades varied enough to avoid grid repetition? Do major structures offer useful interior or traversal space rather than empty volume?
- Are distant and near asset versions affordable, and are particles/lights/actors culled when not needed?
- Does it pass the user's laptop run, collision, save/restore, visual-scale, audio mix, and navigation checks?

## 12. Release boundaries

The must-build first release includes authored regions, distinct transition biomes, large multi-district Gullwatch and Cinderwatch, substantial towns, purposeful landmark structures, a limited number of deeply designed underground spaces, a ground mount, cohesive biome music/SFX/VO, readable environmental and combat VFX, and robust low-end rendering.

Optional later scope includes a fully explorable underground settlement (**Underwake**), a limited wind-glide mount, additional offshore islands, deeper time/weather simulation, and full interior access for every background house. These should be added only if they do not compromise the campaign, core city quality, laptop performance, save stability, or release finish. Any locked-door building must still look intentionally closed and have a plausible purpose.

## Related production plans

- `production_baseline_v142.md` — complete vision, systems, campaign, phases and definition of done.
- `world_atlas_biome_and_quest_plan_v142.md` — proposed biome identities, hub/district layouts, structures, story arcs, and boss concepts.
- `biome_music_prompt_pack_v142.md` — biome, town, scene, and boss prompt framework.
- `similar_games_systems_adaptation_v142.md` — researched mechanic inspirations and scope risks.
