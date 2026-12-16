# v137 — combat, ecology, and coast foundation pass

## Combat behavior

- Armor now reduces incoming damage before guard mitigation, with the existing minimum damage floor retained.
- Spellweaver's class bonus and Focused Impact apply only to spell-origin damage. Spell damage-over-time retains its spell source; weapon-origin effects do not inherit spell bonuses.
- Light-attack affordability now checks the calculated stamina cost, so reduced-cost attacks can still be used when the player has less stamina than the old hard-coded threshold.
- Reused existing formulas through small helpers for targeted deterministic checks; no base damage, XP, mana, cooldown, or enemy-health rebalance was attempted.

## Wildlife and world dressing

- Fauna now separate into passive, defensive/territorial, and aggressive behavior groups. Protected story animals remain non-hostile; wild animals can flee, defend, or attack according to temperament.
- Defeated wildlife yields modest regional materials and XP, and hunted state persists. Fauna do not drop humanoid bounty equipment.
- Ground-sampled 173 world-dressing placements across regions, constrained 330 coast rocks to landward terrain, reshaped four tide pools to follow terrain, and added a lightweight animated sea surface.

## Verification and limits

- Deterministic combat harness: 33/33 assertions passed.
- Focused fauna checks covered all three temperaments, drops, and persistence; environment probes found 173 grounded dressing placements, 330 landward rocks, and four tide pools.
- Godot 4.8 editor import/script scan and 300-frame headless startup passed. The latest validation log reports clean process exits and no recognized script errors; longer interactive lifecycle and memory behavior remain unverified.
- No manual visual review was done for the water/coast batch. Combat balance and wildlife feel still need hands-on playtests. The four terrain sectors remain loaded together; current ground footprint is about 0.375 km² and runtime streaming is not implemented.

See `data/combat_balance_v137.md` and `data/design_rationale_and_balance_v137.md` for the detailed audit and acceptance gates.
