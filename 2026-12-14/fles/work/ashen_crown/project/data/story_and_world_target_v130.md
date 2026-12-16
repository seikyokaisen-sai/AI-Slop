# Story and World Production Target — v130

This is the next production brief for the authored campaign and full map. The figures below are targets, not features already present in the current prototype. The original Heartfire, erased-census, ninth-household, and no-inherited-right canon remains binding unless a future revision replaces it deliberately.

## North star

The game should give players the freedom to wander, meet people, build a character, and make plans, while the main missions keep changing what they understand and what the world is willing to do. Dark fantasy is carried by people and places: a warm window left lit for someone who cannot remember home, a working town built around an unpaid debt, or a song that its singers may choose to keep private.

The benchmark is authored early-2000s 3D craft: readable silhouettes, textured facades, expressive animation, decisive camera work, distinct regional sound, memorable encounters, and missions built around action and consequence. Low-poly is an art direction, not an excuse for blockout graphics. The implementation should remain modest in render cost and active simulation so it runs on the player's laptop.

The world target is an irregular, naturally legible realm, not a square of biomes or a noise-covered acreage target. Let ridges divide watersheds, rivers and marshes shape routes, coasts form useful harbors and dangerous approaches, and settlements grow around crossings, work, protection, and trade. Fit the full campaign's regions and travel transitions into one geography before adding disconnected land. The spatial contract in `world_spatial_contract_v149.md` is the current map-layout target; it describes planned geography, not completed terrain.

## Full-map target and discovery

- Plan for roughly **20–25 km² of connected land** as the working target, with enough route variety and authored content to justify it. The present playable footprint is estimated around **0.4 km²** and is not close to that size.
- Keep one coherent landmass with coast, passes, bridges, valleys, marsh channels, ridgelines, and a few believable ferry or mount crossings. Towns should sit far enough apart to create travel stories.
- Use distance fog, atmospheric haze, ridges, treelines, storms, and skyline framing to hide distant detail cheaply. Fog should reveal silhouettes and travel goals; it should not conceal missing terrain or turn nearby roads into featureless voids.
- Gate the outer routes with understandable causes. Early travel establishes Valdris, Greyfen, and Cinderwatch. Four regional testimonies open the ash road to Crownscar. The seven-witness First Door changes the coastward route to Vesper Strand. The final approach opens only after the surviving witnesses confront what the record means.
- Give each travel stretch at least two forms of value: a character encounter, landmark, animal behavior, optional ruin, resource route, shortcut, threat, changing weather, or clue. Leave some quiet intervals for pace and music; do not fill every field with icons.
- Use streamed or sector-owned detail, low active NPC caps, simple distant silhouettes, reusable regional kits, and authored collision on reachable floors and structures. Dense nearby play should not require drawing or simulating the whole landmass.

### Travel scale that feels broad without becoming empty

Treat the present map as a blockout-scale prototype, not as a compressed representation of the finished realm. Keep the long-range target around 20–25 km² of land, built as an irregular connected realm roughly 5 km by 4.5 km before offshore additions, divided into streamed provinces, coast, passes, and later-revealed land. Separate major towns and city districts by real travel corridors; the current settlements should not remain clustered within a few hundred metres. Use mount roads, ferries, lifts, and earned return routes to make repeated trips convenient after the player has learned them.

### Biome, region, and settlement scale

Use three clear layers in maps, dialogue, codex, and production notes:

1. **Biome** describes ecology and atmosphere: ground, plants, weather, light, ambient sound, wildlife, and the materials people build with.
2. **Region** is the named political or cultural place where people share roads, history, and obligations. Blackpine and Greyfen are regions, not interchangeable labels for every acre between them.
3. **Settlement and district** describe inhabited hubs within a region. A major city needs multiple connected districts, useful side streets, civic and work spaces, interiors, and a recognizable skyline. A signboard and one landmark street do not make a whole city.

Major hubs should sit among named transitional biomes, rather than touching edge to edge or having empty fields pasted between them. For example, the road from Blackpine to Greyfen crosses the **Briar March**, a mixed bracken-and-peat belt with the working settlement of **Thatchmere**, an old toll road, a ferry landing, and evidence whose meaning changes after the player hears both regions' accounts. Briar March is a proposed production addition, not a currently playable area. Similar transition country should connect the western harbor to the Ashen Vale, Cinderwatch to Sunmere, and the northern forest to High Crown.

Make the large structures part of local life and story. Gullwatch's tide-signal tower should guide ships and hold a district-scale route; Cinderwatch's chain lift should move ore and workers up the escarpment; Greyfen's raised archive and sluice ring should make flood control playable; Sunmere's aqueduct and seed vault should govern who survives a bad harvest; High Crown's observatory should embody the altered sky record; Crownscar's census complex should show how administrative power became architecture. These are landmarks with interiors, routes, work, and consequences, not decorative scale props.

Make the ordinary route between major hubs long enough for a music and atmosphere change, with at least one authored stop or sightline along the way, then leave quiet stretches between those events. A first-time intercity journey should generally take several minutes on foot, with optional traversal reducing return trips. Keep most roadside rewards off the critical route so exploration feels chosen rather than noisy. Use a capital with distinct districts, multiple substantial regional towns, smaller work villages, and isolated ruins/forts; do not count a string of named biome markers as a large city.

The technical expansion should migrate regions into separately owned, save-safe sectors before the full distance is authored. Nearby sectors receive detailed collision, interiors, characters, wildlife and weather; sectors beyond them keep coarse terrain, fogged skyline landmarks and a small number of distant silhouettes. Never simulate every NPC or encounter across the map at once. The current project does not yet have this streaming architecture or this map scale.

## Revised roster and item targets

These are minimum production goals from the latest player direction, not completed counts:

- At least **50 distinct wildlife species**, with region-appropriate silhouettes, behavior, encounter distance, and field use. A differently tinted copy of the same hare does not count as a new species.
- At least **150 distinct combat enemy archetypes**, including bosses. A regional name/color swap does not count as a distinct archetype; a new silhouette, moveset, decision pattern, or meaningful encounter role does.
- At least **500 useful item records** across weapons, armor, accessories, consumables, crafting materials, quest items, and discoveries. Affix combinations can expand builds, but the game still needs authored signature rewards, lore, effects, and acquisition routes rather than a database padded with near-identical copies.
- Keep the roughly **100 main-mission / 150 regional-and-side-story** targets. Roster counts only have value when they support those places, stories, and build choices.

The current code contains **42 named fauna entries**; eight have imported textured, skinned models and the rest still use shared procedural silhouettes. The current encounter table has **130 region-labelled entries built from 13 base profiles**, plus authored guardians; those 130 rows are not 130 unique creature designs. The item catalog has **567 records when affix-generated variants and base records are counted**, but that total is not the same as 567 bespoke visual assets or fully implemented reward routes. Keep those gaps explicit in progress reports.

### Region identity map

| Region | Landscape and built form | Story pressure and signature play |
| --- | --- | --- |
| Valdris / Ashen Vale | Wind-bent farm lanes, dark timber, village stone, mill channels, bell frames | The unlisted living; opening chapters and the missing-census mystery |
| Greyfen | Raised boardwalks, reed courts, peat roofs, drowned chapel and sluices | Who may publish a name; flood routes, archive exploration, night water |
| Cinderwatch | Quarry shelves, lift towers, soot brick, forge vents, shift yards | Debt, dangerous work, and the three knocks under the mountain |
| Blackpine | Fir valleys, watch posts, root hollows, old signal roads | A warning that can protect the valley or expose its homes |
| Westreach | Salt cliffs, harbor streets, ropewalks, signal forts, ferry slips | A ship's missing passengers and the risk of making survivors visible |
| Sunmere | Terraced fields, irrigation lines, granaries, roadside shrines | A failed harvest and who controls water, seed, and the old levy |
| Southwatch | Windward sea walls, tide caves, salt houses, fishing stairs | Drowned transports, testimony, navigation and the cost of public truth |
| High Crown / Frostspine | Observatory ridges, snow passes, slate bridges, starless vaults | The official sky chart and the original winter pact |
| Crownscar | Burnt royal road, abandoned administrative district, sealed record halls | The public machinery that erased people and the first evidence against it |
| Vesper Strand | Saltglass coast, tide causeway, listening rooms, wind-worn homes | Two singers, one refrain, and the right to leave a voice alone |

## Main story: playable mission quality

The campaign target remains about 100 substantial main missions, with roughly 150 regional and side stories as a planning range. These numbers only count when missions change knowledge, relationships, access, tactics, or a place. They do not count repeated errands or collectible checklists. Break chapters into compact, playable missions with strong starts and exits; the roughly 100-hour completionist target is earned by authored play and optional discovery, never by making the required story slow. See `playtime_scope_v138.md`.

Every main mission needs a concrete situation. A strong mission combines several of: character hook, travel or infiltration, investigation, a mechanical or spatial problem, a fight with a readable reversal, a negotiation, a choice, a cinematic reaction, and a visible aftermath. The player should leave with a new theory, a changed relationship, an unlocked route, a new tool, or a town that now behaves differently.

### Quest quality bar — no chores disguised as stories

Never make a required story or substantial side quest consist only of collecting a fixed number of ordinary objects and returning them. "Find five eggs," "bring back three tallies," or "deliver these fragments" is not a complete quest, even if the destination has dialogue. Gathering can support a larger story, but the player must also investigate, navigate, negotiate, take a risk, solve a place-based problem, confront a changed situation, or make a consequential choice. Do not pad playtime with repetition or marker-clearing.

Every substantial quest should establish a person with a specific need, a concrete obstacle, and a reason this situation cannot be solved by a quick errand. Its gameplay should reveal or change something: conflicting testimony, a route that behaves differently, an unfolding threat, a character acting independently, a cost the player must weigh, or a place that visibly changes. Resolve the situation with an earned outcome and let later dialogue, access, routines, or world state acknowledge it. If the task has no meaningful turn or consequence, keep it as optional resource gathering or remove it.

Before calling a quest complete, review it without its title or reward: can a player describe what was at stake, what they did beyond collecting, what changed their understanding, and what remains different afterward? If not, rewrite the quest rather than adding more pickups.

### Novel-quality scene and dialogue bar

Build on the established Heartfire, erased census, nine-household refusal, Kael, Mira, Aldric and Vaelor plot. Preserve its facts and moral tension while deepening the relationships, regional cast and reveals. Write scenes with the care of a strong character novel: each speaker enters with something they want, something they fear the others will learn, and a way of speaking that belongs to them. A scene should turn because someone acts, refuses, misreads a clue, or makes a costly choice; people should not stand in place explaining history they already know.

Keep prose grounded in what the player can see, hear, touch, or infer: a bell rope fastened from the wrong side, a damp page whose ink survives only under a thumb, a witness who cannot finish a name. Let place, gesture, timing and silence carry emotional weight. Keep dialogue specific and speakable, with interruptions, evasions, dry humor, anger held back, and affection that slips out despite the speaker. Use longer descriptive writing in journals, letters, memory scenes and chapter transitions; keep interactive lines clear enough to follow during play.

Plant clues with more than one plausible reading, then let later evidence revise a theory without making earlier scenes feel like a trick. Character growth should accumulate across visits: someone remembers an earlier choice, has acted while Kael was away, disagrees for a personal reason, and bears a visible consequence. Use the ensemble—Mira, Aldric, Elowen, Rook, Nessa, Bram, Tomas, regional witnesses and Vaelor—as people whose needs collide, not as a row of separate quest dispensers. Keep the writing original and do not imitate a particular novelist or game's dialogue.

### Opening chapter revision: **Names in the Ash**

The opening should end with control in the player's hands, but make the playable goal more than defeating one enemy and touching one seal. Keep the village bell, Kael's missing census entry, Mira's guarded help, and the old mill. Add the following authored beats as implementation targets:

1. **The Bell Has No Hand** — A short, skippable in-engine prologue opens on a bell ringing without a pull. Nessa's remembered version contradicts the official register. Mira finds Kael standing in the ash with no entry in the village census. The opening ends by giving the player control in Valdris, with a personal question rather than a lore lecture.
2. **A Courier's Mark** — At the well, Mira asks Kael to help identify a dispatched record tube that returned without its courier. The choice to trust or challenge her shapes tone and later dialogue; it does not lock the player out of the investigation.
3. **The Road That Forgets** — Follow a dragged handcart and mismatched prints through the east road. A broken wheel, fresh ash in a rain rut, and a resident who remembers the courier's laugh but not their face establish evidence without a three-item pickup checklist. Small route options let players reach the mill by the channel bank or the exposed road.
4. **A Voice at the Window** — The mill's waterwheel turns against the stream. The Hollowborn repeats the courier's last route and mistakes Kael for someone it once knew. Its combat teaches attack wind-ups, guard, dodge, and a story-specific interruption. A clean fight is possible; reading the mill and using the bell-thread gives a safer opening.
5. **The Mill Keeps Score** — Enter a real mill interior. Work the jammed wheel and grain lift to reveal the courier's sealed delivery without turning the task into a key hunt. The player can read the seal before or after calming the breach; evidence changes Mira's explanation.
6. **What the Seal Shows** — An embodied memory scene shows a royal procession, a hurried census correction, and one person refusing to sign. It does not prove that the Heartfire is conscious or that the winter ward was unnecessary. The player chooses whether to let the memory finish or break away early; both routes keep the core mystery while changing what Kael tells Mira.
7. **The Names at Supper** — Return to Valdris through a village already reacting to the mill. Tomas, Bram, Nessa, and Elowen each recognize a different physical detail. The player decides whether to give the recovered record to Mira, Elowen, or the public memorial. Each choice changes who approaches Kael next and where the clue is preserved.
8. **Before the Road Opens** — Mira admits she had been searching for her missing younger brother and saw the same courier mark on his last message. Aldric refuses to call the event a Crown plot until he sees the original record. The chapter closes on a dawn departure plan and opens both first regional roads; it ends on a character problem, not a sudden lore dump.

The current prototype does **not** yet contain this full eight-mission opening or mill interior. Its existing opening cinematic, Mira choice, Hollowborn encounter, and memory-seal interaction are foundations to revise, not evidence that this target is already implemented.

### Longer campaign spine

Keep the original 25-mission seed as a set of story situations, then develop each into authored multi-mission arcs. The broad progression is:

1. **Names in the Ash** — establish Kael, Mira, the village, the first erased record, and the cost of treating a family name as proof of authority.
2. **The Cost of Keeping** — Greyfen and Cinderwatch show that preserving records, paying people, and reopening dangerous industry cannot all be decided by one outsider.
3. **The Broken Reach** — Westreach and Sunmere widen the conflict to ships, food, labor, and the regional machinery that makes disappearance look administratively ordinary.
4. **The Last Watch** — Blackpine makes the player use a signal under pressure; restoring it protects one route while exposing another.
5. **The Salt Witnesses** — Southwatch reveals a transported list of the first sacrifices, but its survivors contest who may hear the testimony.
6. **The Missing Star** — High Crown reveals that the royal sky chart was altered around a real absence; the Starless Vault's custodian has reasons to defend the lie.
7. **Crownscar** — the administrative center reveals Aldric's own handwriting in the purge margin. His confession gives him a chance to testify, not absolution.
8. **The White Pass** — weather, pursuit, and a contested reliquary put Vaelor's fear of the coming winter in front of the player before his final offer.
9. **The Hollow Court** — some Hollowborn retain enough personhood to ask to be left in peace. A boss encounter can be resolved by combat, recognition, or a costly release depending on discoveries.
10. **The Ashen Crown** — witnesses from regions whose people were actually helped determine who can reach the final council. Vaelor offers Kael authority and a controlled sacrifice. The ending resolves the human conflict, but evidence leaves room to debate the Heartfire's nature.

Do not secretly make every regional leader an agent of Vaelor. Give each crisis its own cause, local responsibility, and human afterlife. The central mystery connects these stories through policy, infrastructure, copied language, old songs, and contradictory evidence.

## Cast and performance rules

- Kael's white-haired courier silhouette stays lean and readable. His arc is from obedience to witness; ancestry explains access to evidence but never gives him title or ownership.
- Mira is a skilled thief who protects her younger brother. She is funny and capable as well as guarded. Give her scenes where she acts on her own plan and can disagree with the player without becoming a quest marker.
- Aldric is culpable even when he is useful. Make him face people harmed by his choices.
- Vaelor is calm, persuasive, and afraid of the winter that will follow a failed ward. The player should understand his fear before confronting what he has chosen to do with other people's lives.
- Important NPCs need signature poses, animation clips, movement timing, costume materials, facial details, and a prop tied to a want or contradiction. Reuse base rigs only when their motion and silhouette still fit.
- Cinematics should use deliberate blocking, close and wide shots, readable eye lines, staged actor gestures, sound cues, and time for a reaction. Subtitles stay available, scenes stay skippable, and control is restored reliably.
- Spoken lines, when produced, need distinct emotional direction and natural pause/breath timing; keep subtitles for every line. Do not ship a single generic system voice as if it were a cast. Until licensable natural performances are available, use strong subtitled dialogue and character animation rather than placeholder voice babble.

## Ensemble rule: characters carry the campaign together

Mira is the clearest character in the current opening slice, so she can easily feel like the only important person. That is a prototype imbalance, not the intended final cast. Keep her a co-lead, but rotate mission ownership and give the supporting cast decisions, conflicts, and later consequences that intersect the main mystery.

| Character / group | Own goal and contradiction | How they change a main-story mission |
| --- | --- | --- |
| Mira | Find her missing younger brother; distrust records while relying on stolen information | Plans routes without Kael, withholds evidence when she fears it will endanger him, and sometimes returns with consequences the player must face. Her arc also changes her trust in people beyond her family. |
| Aldric | Testify to the purge he chose to enable; repair harm without asking for absolution | His tactical knowledge can open a route, but the people he harmed decide whether he may accompany them. Later testimony changes how a Crownscar mission begins. |
| Elowen | Restore context to memories; learn that a recovered memory still belongs to the person who remembers it | Offers a noncombat interpretation of a Hollowborn or ward, then challenges the player when restoration would expose someone without consent. |
| Magistrate Ysabet Rook | Keep families safe using public law while knowing that a public record can endanger them | Reappears when the player must protect witnesses and choose who controls a census copy; she can oppose Kael with a defensible argument. |
| Hesta, Dain, and Orin | Hear the mountain's danger, keep workers alive, and settle wages already owed | Their disagreement changes how the player approaches the lift and Underfurnace. The choice changes worker routines and the arrival scene on a return visit. |
| Cael and Sable | Decide whether the watch's warning should be broadcast after its last signal exposed the homes it meant to protect | Make the player choose a route and signal under pursuit; the answer changes who has been warned and who is now at risk. |
| Nessa, Bram, and Tomas | Preserve a village story, remember physical evidence, and recognize the person left inside a Hollowborn | Each supplies different evidence during the opening aftermath. None can simply confirm the whole mystery alone. |
| Lysa, Old Fen, and Pella | Keep family testimony without turning a private memory into a permanent state record | Their dispute changes who can use the Greyfen archive and whether an optional route exposes the families. |
| Vaelor | Prevent a real ward failure; preserve his power to choose who pays for it | Appears in encounters, messages, and evidence before the finale so the player understands his fear and sees the human cost of his policy before fighting him. |

For each major chapter, assign a lead character, a character who disagrees, and a local person whose life changes after the mission. Give at least two missions in each large arc a character's independent plan that proceeds while Kael is elsewhere. Bring important characters back in later regions through believable travel, messages, or changed local circumstances; do not move everyone into one convenient final party. The campaign can rotate a temporary companion for a mission, but their tactical help must express their personality and goal, not reduce them to a combat buff.

### Relationships that carry the plot

Build recurring pairings so the cast feels like people with history, not a list of standalone quest givers. Their disagreements should change the mission's approach or aftermath:

- **Mira and Aldric:** Mira recognizes the language of orders because it once kept her family quiet. She makes Aldric name his choices plainly; he cannot win her trust with training or protection.
- **Elowen and Aldric:** She believes a damaged memory may still be a person; he fears another breach will cost the living. Each can point to a real harm the other is willing to overlook.
- **Mira and Rook:** Mira steals information to keep people out of the census; Rook once believed a public record could protect them. They can work together only after each admits what their method has endangered.
- **Nessa, Bram and Tomas:** Nessa's inherited story, Bram's physical inspection and Tomas's memory of a familiar laugh contradict each other in useful ways. Their combined account should start an investigation, not conveniently solve it.
- **Aldric and Vaelor:** Vaelor supplied the winter argument; Aldric supplied the names. Their reunion must keep those responsibilities separate, even when both describe the same fear.
- **Mira and her brother:** He has his own interpretation of their family, their risks and the Crown's protection. His rescue must not turn him into a reward that resolves Mira's arc; he may refuse the choice she expected him to make.

Let the player witness at least one scene where each pair disagrees before the main mission asks them to act together. On a return visit or later chapter, show one changed habit, line, or decision caused by what they went through. A close friendship or reconciliation must be earned through scene work and consequences.

The current build has meaningful regional chains for several names above, but most of this recurring main-campaign ensemble is still a plan. Future implementation should give each character at least one decisive action, one changed relationship, one visible consequence, and one later callback before counting them as fully realized.

## Build order and completion gate

1. Stabilize player movement, ground/structure collision, and the opening's interaction loop.
2. Finish Valdris's enterable mill and the revised opening mission beats; verify each route, fight, conversation, choice, interruption, and save reload.
3. Make every discipline's skill tree purchasable and mechanically distinct; show prerequisites, cost, learned state, and effect in the journal and at Aldric.
4. Finish regional architecture and key character/animal/boss models with rigs, animations, audio cues, and collision where needed.
5. Expand the connected world in sectorized regional batches; keep fog gates, route transition scenes, performance budgets, and landmarks coherent.
6. Build regional stories in parallel with art so each new place has a reason to exist, an arrival beat, a cast, gameplay, an aftermath, and a return visit.
7. Reach production only after a complete fresh-save critical path through all endings, all gates/interiors/skills remain recoverable, and a playable build has been checked on the stated laptop.

## Player review milestone: one finished city

Do not call a batch a major review milestone until one city or major settlement is a complete vertical slice: varied finished architecture and readable streets; ground/building/interior collision; enterable important buildings with authored interiors; fully modeled and animated story characters; a complete main-story chapter plus several memorable local stories and interactions; useful shops, activities, discoveries, gear, and rewards; regional wildlife/enemies; distinct music, ambience, and effects; working map, journal, tutorials, achievements, and save/load; and a clean fresh-save playthrough on the laptop-friendly settings. The current prototype does not meet this bar. Notify the player to check the game only after the full place passes that review, then identify exactly which city and systems are complete.
