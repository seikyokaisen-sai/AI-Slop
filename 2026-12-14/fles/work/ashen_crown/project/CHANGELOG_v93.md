# The Ashen Crown — v93

## Integration and save reliability pass
- Hardened legacy save restoration for collected pickup IDs, defeated enemy IDs and world flags: accepts only array-like supported values, normalizes entries to non-empty unique strings and safely defaults invalid containers.
- Hardened NPC talk-count, disposition and routine-state containers so malformed save sections cannot be assigned into dictionary-backed systems.
- Kept the existing save version and ConfigFile keys unchanged for backward compatibility.
- Clamped restored player resources and inventory quantities to the game's supported ranges during load.
- Added `browser_demo.html`, a self-contained playable browser companion slice for the Silt Cathedral: movement, dodge, attack, a guardian encounter, ordered runes, a hidden testimony, reliquary gate feedback, and local browser persistence.
- Browser demo is explicitly a companion prototype, not represented as a Godot Web export or a replacement for the 3D project.

## Validation
- JavaScript syntax check passed with Node.js `--check`.
- Browser automation was attempted with Chromium/Playwright, but the environment policy blocked browser navigation (`ERR_BLOCKED_BY_ADMINISTRATOR`); interactive browser QA therefore remains unverified here.
- Godot 4.3 is not installed; engine parsing, import, native runtime, and full save/load gameplay regression remain outstanding.
