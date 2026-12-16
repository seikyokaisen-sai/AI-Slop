# The Ashen Crown v27 — People Who Remember

## NPC AI improvements
- Reworked villager AI into a lightweight timer-driven routine system.
- Added awareness of nearby hostile creatures; civilians flee, become terrified, and retreat within a bounded home radius.
- Added player proximity reactions: NPCs pause nearby, change mood, turn toward the player, and track the player with their head at conversational range.
- Added distinct work routines for Lysa, Old Fen, Orin, and Hesta, alongside existing Valdris routines.
- Added smooth turning and bounded movement without NavigationServer pathfinding, keeping the implementation suitable for low-end hardware.
- Kept AI updates on the existing throttled physics tick.

## Validation
- Reviewed the changed function for explicit types on key positions, distances, timers, and destinations.
- Verified resource references and archive integrity.
- Godot engine parsing and live gameplay could not be run in this environment.
