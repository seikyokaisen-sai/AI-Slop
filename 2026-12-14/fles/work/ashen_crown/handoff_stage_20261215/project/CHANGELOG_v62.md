# The Ashen Crown — v62

## Coherence, dungeon asset pass and save/load corrections

### Integrated visual assets
- Added six tileable, 256×256 retro material maps: common dungeon stone, ash brick, moss stone, salt stone, aged wood and dark iron.
- Added matching subtle normal maps for all six materials.
- Applied material maps to dungeon floors, walls, lintels, ribs and ceilings using the existing low-cost Compatibility-renderer material helper.
- Added region-specific static dressing: drowned channels and chapel supports, furnace fissures, root columns, observatory stars, ship-rib supports, granary stores and salt crystals.
- Kept dressing non-interactive and out of the main walking lane so puzzle reachability and collision routes remain unchanged.

### Bug fixes
- Corrected save restoration precedence: the canonical `progress/player_position` now wins over an old expansion return point. The expansion position is used only for legacy saves that lack the canonical key. This prevents a stale interior/return position from unexpectedly overriding a newer save location.
- Hardened rune sequence restoration: puzzle progress is now required to be contiguous. Malformed or partially missing step flags are repaired rather than allowing a later rune to count as an earlier step.
- Corrected regional HUD labels for High Crown, Westreach, Sunmere and Southwatch so the distant frontier regions are not swallowed by broad west/east checks.

### Compatibility and performance
- Kept the existing save schema and `world_flags` dungeon progression keys.
- No new runtime plugins or external assets required.
- Dungeon dressing uses static meshes, no added collision bodies and no added real-time shadow lights.
- Target renderer remains Godot 4.x Compatibility.

### Validation
- Static source and resource-path checks performed.
- Texture dimensions and archive integrity checked.
- Godot executable/editor is not available in this environment; GDScript parsing, editor import and in-engine gameplay tests remain outstanding.
