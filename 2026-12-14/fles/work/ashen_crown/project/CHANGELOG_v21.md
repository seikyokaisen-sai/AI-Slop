# v21 — The Farther Roads

## New playable region content
- Expanded the ground plane and linked Valdris to two new settlements with an east-west road.
- Greyfen: peat village, boardwalk, shallow pools, ruined chapel marker, four houses and three NPCs.
- Cinderwatch: quarry settlement, furnace stack, crane, ore piles, four houses and three NPCs.

## New quests
- The Drowned Ledger: three archival pages, Lysa turn-in, Reedweaver Mantle reward, persistent progress.
- A Debt in Iron: three stamped tallies, Orin turn-in, Oath-forged Edge reward, persistent progress.
- The Underfurnace: late-night secret after the Cinderwatch debt is settled.

## Technical
- Save version 8 adds both quest states and counters while retaining older save loading.
- New scenery uses the existing primitive-mesh/material helpers and Compatibility renderer.
- No navigation mesh, real-time shadows, volumetric fog, or high-cost particle systems were added.

## Validation status
- ZIP structure and source-level consistency checks performed.
- Godot runtime/editor validation was not available in the build environment; import and playtest in Godot 4.3+ before treating this as a release build.
