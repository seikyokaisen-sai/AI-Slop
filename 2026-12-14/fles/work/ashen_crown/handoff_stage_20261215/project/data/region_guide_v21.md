# Region Guide — v21

## How to reach the new settlements
From Valdris, follow the east-west cobblestone road. Greyfen is west of Valdris; Cinderwatch is east. The expanded ground is intentionally compact so both settlements are reachable without a long travel simulator.

## Greyfen
- Approximate settlement center: (-82, 0, 0).
- Speak with Lysa and inspect the Greyfen Ledger Board to begin **The Drowned Ledger**.
- Search the sluice at (-103, 0, -3), the chapel at (-82, 0, -23), and the reedbed at (-62, 0, 4).
- Return to Lysa with all three pages.
- Talk to Old Fen and Pella for context; neither is required to complete the quest.

## Cinderwatch
- Approximate settlement center: (82, 0, 0).
- Speak with Orin and inspect the Cinderwatch Work Ledger to begin **A Debt in Iron**.
- Search the quarry at (105, 0, 4), the abandoned lift at (60, 0, 18), and the smelter ash channel at (87, 0, 24).
- Return all three tallies to Orin.
- Hesta and Dain provide hints about the hidden Underfurnace.
- After completing the debt, inspect the Cold Smelter during the late-night phase (time_of_day >= 0.82 or <= 0.18) to reveal the secret.

## Save behavior
Both quest states, counters and discovery flags are saved in version 8. The pages and tallies are persistent world interactables; once collected, their flags prevent duplicate collection after loading.
