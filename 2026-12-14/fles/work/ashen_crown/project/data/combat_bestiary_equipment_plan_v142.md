# Combat, Bestiary, Equipment, Shops and Progression Plan — v142

**Status:** Pre-production design. This document describes proposed release systems; current prototype records and mechanics are called out separately. It does not raise the agreed totals of 50+ wildlife, 150+ combat enemy archetypes including bosses, or 500+ useful item records.

**Core rule:** Gear, creatures, and combat exist to make the player read a situation, make a build choice, and understand the place. They are not database padding. The world target remains 20–25 km². See `production_baseline_v142.md`, `world_atlas_biome_and_quest_plan_v142.md`, and `similar_games_systems_adaptation_v142.md` for the overarching decisions.

## 1. Current foundation and gaps

The player already has six discipline names in code: **Vanguard, Spellweaver, Wayfarer, Oathkeeper, Rune Knight, and Veil Dancer**. Vanguard is available at the beginning; the others are story-unlocked. The core action set includes light and heavy attacks, combo timing, dodge, guard, a perfect-parry window, optional lock-on, stamina, Aether, spells, weapon effects, armor defense, two relic slots, XP, skill points, and attribute points. The current level cap is 40 and the current XP curve is a prototype candidate, not yet balanced against the planned campaign.

There are 32 base weapon definitions across the six classes, 14 armor records, 8 memory relics, 12 spells, 8 affix families, 16 consumables, 28 material records, and 36 keepsakes. Affix-generated records bring the current catalog to 567 total records. This proves that a data foundation exists; it does not prove that 567 records are useful, balanced, individually modeled, or discoverable through complete game content. The current armor/weapon system has real ownership/equip APIs, while pickups still include auto-equip shortcuts. Orin's Road Forge already demonstrates class-bound crafting from regional materials.

The wildlife catalog has around 50 named fauna records, but many use shared procedural silhouettes; the enemy system has around 13 base combat profiles and region-labeled encounter entries, not 150 unique designs. Distinct creature behavior, authored models, animations, drops, and source routes remain a major production gap.

## 2. Combat fantasy and encounter loop

### Player loop

1. **Read the space:** recognize cover, elevation, hazards, escape routes, nearby allies, water/heat, and the enemy's wind-up.
2. **Choose a response:** approach, bow or spell, guard, parry, dodge, interrupt, reposition, or use the environment.
3. **Create an opening:** a correctly timed parry, evade, terrain tool, status, or class technique disrupts the enemy's plan.
4. **Commit and recover:** combo/light strike, heavy attack, spell, weapon effect, or consumable spends a resource or risks recovery time.
5. **Notice the consequence:** stagger, guard break, retreat, status, fear, escalation, a changed formation, or a boss phase tells the player what their choice accomplished.

Combat should be deliberate and quick to read, with early-2000s action-RPG weight. Do not add so many input layers that the player must memorize a keyboard piano. Light/heavy, dodge, guard/parry, a small active-technique set, one or two accessible spells, and interact/lock-on form the baseline. Optional advanced techniques extend timing and planning rather than requiring faster button mashing.

### Combat grammar

- **Light attacks** create reliable, cancel-aware combos and low-cost pressure. **Heavy attacks** break poise, punish a clear recovery, and have readable commitment.
- **Guard** is dependable against frontal physical attacks but drains stamina and fails against marked unblockables, flanks, or sustained pressure.
- **Perfect parry** is a short, calibrated timing reward. It interrupts only attacks whose tells invite a parry; a successful cue is visual and audible. Difficulty options can widen timing without changing story access.
- **Dodge** evades a readable hit with a brief, consistent invulnerability window and stamina cost. A dodge is not a universal answer to all arena hazards.
- **Poise/stagger** is mostly communicated through animation, sound, and posture. Use a small break indicator only when players need it; avoid adding another full-time HUD meter by default.
- **Status effects** are few and legible: burn/heat, chill/bind, root/slow, bleed/strain, salt/tide push, and rune-mark. Each has a distinct icon, sound, animation, resistance rule, and clear duration.
- **Spells** are tactical actions, not another spam lane: control, mobility, ranged pressure, support, and puzzle/environment uses. Bosses resist repeated crowd-control; element interaction rewards preparation but never hard-locks an unprepared build.
- **Weapon effects** use a readable trigger and internal cooldown where needed. The inventory shows trigger, duration, and whether the effect has a cooldown.
- **Bosses** have a small number of authored phases or tactical shifts. Each attack has a tell, counterplay, hit reaction, and recovery window. A boss may demand different decisions in later phases, not just more health.

### Modes of approach

Most major encounters should support at least two valid responses: direct combat, or combat improved by observation, traversal, a clue, a tool, a spell, a dialogue choice, or a route. This does not mean every boss can be talked into leaving. Some creatures and Crown enforcers are dangerous and must be fought. For a regional guardian with a story history, evidence may support combat, release, retuning, or redirection; if so, the chosen outcome must have a clear cost and visible aftermath.

## 3. The six disciplines

All classes can finish the main story, use core traversal, and participate in critical puzzles. Class locks grant expression, not exclusive access to the ending. Each discipline should have a teacher or discovery, a distinctive animation language, two or more weapon families, at least two skill paths, a recognizable combat rhythm, gear sources in several regions, and one optional mastery chain.

| Discipline | Combat identity | Weapon families to author | Defensive/utility identity | Story/world fit |
|---|---|---|---|---|
| **Vanguard** | Measured frontline pressure; heavy blows, committed combos, and strong stagger | Sword, greatsword, axe, mace | Hold ground, convert a read parry into a punishing opening | The practical road fighter who keeps a group moving without claiming command |
| **Spellweaver** | Aether shaping, ranged control, elemental setup, and deliberate casting windows | Staff, focus, spellblade, tuning fork | Shape terrain/status and manage Aether; fragile when caught | Learns that magic's history is not proof that memory must be owned |
| **Wayfarer** | Mobile ranged/melee hybrid, spacing, fieldcraft, and pursuit | Longbow, shortbow, spear, knife, slingbow | Tracking, route reading, mount handling, resource efficiency | Treats land as lived knowledge rather than an empty map |
| **Oathkeeper** | Protective counterattacks and steady defense that can protect a companion or opening | Spear, trident, mace, short sword, limited shield/buckler line if playtests support it | Strong guard, interpose/ward, defensive recovery | The promise to stand beside witnesses without speaking for them |
| **Rune Knight** | Close-range rune marks that link melee, defense, and spell reactions | Runeblade, greatsword, hammer, pike, axe | Mark/trigger, ward pulses, interrupt, short protective field | Sees old infrastructure as a tool to repair, not a claim of royal ownership |
| **Veil Dancer** | Fast entry/exit, feints, precision, bleed/mark setups, and punished misses | Twin knives, paired short blades, curved sword, shortbow, hook | Dodge counter, misdirection, break line of sight | A survivor's skill in choosing when to be seen; never a thief stereotype by default |

The shield/buckler option is a **playtest-gated proposal**: the current guard/parry system does not yet have a separate off-hand equipment model. Do not promise a shield system until animation, input, weapon switching, camera, and enemy counterplay all fit.

### Skill trees and respec

Keep each class's current two-branch structure, then grow it to **12–16 meaningful nodes per class** (72–96 total nodes for six classes). Tiers represent a new verb or tactical combination, not tiny passive damage increments. Each class receives:

- an early foundational option in both branches;
- a midgame choice between pressure/control, defense/utility, or mobility variants;
- a late signature technique;
- one capstone decision where one of two strong identities is chosen for a build;
- links to class-specific equipment/spell synergies and at least one exploration or encounter use.

Keep the current **one skill point per level** as a prototype basis, with class-specific unlock availability. At a trainer, allow a paid, clearly explained respec; preserve already unlocked class content but return spent points to the player. The fee should be affordable without farming. A loadout can equip a few active techniques; the rest are passive or contextual. This makes builds meaningful even if a completionist eventually learns most of the discipline.

### Spell and technique target

The current 12-spell registry is a playable seed. Plan **24–30 total spells**, including shared story spells and class-specific or class-favored techniques. Each spell should combine at least two uses across combat, traversal, investigation, or environment. Planned families:

- **Control:** Rootsnare, Winterbind, water/air displacement, short silence/interrupt.
- **Pressure:** Heartfire Bolt, Cinderwake, Starfall, rune pulse, close-range resonance.
- **Protection/support:** Heartward, Thread of Mercy, a shared ward, brief companion/witness protection in select missions.
- **Mobility/utility:** Ashen Step, Mirror Veil, water-path or lift resonance, a light source/detection spell.
- **Mystery-facing:** Eightfold Chorus and other evidence-gated spells that reveal traces but never dictate a single interpretation of the Heartfire.

Spells unlock through teachers, chapter events, field discoveries, optional bosses, or class training. The UI previews cost, range, status, cooldown, and whether a puzzle interaction is optional. Do not put a required door behind a spell unavailable to the chosen class.

## 4. XP, attributes, and build progression

The level cap of **40** is a reasonable release candidate because it already exists in code and supports a long campaign. Keep it provisional until XP pacing has been measured through the vertical slice.

- Award XP for chapter progress, substantial regional quests, optional discoveries, first-time boss encounters, careful fieldcraft, and select combat mastery. Small repeat kills yield little or no XP after a threshold.
- Main quests supply the reliable baseline. Side stories, exploration, and first-time enemy knowledge let players run modestly ahead, but do not make a particular optional biome required to reach a boss threshold.
- One level grants a skill point. Every fifth level grants an attribute point (vitality, Aether, stamina, or another tested stat) as a prototype basis. Avoid endless health/damage escalation; enemy behavior/phase complexity should carry late-game challenge.
- A level-up restores the player as the current prototype does only if tests show this does not trivialize attrition; otherwise restore a portion and let safehouses/resting handle full recovery.
- Target roughly one level every 45–90 minutes during normal story play in the midgame, with faster early onboarding. Measure a real playthrough; this is a tuning target, not a promise.
- An achievement is a record of a meaningful deed, not the only source of mandatory power. Rewards can include a title, cosmetic, keepsake, recipe, optional accessory, or convenience unlock.

The current XP threshold formula and stat increases are placeholders. Balance XP/minute by source, chapter, class/build, and optional content before filling the full mission catalogue.

## 5. Weapons, armor, accessories, and useful items

### Catalogue target and audit rule

Plan for approximately **520 useful release item records** (inside the user's 500-ish request), allocated below. Count a base record only when it has a readable use, source, effect, and progression role. Affix combinations and names alone do not satisfy the target. Keep a distinction between item records, visual mesh families, and material/texture variants.

| Category | Planning target | What makes the category useful |
|---|---:|---|
| Weapons | 132 (about 22 per discipline) | Different timing, reach, guard, status, projectile, or class synergy; curated source and visible model |
| Armor/outfits | 96 (about 16 per discipline affinity) | Light/medium/heavy tradeoffs, movement or status benefit, distinct silhouette/material; mostly body-slot equipment for scope control |
| Accessories/relics | 72 | Two equipped slots; tactical effects, exploration utility, lore source, clear tradeoff |
| Consumables | 60 | Health, Aether, stamina, status resistance, temporary utility, cooked travel food, crafting catalysts |
| Materials/components | 90 | Regional raw and refined goods used by recipes, upgrades, and local economies; avoid dozens of near-identical ore tiers |
| Story/keepsake/quest tools | 70 | Keys, maps, records, ritual pieces, keepsakes, field notes, and named objects with narrative or access use |
| **Total target** | **520** | Verify every item is discoverable and functionally differentiated. |

Some of these records share a base mesh or are consumable data-only objects. Keep the count near 500–550 unless the content ledger shows a real player benefit for more. Build roughly 60–90 reusable weapon/armor visual families, then use restrained materials, fittings, and effects for variants. Hero rewards and boss signatures receive their own model details.

### Weapon families by discipline

Use these as design coverage targets, not 132 mandatory titles written in a spreadsheet:

- **Vanguard:** one-hand swords/sabers, greatswords, axes, maces/war hammers. Heavy properties: poise break, cleave, riposte, guard pressure, measured knockback.
- **Spellweaver:** staves, carved focus rods, spellblades, tuning forks and resonant instruments. Properties: elemental setup, Aether return, interrupt, spell-link, safer casting window.
- **Wayfarer:** longbows, shortbows/slingbows, hunting spears, reed knives, field axes. Properties: range, opening mark, movement shot, tracking, trap follow-up.
- **Oathkeeper:** watch spears, tridents, cudgels/maces, short swords, selected bucklers if approved. Properties: guarding, ally protection, counter, interrupt, safe stagger.
- **Rune Knight:** runeblades, greatswords, hammers, pikes, axes. Properties: mark, ward, delayed pulse, spell-follow-up, brace.
- **Veil Dancer:** paired daggers/twinblades, curved short swords, shortbows, rescue hooks. Properties: feint, evade follow-through, quick status setup, reposition, light ranged finisher.

Every class should have several viable weapons at every major chapter band. Affinity affects synergy and technique access, not whether another weapon can be used. Avoid a single mandatory best-in-slot reward.

### Armor and accessories

Armor uses three readable weight families:

- **Light:** fast recovery, wider dodge or lower stamina cost; lower protection/poise.
- **Medium:** balanced defense and movement; steady general-purpose perks.
- **Heavy:** stronger interruption resistance/guard stability; slower recovery, greater stamina or movement cost.

Each class gets at least two visual/functional expressions per weight band across the campaign, not necessarily a locked class uniform. Keep body armor to a manageable number of slots; add helmet/hood/shoulder toggles only if camera readability and model clipping tests pass. Appearance should show culture and work: boiled leather, reed weave, quarry-riveted plates, salt scale, winter felt, ash-cured cloth, and star-chart embroidery. Avoid generic MMO plate stacks with arbitrary stat colors.

Accessories use the existing two memory-relic slots. They cover parry/guard, spell efficiency, stamina, resistances, tracking, mount comfort, discovery, or a build synergy. Strong effects use an explicit cost or trigger; accessory descriptions state whether they stack. A third slot is not planned until balancing proves two creates too few builds.

## 6. Loot, creature drops, and reward philosophy

### Drops

- Common enemies provide modest currency, regional scrap, a status cure ingredient, or nothing. Do not shower the player with identical weapons.
- Give each distinct enemy family a **curated random drop table** with a dependable common material/food/currency result plus a smaller chance for a family-specific crafting piece, consumable, keepsake, or useful equipment. A creature or faction's table reflects what it is and where it lives; loot variety should make players curious about bestiary entries and builds. This takes inspiration from Terraria's rewarding enemy-to-item loop, but uses Ashen Crown's material language, silhouettes, written provenance, and RPG progression instead of copying its item identities or presentation.
- Communicate rarity and practical use with names, icon framing, sound, and inventory descriptions; do not rely on color alone. Duplicate equipment can be salvaged into a known material at a sensible return rather than accumulating as junk. Keep ordinary random drops useful but modest so a missed roll is not a punishment.
- Elites may have a guaranteed crafting component or a small curated choice. Repeated respawn farming must not be the best source of mandatory upgrades.
- Story bosses grant a **guaranteed signature reward**: weapon, armor, spell, recipe, access, or a nonviolent/release aftermath. If the boss can be released, its reward should not require killing it; offer equivalent narrative/build value with different form.
- Wildlife drops follow ecology and temperament: meat, hide, feather, shell, resin, or field observation. Protected, endangered, quest-critical, or nonhostile fauna are explicitly marked. The player can observe without attacking; not every animal is lootable.
- Human enemy drops are tools, ration, coin, writs, and gear they plausibly carry. Do not use body parts as routine loot or imply every faction carries identical valuable armor.
- Certain rare drops may be chance-based only when a guaranteed alternate source exists through a tracker, shop, craft, quest, or regional cache.
- A random table may never contain the sole key to a main quest, essential traversal tool, basic class weapon, ending branch, or mandatory counter to a boss. Record drop ranges, weights, encounter eligibility, duplicate handling, and reload behavior. Seed/persist rolls per encounter or grant state so save reload cannot silently duplicate rewards or erase already claimed unique drops.

### Example regional drops and signature rewards

These tie rewards to existing and planned lore; they are proposed content or source assignments unless already implemented:

| Encounter/source | Appropriate materials | Curated reward/use |
|---|---|---|
| Valdris Hollowborn breach | Memory residue, mill iron, no human remains | Early spell/ward clue, not a random body-part table |
| Greyfen Bell-Mire Bride | Mireglass, drowned bell bronze, veil thread | Bell-Mire Fork or a tuning/sonic spell; release route gives a shared-access version |
| Blackpine Root-Eater/Root Choir | Resin, root fiber, seedpod | Rootbound armor/relic or an optional path spell; the forest's consent shapes availability |
| Cinderwatch Kiln Warden | Cinderheart Ore, kiln slag, heat glass | Rune/forge recipe or Underfurnace armor; completion also changes worker safety state |
| Sunmere Harvest King | Goldleaf, seed brass, stored grain mark | Water/harvest spell or a resource-sharing accessory; do not make the community's seed vault loot |
| Westreach Drowned Admiral / harbor defenses | Gull King's brass, rope fiber, salt coin | Windshot/tide weapon recipe or harbor route unlock |
| Southwatch Saltbound Colossus | Salt crystal, reef bronze, shell plate | Tide-defense armor/accessory or a safe reef passage |
| High Crown Pale Astronomer | Frostspine quartz, cracked lens, chart fragment | Starfall focus or observatory spell; reward supports competing interpretations |
| Crownscar institutional bosses | Seal wax, ledger plate, petition token | Evidence and access first; equipment only when it belonged to a person who chose to leave it |
| Vesper Tide Listener | Saltglass, cylinder wax, quiet-coast flax | A listening/return spell or an archive key; never force singers' names into public loot text |

The world atlas proposes more guardians. Keep their combined number inside the existing 150+ enemy/boss target.

## 7. Shops, currency, blacksmiths, and crafting

### Economy

Keep one legible base currency, currently called **coin**, and use regional materials as a second, purpose-specific crafting economy. Do not add separate generic currencies for every faction. Faction favor can unlock a recipe, service, or discount without becoming another grind bar.

Coin comes from authored story/side rewards, modest encounter finds, salvage, and optional work. Prices must allow a player following the main story to buy basic healing and repair. Class signature items, late materials, and strong recipes are earned through content, not paywalled from the story. Use sell/buyback only if item ownership remains clear; critical keys, unique keepsakes, story equipment, and unique materials must never be accidentally sold.

### Shop roles

| Vendor | Stock and service | World purpose |
|---|---|---|
| Apothecary/herbalist | Healing, Aether, status remedy, field food; sometimes recipe notes | Shows local plants and health customs; stock reflects biome and season |
| Provisioner/inn | Travel meals, basic recovery items, map rumor, rumors of routes | Makes travel preparation meaningful and encourages local visits |
| General trader/salvager | Common materials, rope/lantern/mount supplies, limited buyback | Turns exploration finds into money or tools without handling quest evidence |
| Smith/armorer | Repairs/temper, regional weapon/armor, recipe discovery, comparison preview | Demonstrates local material and craft; a named smith remembers choices |
| Guild/faction contact | Specialized gear, training, route services when trust is earned | Converts social consequence into useful access, not just discounts |
| Rare archivist/keeper | Relics, spells, map annotations, evidence copies | Offers knowledge-based unlocks; preserves uncertainty rather than selling a full solution |

Shops do not need huge menu catalogs at launch. Each vendor's small, dependable stock has local identity. Major stock changes follow chapters and visible world events; no timed real-world FOMO.

### Blacksmith recipes and upgrades

Orin's Road Forge is the prototype seed for a coherent system. Proposed rules:

1. A recipe is **learned** by quest, exploration, teacher, or an authored note. The Armory page shows its source and material requirements before the player commits.
2. Regional raw materials can be refined at an appropriate station or bought in small amounts. Each recipe has a guaranteed route that does not require repeated boss farming.
3. Forging grants the item to inventory. It never equips silently. The player can compare stats/effects and choose equip or keep current loadout.
4. Tempering has at most **three meaningful steps**: repair/restore, refine one effect or stat axis, and choose a final temper. Each step preserves the weapon's identity and has a visible cost/outcome preview.
5. A final temper can choose between two useful tradeoffs (e.g., faster stamina recovery vs stronger guard break), not simply raise all numbers. It is reversible at a modest fee or by spending a different material.
6. Unique story weapons cannot be destroyed, consumed, or downgraded. Duplicate generic gear can be salvaged safely. Story relics and keepsakes are protected by default.
7. Crafting is a build expression and place activity, not a main-story grind gate. Every class can reach viable regional equipment through its own source path.

Additional crafters can include Greyfen's reed-weaver, a Westreach bowyer/rope-maker, Southwatch scale smith, Sunmere leather-worker, and a High Crown lens/metal craftsperson. Each should introduce a region and character rather than becoming a menu with another currency.

Plants, foods, herbal remedies, fibers, and catalysts share the same recipe economy. Keep a modest regional flora roster and make gathering quick, visible, and permission-aware. Recipes belong to local cooks, apothecaries, weavers, smiths, or story notes. Every recipe has an authored source and a guaranteed path; no main story quest demands random plant spawns or repeated gathering. See `flora_gathering_and_recipe_plan_v142.md` for the proposed plant palette and sample recipes.

## 8. Bestiary allocation and encounter roles

### Wildlife target: 50+ species

Allocate the target, do not inflate it. A workable release allocation is **50–56 species** after distinct-design review:

- 8 widespread/settlement species (birds, small mammals, domestic animals) that teach everyday life;
- 6 Ashen Vale/Sable Downs/roadland species;
- 6 Briar March/Greyfen waterland species;
- 6 Blackpine/Frostspine forest and alpine species;
- 6 Ironroot/Cinderwatch/Embergrass species;
- 5 Sunmere agricultural species;
- 6 Westreach/Southwatch coast species;
- 3 Crownscar ashland species;
- 4 Vesper saltglass species.

These allocations overlap where ranges make ecological sense; they are not separate pools to add beyond the 50–56 cap. Several currently named records can be retained and redesigned after a silhouette/model/behavior audit. Species candidates already in code include herons, reed hares, foxes, forest deer, goats, otters, moths, salamanders/lizards, tortoises, owls, seals, gulls, ravens, finches, crabs, badgers, alpacas, dogs, and skinks. Elevate unique role rather than adding a second name for the same creature: for example a marsh bird may warn a nesting pair, while a field hare flees and an ash boar defends a young.

Each species record needs: region/season, silhouette/model family, idle behavior, warning/flee/attack response, home range, sound/track, harvest permission, drop table, codex clue, and persistence rule. Only nearby fauna simulates; distant signs can be sound, track, or a simple silhouette. Protected/quest animals remain safe until a story explicitly grants permission.

### Combat enemy target: 150+ distinct archetypes including bosses

Plan **150 authored combat archetypes** with a design ledger, not 150 regional recolors. A candidate distribution:

| Design pool | Approx. target | Required distinction |
|---|---:|---|
| Shared human/social threats (watch, hired blade, deserter, raider, ritual keeper) | 20 | Formation, equipment role, morale, intent, or dialogue changes the approach |
| Hollowborn families | 24 | Memory condition changes tells, tactics, sound, or resolution; not only body tint |
| Regional supernatural/ecological threats | 48 | Six or more role families across region biomes, distinct silhouette and behavior |
| Elites/specialists | 32 | Counter a player habit, command lesser enemies, alter terrain, or protect an objective |
| Named bosses and optional guardians | 26 | Unique fight question, arena/phase, model/rig/animation, theme, and aftermath |
| **Planning target** | **150** | Some named bosses occupy archetype slots; do not count the same base profile repeatedly. |

Use a clear role system: **skirmisher, shield/guard, bruiser, ranged, caster/chanter, tracker/ambusher, pack leader, terrain controller, objective defender, and boss**. Each biome needs a coherent mix, not every role at once. Faction human enemies use surrender, retreat, alarm, cover, or morale where fiction supports it; supernatural threats can repeat, flee, or react to evidence. Avoid spawn closets and unlimited reinforcements.

Bosses already named in the prototype/planning canon include the Hollowborn at the mill, Bell-Mire Bride, Kiln Warden, Root-Eater, Pale Astronomer, Drowned Admiral, Harvest King, Saltbound Colossus, and Vaelor. Root Choir is the Blackpine chorus/lore, not a second boss; Starless Astronomer is an observatory-record epithet for the Pale Astronomer, not a second encounter. Planned atlas additions include the Reed Marshal, Weir-Keeper, Waystone Guardian, Census Warden, and Tide Listener. Assign stable IDs in the final boss ledger so one encounter is never counted twice. Not every optional regional lair requires a separate boss if a miniboss/terrain challenge gives better pacing.

### Drop balance matrix

| Role/family | Common drop | Rare/curated source | Avoid |
|---|---|---|---|
| Hollowborn | Ashen scrap, memory residue, low coin when narratively justified | Boss/release-specific relic, spell, or evidence | Routine human body loot; exact same drop on every Hollowborn |
| Animal predator | Hide, fang/claw, meat; varies by temperament | Tracker route, healthy pelt, optional harvest achievement | Required repetitive hunting for a main quest |
| Herbivore/grazer | Hair, milk, shed antler, field sign; often none | Observation note, seasonal material | Making protected animals hostile or always lootable |
| Sluice/flood guardian | Mireglass, bronze, reed component | Bell-Mire recipe / tide path unlock | Random unrelated gear |
| Furnace/quarry construct | Ore, slag, heat component | Forge recipe, worker route / safe lift | Endless respawn farming for unique slag |
| Forest/ward creature | Bark, resin, seed, ward fragment | Root relic / shortcut after consent or recognition | Treating living ecology as an unowned chest |
| Human patrol/raider | Food, tools, coin, faction-specific writ | Surrendered/claimed weapon after mission | Identical valuable armor on every NPC |
| Boss | One guaranteed signature reward + story access/aftermath | Optional material for a second recipe | Loot RNG that can permanently block the build reward |

## 9. Unlock and reward schedule

| Progress band | Player-facing unlocks | Balance purpose |
|---|---|---|
| **Opening / levels 1–5** | Vanguard; basic sword; light/medium starter armor; Heartfire Bolt, Winterbind, Heartward; field journal, class/gear tutorial; first potion/crafting recipes | Teach hit tells, guard, dodge, one parry, one puzzle clue, inventory/equip separation |
| **Early regions / levels 6–12** | Spellweaver, Wayfarer; first class trees; bow/spear/knife/staff families; healing/Aether foods; a few accessories; first safehouse and forge patterns | Give the player a build identity and ranged/traversal solution without locking missions |
| **Midgame / levels 13–22** | Oathkeeper and Rune Knight; guard/team techniques; heavier gear and status resistances; mount/route services; deeper dungeons; weapon temper | Broaden encounters and region travel; test mixed enemy roles and environmental bosses |
| **Late-midgame / levels 23–31** | Veil Dancer; advanced spells; rare accessory synergies; city/faction services; optional bosses that teach mastery | Encourage build revision and return routes; preserve story boss fairness |
| **Endgame / levels 32–40** | signature class capstones; Vaelor/world choices; optional challenge arenas, mastery rewards, final craft branches | Let expertise shine without requiring completionist gear for the ending |

Story progression, teacher discovery, and optional mastery should each unlock something. A regional spell, class trainer, major city service, new mount route, and boss access should have an understandable in-world cause and be recorded in the Chronicle/help.

## 10. Loot-to-item economy and balancing methodology

Before each chapter ships, build a reward budget: expected coin, potion use, raw materials, recipes, one signature equipment source, and XP. Compare it across classes, optional routes, and low-combat play. Test the required main route with a player who buys affordable supplies, uses two builds, and skips at least half of optional content.

Balance targets to measure in playtests:

- Basic enemy should fall in a few clean hits or one clear counter chain; armored enemies require a response, not a large health sponge.
- A regular encounter should cost health/stamina/Aether only if the player misses a read or chooses a costly approach. A boss can create several resource tests but has safe recovery windows.
- Healing items are useful but capped; safehouses/field rest and rewards provide recovery without making consumable farming mandatory.
- Class damage should be within a modest tested band when played equally well, while each discipline's utility changes the route/encounter rather than raw DPS alone.
- No more than one or two status effects should demand attention simultaneously on ordinary enemies; bosses telegraph resistance/immunity before a status is wasted.
- A player can buy basic remedies from chapter earnings; premium gear requires a quest, discovery, craft, or mastery rather than an enormous coin grind.
- Weapon effects use actual triggers and cooldowns and are tested against bosses and common enemies. Armor perks must counterbalance defensive value; no single armor gives best defense, best mobility, and best damage.
- Optional challenge rewards are valuable but not required. Main-story completion stays viable with a class starter set and a small number of discovered upgrades.

Keep a spreadsheet/data sheet with: item ID, category, class affinity, chapter band, base stats, perk, proc trigger/cooldown, source/guarantee, visual family, material cost, vendor price, upgrade path, quest flag, save migration key, and balance test. Enemy records need: archetype ID, role, region, HP/poise/damage band, attack tell/counter, status interactions, model/animation, loot, XP, respawn/persistence, and quest use.

## 11. Implementation order and go/no-go gates

1. **Protect manual saves:** separate recovery checkpoints from the eight manual slots before the full progression system is expanded. Safehouse manual saves must not be overwritten by silent quest writes.
2. **Stabilize core combat:** use one humanoid, one Hollowborn, one fauna threat, and one guardian to validate animation, collision, camera, tells, hitboxes, XP and drops.
3. **Complete the first build slice:** Vanguard plus two unlockable disciplines, 8–10 usable weapons, 4 armor options per weight band, 6 accessories, 8–10 spells, one forge, one shop, one memorable boss, and one regional animal chain.
4. **Balance one full region:** record time-to-kill, damage taken, consumables used, XP, coin, and materials across multiple builds before adding large catalogs.
5. **Expand class/bestiary/item ledgers:** only after roles and data validation work; allocate new regions inside existing counts and avoid duplicate archetypes.
6. **Build and review the gear UI:** compare/equip/sell/craft separately; protect unique quest items and show perk triggers. Do not let pickups silently equip.
7. **Perform content and QA passes:** verify every item has a stable save ID, quest source, balance test, model/material family and an acquisition route; verify every enemy has distinctive behavior and counters.

**Go/no-go rule:** do not produce hundreds of models, loot rows, recipes, or skill nodes until the vertical slice proves the desired action feel, reward pace, and UI. If the first 8–12 hour slice is not fun with two or three builds, more catalog records will not fix it.
