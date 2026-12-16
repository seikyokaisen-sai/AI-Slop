# THE ASHEN CROWN — Story foundation

## The central wound
The Heartfire sustains Eldervale's seasons and wards. The royal family secretly harvested memories to feed it. The Hollowborn are memories stripped of their human context. The Crown did not merely take recollections: it severed names, relationships, and the stories that made people whole.

Themes: grief, inherited guilt, sacrifice, trust, and preserving people rather than institutions.

## Key cast
- **Kael Veyron**: former royal courier and protagonist. His family crest appears on a hidden reliquary beneath Valdris.
- **Mira**: thief and informant who loves her younger brother, Tavin, but has a habit of making his choices for him when she is afraid. She knows the village's routes and distrusts official histories.
- **Tavin**: Mira's seventeen-year-old brother, an apprentice route-runner who left Valdris by choice three nights before the opening to investigate an erased courier docket. He is not a captive; the bell calling his name is a separate unresolved question.
- **Sir Aldric**: retired knight hiding his role in the first breach.
- **Prince Vaelor**: antagonist who believes sacrifice can save the kingdom.
- **Sister Elowen**: healer who understands the old pact and believes remembrance can restore what was severed.
- **Tomas**: watchful villager who recognizes the Hollowborn's lost humanity.
- **Bram**: village repairer who remembers physical details even when names have been erased.
- **Nessa**: keeper of village folklore; her grandmother's bell story points toward the buried secret.

## Valdris: opening region
Valdris is not a safe tutorial hub. Its people are already experiencing the consequences of the Heartfire: forgotten names, repeated sounds, missing records, and memories that surface in the wrong places. The old mill was once a place of communal work. It is now a breach site.

### Ensemble prologue: The Bell Without a Hand

At dusk the bell rings with its rope still tied. Nessa hears her grandmother's warning in it; Bram checks the clapper and cannot account for its motion; Elowen hears the note rising through the stone; Aldric orders the mill closed because he knows what a breach can cost. Mira cuts through their argument: the mill has called for her missing younger brother. Kael asks why it knows his name when the census has no place for him. A trapped voice remembers ringing the same bell while waiting for its sister to come home.

This is the story's first ensemble scene, not an answer scene. Keep Nessa's folklore, Bram's physical evidence, Elowen's listening, Aldric's caution, Mira's fear, and Kael's missing record distinct. The voice must sound like a person inside a memory, not a creature serving as a mouthpiece for Vaelor. Leave the brother's fate, Kael's absent entry, and the voice's sister as separate questions for the chapter to follow.

### Main chapter: The Things We Leave Behind
1. Mira directs Kael toward the old mill.
2. Kael defeats the Hollowborn guarding the breach.
3. The memory seal reveals a royal procession and names being consumed by ash.
4. Kael returns to Mira; she confirms that the Crown fed the Heartfire with stolen lives and memories.

### Side story: The Uncounted
A noticeboard points Kael toward three distinct accounts already present in Valdris: cut marks interrupting the memorial's copied roll, a child's wooden horse left at a nameless grave, and tracks beside a broken cart that end beneath ash. These are not fetchable fragments and none identifies the people omitted from the roll. Together they show the scale of the erasure, the care ordinary people carried for one another, and a journey interrupted without proving its ending.

Sister Elowen asks Kael to choose how Valdris keeps what is known:
- **Public correction:** write “THEY WERE PEOPLE” on the memorial and leave uncertain names open to correction. The village can challenge the Crown's record openly, without claiming a name the evidence cannot establish.
- **Private account:** keep witness accounts in Elowen's care and publish only that lives were omitted. The public memorial names the erasure, while private testimony stays with those who choose to share it.

Either choice completes the account and grants **Elowen's Ward**, a protective blessing. The Chronicle records the chosen custody of the evidence. The side story never restores a guessed name as fact; the child's wooden horse remains a sign of ordinary affection, not proof of identity. Existing saves retain `side_quest_state` and `memory_fragments`: partial old progress counts toward the three evidence steps, and a save already marked complete stays complete without replaying or paying the reward again.

### Hidden chain: The Buried Chime
The old bell can be rung during the dusk phase. At the right time, a second tone answers from underground. The sealed cellar hatch then opens into a Veyron household chamber beneath Valdris. Its inscription orders three keepsakes—what the family built, what the village heard, and what the household refused. Restoring that witness rite reveals the heirloom blade. The room's account ties the Veyron refusal to the first Crown census; it does not make Kael's ancestry a right to command the Heartfire. Nessa's folklore and Bram's observations foreshadow the discovery.

## Design rules
- Side quests should reveal how the Heartfire affects ordinary people, not just award equipment.
- NPCs should react to world-state changes and remember player discoveries.
- Secrets should be foreshadowed through dialogue, landmarks, and environmental clues.
- Avoid quest markers as the only source of direction; let NPCs and physical clues guide the player.
- Keep systemic simulation lightweight: periodic decisions, small movement ranges, and persistent flags instead of expensive always-on simulation.

## Campaign scope
The original 25-mission outline below is an early story spine, not the current full campaign target. The current production direction is roughly 100 substantial main-story missions plus about 150 regional and side stories, as set out in `cast_story_quest_plan_v142.md`. The build contains an opening story slice and several substantial regional quest chains; the 100/150 target, later chapters and full ending path remain design and implementation work.


## The Farther Roads — v21 region expansion

### Greyfen: The Drowned Ledger
A peat-cutting village built on raised timber walks above a drowned field. The old chapel and its archive sank after the Crown's census clerks arrived. Lysa, a keeper of records, asks Kael to recover three pages from the sluice, chapel stones and reedbed. Each page preserves a family name that was deliberately removed from the royal record. Returning the pages does not reverse the flood; it gives the living a history to pass on. The reward is the Reedweaver Mantle.

Supporting cast:
- **Lysa** — careful, exhausted, and determined to keep names from disappearing. Her restraint breaks when she finds her mother's handwriting.
- **Old Fen** — a peat cutter whose wife kept the archive; he believes love can preserve a name longer than stone.
- **Pella** — a reed-weaver who stopped lighting a window lamp after forgetting her brother's face.

### Cinderwatch: A Debt in Iron
A quarry settlement built around a cold smelter and an abandoned lift. The last mining shift vanished after hearing three knocks beneath the mountain. Orin, the foreman, has kept the wage book open because the missing workers' families have never been paid. Kael recovers three stamped tallies from the quarry, lift and smelter. Returning them lets Orin settle the debt and reforge Kael's weapon as the Oath-forged Edge.

Supporting cast:
- **Orin** — a practical foreman who refuses to close the books while wages remain unpaid.
- **Hesta** — an older miner who hears the mountain's three-beat pulse and knows the official maps are incomplete.
- **Dain** — a lift operator who saw lanterns moving beneath the quarry floor with no one carrying them.

### Hidden discovery: The Underfurnace
After the miners' debt is settled, return to the cold smelter during the late-night phase. The three knocks become one sustained note, revealing that an older furnace remains active below Cinderwatch. Its fire is being fed with names. This is a foreshadowing thread for a later campaign chapter, not a full dungeon in v21.

### World geography
- **Valdris** remains the central starting settlement.
- **Greyfen** lies west along the trade road (approx. x=-82). Its visual language is water, reeds, weathered timber and raised paths.
- **Cinderwatch** lies east along the trade road (approx. x=82). Its visual language is dark stone, rust, quarry cuts and furnace silhouettes.

The two new settlements deliberately use different silhouettes, local problems and emotional themes. Greyfen is about preserving identity; Cinderwatch is about honoring obligations to the living. Both reveal another way the Crown's memory economy harmed ordinary people.


## The Ashen Crown — early 25-mission campaign spine (v42)

This v42 outline predates the expanded cast, regional systems and current 100-main / 150-side scope. Preserve its canon and dramatic turns as source material, then expand scenes and missions with the current character-ensemble and novel-quality requirements. Do not use the old mission count or its chapter boundaries as evidence of the intended final game's length. The production structure is five formal chapters containing ten campaign movements; use the v142 grouping in `production_baseline_v142.md` and the 100-mission allocation in `cast_story_quest_plan_v142.md`. The headings below are legacy chapter labels from this early outline; the lore facts and named mission concepts remain source material.

This legacy outline's five chapter headings are retained below only as an early dramatic outline; the existing Valdris, Greyfen and Cinderwatch quests form the playable foundation. **A Bell Without a Hand** (mission 2) is playable as a post-opening continuation; the remaining campaign missions are narrative design targets and must not be represented as implemented.

### Chapter I — Names in the Ash (Valdris)
1. **The Things We Leave Behind** — Kael follows Mira to the old mill and discovers the memory seal.
2. **A Bell Without a Hand** — Nessa's story leads to the buried chime and the Veyron reliquary.
3. **The Uncounted** — Kael compares three local traces of lives omitted from the roll and chooses whether Valdris keeps witness accounts publicly or in Elowen's care. Neither outcome makes an uncertain name certain; Elowen explains that the Heartfire consumes relationships, not just recollections.
4. **A Knight's Quiet** — Aldric admits he helped seal the first breach and gives Kael the route to Greyfen.
5. **The Road That Remembers** — a Hollowborn procession repeats a royal courier route; Kael finds his family's name in a burned dispatch.

### Chapter II — The Cost of Keeping (Greyfen and Cinderwatch)
6. **The Drowned Ledger** — recover Lysa's three archive pages and return the erased family names.
7. **A Debt in Iron** — recover the missing tallies so Orin can pay the miners' families.
8. **Three Knocks Below** — the Underfurnace answers the old work song; Kael learns the Crown used laborers as living fuel.
9. **The Fenwarden Oath** — choose whether to expose a local warden who traded names for protection or help them make restitution.
10. **The Price of a Map** — Mira steals a Crown survey showing that the island's roads were laid over older memory wells.

### Chapter III — The Broken Reach (Westreach and Sunmere)
11. **Salt on the Witness** — Captain Edrik asks Kael to investigate ships arriving with crews who remember no voyage.
12. **Gullwatch's Last Signal** — defend the fort's beacon and discover the signal code was altered by a royal agent.
13. **A Harvest of Empty Names** — Mara's failing fields reveal that the Heartfire is drawing memory from the soil and seed.
14. **The Granary Below** — descend into a sealed storehouse where harvest records have been rewritten to erase whole villages.
15. **The Company Due** — negotiate with the Free Companies: secure an escort, expose their Crown contract, or force them from the road.

### Chapter IV — The High Crown (Southwatch and Frostspine)
16. **The Sea Keeps Count** — Old Tovin's bell identifies a drowned royal transport carrying a list of the first sacrifices.
17. **The Star Dial** — the observatory points beneath the mountain; Elowen deciphers the original pact.
18. **The White Pass** — cross Frostspine during a storm while Vaelor's riders hunt the same reliquary.
19. **The First Breach** — Aldric faces the survivors of his old company and must testify to what he did.
20. **A Kingdom of Borrowed Lives** — Kael enters the Heartfire's outer ward and sees the memories sustaining the Crown's capital.

### Chapter V — The Ashen Crown
21. **Mira's Bargain** — Tavin carries a duplicate docket into Crown territory by choice. Officials threaten to seize the record, not abduct him. Mira asks Kael to help without overriding Tavin; earlier record-custody choices affect the route and which families stand with them.
22. **The Names We Carry** — gather witnesses from every region; prior regional choices determine who comes to the final council.
23. **The Hollow Court** — confront Hollowborn who retain fragments of their former selves and can be released rather than simply slain.
24. **The Last Kingmaker** — Vaelor offers Kael the throne and a controlled sacrifice to keep the Heartfire alive.
25. **The Ashen Crown** — choose to preserve the Heartfire through a voluntary shared pact, extinguish it and accept the changed seasons, or bind it to the Crown and repeat the old crime. The ending reflects restored names, faction trust, and the people Kael chose to protect.

### Character arcs and dramatic rules
- **Kael** moves from courier trained to obey sealed orders into a witness who accepts responsibility for what his family enabled. His bloodline is evidence, not a claim to rule.
- **Mira** begins by treating every alliance as a transaction. Her brother's safety and the villagers' trust force her to decide what she is willing to risk for people beyond her own circle.
- **Aldric** is not absolved by confession; he must make restitution and accept judgment from those harmed.
- **Elowen** argues for restoration but learns that some memories cannot be returned without consent.
- **Vaelor** is persuasive because his fear is real: he has seen what happens when the wards fail. His evil is the decision to make other people pay for his certainty.
- Each region should have a distinct practical crisis, a local cast, a signature traversal space, one major mission, and a persistent consequence visible after completion.
- Main missions should alternate investigation, traversal, social choice, combat, and aftermath. Avoid chaining combat arenas without a narrative change in player understanding.
