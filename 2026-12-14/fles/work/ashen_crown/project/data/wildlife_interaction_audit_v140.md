# Wildlife interaction audit — v140

## Current behavior found in source

- The runtime catalog has 52 named fauna records. Sightings near the player add a stable `bestiary_fauna_seen_<id>` flag; the Field Bestiary distinguishes flee, defensive, attack-on-sight, and story-protected states.
- `kind == "boar"` is aggressive and enters the fauna combat group immediately. Goats, crabs, badgers, dogs, and martens are defensive; they only join combat after the player crowds or injures them. Other catalog kinds are passive and flee when the player approaches.
- Hunting remains optional: animal bodies retain their hunt collision; a defeated non-protected animal awards a regional material, modest XP, a bestiary entry, and an idempotent hunted flag. Reload reconciliation omits already-hunted fauna. The first successful hunt awards the existing achievement.
- The Help text says “Protected story animals cannot be harmed,” and the runtime has code paths honoring `protected: true` for behavior, damage, and rewards.

## Concrete mismatch

The current 52-record catalog contains no `protected: true` entry. Therefore the UI promises a protected-story-animal exception that no current fauna actually uses. The protection code is ready for future authored quests, but today every listed animal is huntable if the player chooses to attack it. Passive animals flee; “passive” does not mean invulnerable.

## Recommended next change

Before a quest asks the player to observe, escort, or rescue a particular animal, mark that record as protected and test that incoming player attacks cannot lower its health or award drops/XP. If the current story does not need such an animal, change the Help line to say protected animals *may* appear in future story encounters, so the present build does not imply an unavailable feature. Keep ordinary hunting optional and avoid quest-critical basic animals becoming a compulsory loot gate.

This pass only audits the behavior and documents the mismatch; no `world.gd` edits were made while the parallel Vaelor story-scene work was in progress.
