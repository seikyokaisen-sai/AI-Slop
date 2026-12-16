# Production readiness snapshot — v138

Updated 15 December 2026. This remains a work-in-progress prototype and is not production-ready.

## Verified in this batch

- Godot 4.8 editor import/script scan and bounded 300-frame startup passed.
- Combat harnesses passed 33 formula assertions and 4 Road Resonance assertions.
- Wildlife restoration passed focused checks: hunted animals remain absent after Continue; clearing flags for New Journey restores all 52 fauna exactly once. The original seeded player-reset check passed 9 assertions for class, spell selection, weapons, armor, relics, inventory stacks, consumables, progression, and combat state. A follow-up source audit added starter-coat ownership and mount/traversal cleanup; Godot parse and startup validation passed after those additions.
- Hollowborn cache eligibility passed 3/3 cases, ensuring ordinary enemies and fauna do not spawn the story cache.
- Environment probes passed for 173 ground-sampled dressing objects, 330 landward rocks, and four terrain-following tide pools.
- Help / Field Manual and Field Bestiary now explain and record wildlife temperaments/hunt state.

## Open before production

- Visually review the new water shader, tide pools, coast placement, player scale, and collision silhouettes in a live game window.
- Playtest all six classes across representative levels. Record time-to-kill, deaths, healing, stamina use, boss tell readability, and weapon/spell viability before changing numeric balance.
- Playtest wildlife approach/warning/combat range, drop rates, and save/load behavior in an actual session.
- Review memory/object lifecycle in a long interactive session. A verbose 300-frame run after audio teardown no longer reported the previous four ObjectDB instances and two retained WAV resources, but this bounded check does not establish long-session stability.
- Exercise the full critical path, all endings, New Journey/Continue, UI scaling, dialogue timing, and long-session laptop performance.
- Expand beyond the current ~0.375 km² footprint and implement runtime streaming before claiming the 40–42 km² map goal; all four current sectors load together.
- Author and implement the 100-hour content target. `campaign_architecture_v138.md` is a future writing/implementation plan, not delivered missions. The present build contains only a prototype campaign slice; mission counts, hours, large cast/creature roster, fully unique assets, and expanded world remain future production work.

## Content quality rule

The target is meaningful playtime, not a padded hour counter. A quest should change knowledge, relationships, access, tactics, or a place. Optional exploration may be mysterious but should reward observation; critical objectives must remain understandable. Dark material earns its weight through agency and consequence. Preserve the stylized 2000s-inspired presentation and laptop-friendly renderer.
