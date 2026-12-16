# Combat balance pass v137

## Scope and confidence

This is a first formula audit, not a completed combat balance. It checks the live player combat formulas and compares their behavior with deterministic cases; it does not yet use encounter telemetry, boss time-to-kill data, or human playtests. Numeric damage, XP, mana, and cooldown values were left alone unless a formula was clearly applying a bonus to the wrong action or allowing defense layers to collapse into an unintended floor.

The pass keeps the six disciplines' weapon affinities and core roles intact: Vanguard favors committed melee and guarding; Spellweaver specializes in Aether arts; Wayfarer favors bows, mobility, and fieldcraft; Oathkeeper protects through guard and parry; Rune Knight turns heavy attacks and parries into stored warding; Veil Dancer uses dodges and chained strikes. This leaves the broad class balance to encounter playtests rather than trying to equalize every damage number in isolation.

## Fixes made

| Area | Before | After | Reason |
|---|---|---|---|
| Armor + guard | Guard scaled the hit first and flat armor subtracted afterward. At 12 incoming damage, 4 armor and Oathkeeper's 0.24 guard multiplier produced `max(1, round(12 × .24) − 4) = 1`. | Armor subtracts first, then the guard multiplier applies: `max(1, round(max(0, incoming − armor) × guard))`. The same case now takes 2. | The old order let armor erase nearly all damage after the large guard reduction. The new order preserves armor and guard as useful layers while keeping the minimum-damage floor. Strong guard remains powerful and still needs repeated-hit playtesting. |
| Spellweaver class damage | `_damage_hostile` added the Spellweaver's +1 whenever `selected_spell >= 0`. Since a spell is normally always selected, ordinary weapon hits also received the class's spell bonus. | A `spell_hit` flag now scopes the Spellweaver +1 to direct Aether art damage. | Keeps the class bonus attached to its identity and removes a free melee/ranged bonus from a non-spell action. The level-based damage remains global. |
| Focused Impact | The skill's +1 was also keyed to `selected_spell >= 0`, so it boosted weapon hits along with Aether arts. | The skill's +1 is applied only on spell damage paths. Projectile impact bursts and direct spell area hits are marked as spell hits. Cinderwake's burn retains its spell source through the damage-over-time ticks. | Matches the skill's description and avoids a universal damage talent. Weapon-origin burn/bleed ticks do not inherit spell bonuses. |
| Reduced stamina attacks | Light attacks required at least 8 stamina before checking their actual cost. Vanguard attacks cost 6 and Wayfarer Quickdraw bows cost 4, so both cost reductions were unusable in the final 2–4 stamina. | The input gate now uses the calculated cost; Vanguard and Quickdraw can spend down to their actual 6/4 cost. | Makes class and skill costs consistent with the affordability check. |
| Formula visibility | Light/heavy costs and spell cost were partly duplicated inside input handling. | Those existing formulas now live in small calculation helpers used by combat and the QA harness. Bow damage also has a direct calculation helper. | Makes the current rules testable without changing their values. |
| Rune Knight Road Resonance | The condition treated any nonnegative selected spell index as proof that the current damage event was a spell, so a melee hit could consume the heavy-attack mark. | Resonance now checks the explicit spell-origin flag and only consumes an unexpired mark when the hit is spell damage. | Matches the skill description: a heavy rune mark amplifies the next Aether art rather than the next arbitrary hit. |

## Existing values retained after audit

- XP to next level remains `100 + 52 × level + 2 × level²`, capped at level 40. The current threshold curve sums to 85,540 XP from level 1 through level 40. Level-up health and mana growth remain +5 and +4 per five levels, with a full refill on level-up. There is no session data yet to justify changing progression pace or the flat +1 damage per six levels.
- Weapon bonuses remain +0 through +4, with a +1 matching-affinity bonus. The six affinity lists were not changed.
- Vanguard's 6-point light attack, standard 8-point light attack, 22/28 heavy attack costs, Rune Knight Stoneblood reduction, Wayfarer Quickdraw reduction, Spellweaver 12% base spell rebate, and existing 3-point spell-cost reductions remain unchanged.
- Oathkeeper guard remains 0.24, Steadfast 0.22, Shared Load 0.18, and other disciplines 0.30. Guard still spends 18 stamina per hit. Armor defense remains 0–4.
- Spell damage, spell mana costs, enemy health, damage-over-time, cooldowns, and unlock pacing were not numerically tuned in this pass.

## Deterministic checks

The temporary headless harness exercised 33 cases against `player.gd`: armor/guard ordering, the 1-damage floor, all six melee affinity examples, heavy and dodge follow-through, Wayfarer bow/Quickdraw, class and skill stamina costs, Spellweaver spell-cost reductions, safe invalid spell indexes, direct spell-vs-weapon bonus scoping, Focused Impact scope, spell-origin status handling, and level-7 damage growth. Result: **33/33 passed**. A separate four-case harness also confirmed Road Resonance survives melee, triggers on a live spell hit, ignores an expired mark, and requires the skill: **4/4 passed**.

The project editor import/script parse passed, as did a 300-frame headless startup. Godot reported four leaked ObjectDB instances and two resources still in use when exiting the 300-frame run; the process exited successfully and these were not script parse/runtime errors. That warning should be revisited during a broader lifecycle/memory pass.

## What still needs playtesting

1. Measure time-to-kill for normal enemies and bosses at levels 1, 10, 20, 30, and 40 with starter, mid-tier, and +4 weapons. Check light-combo, heavy, bow, and spell paths separately; the current flat level bonus may dominate early weapon distinctions at the cap.
2. Compare each discipline on the same encounters, including its affinity weapon and a non-affinity weapon. Verify the class identity is felt without making a non-affinity choice pointless.
3. Stress-test Oathkeeper guard against fast multi-hit enemies and bosses. Armor-first ordering makes the 12-damage/4-armor example go from 1 to 2, but a 0.18 Shared Load guard still reduces that case to the 1-damage floor. Confirm 18 stamina per hit is enough counterplay under sustained attacks.
4. Check Spellweaver against other classes with and without Focused Impact, Deep Reserve, Quick Incantation, and Echoing Cast. Measure damage per Aether and damage per second, including healing/utility value; the current pass only fixed which actions receive damage bonuses.
5. Check how often Quickdraw's 4-stamina cost and its fire-rate improvement outperform melee, and whether the 4-stamina low-resource usability change is fair in actual encounters.
6. Verify multi-target spell bursts and damage-over-time against groups and bosses; this patch deliberately did not rebalance their base damage or durations.
7. Tune from recorded runs and player feedback. A formula-only harness cannot establish that difficulty, pacing, rewards, or combat feel are fun.

## Balance references

- Bandai Namco's [Elden Ring patch notes, version 1.17](https://www.bandainamcoent.com/news/elden-ring-patch-notes-version-1-17) are an example of targeted, action-specific tuning and separate bug fixes from balance changes. This pass follows that narrow-change approach; it does not assume Elden Ring's values transfer to Ashen Crown.
- Developers of *Monster Hunter Rise: Sunbreak* described using repeat playtests and player statistics when evaluating weapon changes in this [developer interview](https://www.shacknews.com/article/130654/monster-hunter-rise-sunbreak-developer-interview). That is why the remaining numerical questions above are held for encounter data rather than guessed from formulas alone.
