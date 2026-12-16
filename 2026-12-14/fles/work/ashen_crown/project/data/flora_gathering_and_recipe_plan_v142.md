# Flora, Gathering, Cooking, and Recipes — v142

**Status:** Proposed world/gameplay plan; these are not all implemented plants or recipes. The current planning target is about **30 named flora species**, with roughly **20–24 harvestable** and the rest scenic, survey-only, cultivated, or protected/quest flora. Flora-derived items are part of the existing 500+ useful-item scope, mainly its material and consumable categories; they do not increase the scope target by padding it with duplicate variants.

## Design promise

Plants should make the journey more legible and useful. Their silhouette, habitat, season/light response, and local use help the player recognize a biome; gathering can provide food, remedies, craft materials, quest evidence, or a small route advantage. Most plants are scenery or codex discoveries. A smaller curated set is harvestable, and every harvestable item has at least one concrete recipe, vendor use, or quest function.

Gathering is a quick contextual interaction, not a farming minigame. It should take a second or two, have a clear animation/sound, and leave a changed plant state. No main story gate should require random drops or repeated harvesting. Critical ingredients have guaranteed authored sources. Common nodes may renew after a chapter/region state changes or when a long in-world interval passes; avoid immediate respawn loops and do not simulate distant plant growth.

## Proposed regional flora palette

Names below are working identities, grouped by habitat. Final ledger should mark each as scenery, survey-only, gatherable, protected/quest-only, or cultivated; not every row needs an inventory item.

| Biome/place | Working flora | Player-facing role |
|---|---|---|
| Ashen Vale / Valdris | Bell flax, ash-thyme, chalkroot | Bell flax provides cordage; ash-thyme is a simple cooking/herb ingredient; chalkroot helps explain pale traces in the mill and cellar. |
| Briar March / Thatchmere | Bitter alder, peat reed, lantern moss, black brambleberry | Alder bark is a remedy/craft source; reed is basket/boat repair material; moss marks damp caves and can be dried for lamp wick; berries make travel food. |
| Blackpine Firshadow | Resin pinecone, coppercap, winter mint, ghost fern | Resin supports bow/string and forge recipes; coppercap is a cooked tonic ingredient; mint is a cooling remedy; ghost fern marks the old watch path but is not freely harvested near the memorial. |
| Greyfen Reedwater | Fen saffron, silver reed, dusk lily, hollow rush | Saffron is a valued food/medicine; reed is local weaving material; lilies identify clean water pockets; rush pith helps repair a flood lantern. |
| Ironroot Escarpment / Cinderwatch | Ember nettle, slagcap, ironroot tuber | Nettle makes heat resistance tonic; slagcap is a forge catalyst; tuber is worker meal food and one clue in the shift-account arc. |
| Embergrass Reach / Sunmere | Sungrain, wellleaf, goldpod pea, wheelflower | Food staple, water remedy, seed/cloth craft, and a visible irrigation indicator. The seed vault's stock is community property and cannot be looted. |
| Sable Downs / Merecross | Chalk thistle, wind rosemary, stonecap | Dry-road medicinal herb, food seasoning, and a rare material for weathered leather treatment. Wind rosemary signals sheltered route pockets. |
| Westreach / Southwatch | Saltgrass, drift kelp, storm fennel, sea pearlweed | Salt-resistant weave, food, sea-sickness remedy, and evidence of a tide change. Gather only on safe accessible tide margins. |
| High Crown / Frostspine | Rime lichen, frost pear, star anise | Insulation/medicine, rare restorative food, and a scent ingredient used in a record-preservation rite. Lichen patches grow only in protected rock hollows. |
| Crownscar / Vesper Strand | Ash fig, quiet-coast flax, saltglass bloom | Fig supports refuge cooking; flax makes soft paper/wick; bloom is a survey-only plant whose reflective petals explain the local name. Do not turn memorial flora into a loot node. |

## Gathering rules

- Only marked, authored plants can be gathered. Decorative plant meshes do not all become interactive; interaction should match visual scale and location.
- Show a short prompt with the required tool, permission, or knowledge if any. A failed action explains what is missing.
- First survey records a Chronicle note and can reveal habitat/use without granting inventory. A later recipe or tutorial can teach gathering.
- Harvest nodes use stable IDs and saved state. Do not duplicate rare plants when a sector reloads or after Continue.
- Gathering animations are short, grounded and species-appropriate: pinch leaves, cut a reed, loosen a root, collect a fallen fruit. The plant visibly changes and audio is quiet enough not to mask nearby dialogue/threats.
- Some flora is protected, poisonous, private, or culturally significant. Ask/learn before harvest when the story makes consent relevant; consequences are local and clear, not a hidden morality score.
- Climbing, combat and story paths must never be blocked by a plant spawn or an unavailable tool. Plants may offer a shortcut, resistance, clue, or build option, not hard class requirements.

## Recipe and crafting loop

1. Discover or learn a recipe from an apothecary, inn cook, smith, weaver, field journal, or side-story character. The Field Chronicle stores it with a plain-language effect and source.
2. Ingredients are visible in the relevant biome or sold in limited amounts locally. Required recipe ingredients always have a guaranteed route; rare extras can improve quality but never determine whether the main quest proceeds.
3. Craft at an appropriate work surface: cooking hearth for meals; apothecary bench for remedies; smith/loom for equipment materials. Avoid one universal crafting menu that makes every NPC interchangeable.
4. Preview output, duration, effect, ingredient cost and inventory result. Crafting adds to inventory; it never equips automatically.
5. Recipe use supports different builds and preparation, but no required boss needs a consumable to be beatable. Avoid infinite stacking; meals and remedies have clear duration/cooldown rules.

### Sample recipes (working names)

| Recipe | Ingredients | Station / teacher | Use and balance role |
|---|---|---|---|
| Hearthroot Broth | Sungrain + ironroot tuber | Inn hearth; Bram or a local cook | Modest health/stamina recovery; common, not a mandatory buff. |
| Ash-thyme Wrap | Ash-thyme + clean cloth | Apothecary bench; Valdris healer | Field healing item; intentionally weaker than a potion but easy to source. |
| Marchlight Wick | Peat reed + dried lantern moss | Thatchmere lampwright | Longer exploration lantern; may reveal track/inscription details, not hidden enemy silhouettes through walls. |
| Coppercap Tonic | Coppercap + winter mint + clean water | Herbalist; learn after a safe Blackpine route | Brief chill/strain resistance; one use per rest window. |
| Floodmark Salve | Fen saffron + silver reed | Greyfen herbalist | Cures one wetland status and restores a little Aether; no universal full heal. |
| Kilnhand Meal | Ember nettle + sungrain + salt | Cinderwatch workers' kitchen | Short heat/poise support; ingredients and recipe reveal worker culture. |
| Windroad Tea | Wind rosemary + black brambleberry | Merecross cook | Briefly improves stamina recovery outside combat; encourages planning travel, not combat buff stacking. |
| Stormgut Broth | Storm fennel + drift kelp | Southwatch cook | Reduces sea-sickness/knockback during one sea-route segment; not required for route access. |
| Rime-Pear Preserve | Frost pear + quiet-coast flax paper | High Crown inn | Restorative food with a modest cold buffer; shows trade between distant settlements. |
| Saltglass Ink | Quiet-coast flax + a measured saltglass bloom petal | Vesper listening house | Copies one non-private record or adds a Chronicle annotation; cannot copy a survivor's voice without consent. |

Recipe names and effects are proposals. Balance them against existing consumables and do not add near-identical medicines with different colors. Give recipes several uses where sensible, and make at least a few relevant to investigation, travel preparation, or regional work—not only combat stats.

## Integration and acceptance

- Add plants/harvest nodes to the region, prop, item, animation, audio, recipe, shop, Chronicle, and save-ID ledgers.
- Check that plant distributions make ecological sense along elevation and water; do not scatter every species everywhere.
- Verify harvest visual state and inventory/recipe/save continuity after entering/exiting interiors, loading a manual save, and restoring recovery.
- Playtest with no gathering: the main story and ordinary combat remain viable. Playtest with optional gathering: exploration gains practical choices and place knowledge.
- Count an item only if its use/source/recipe/effect is documented and testable. Count species/plant records separately from item records so a plant yielding three materials is not mislabeled as three species.
