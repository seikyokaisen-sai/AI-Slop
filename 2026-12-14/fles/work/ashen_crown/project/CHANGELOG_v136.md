# v136 — Gear, witness, and wayfinding loops

This batch connects player choices to persistent gear, a regional story, and safer city traversal. These are playable slices, not completion of the full RPG production scope.

## Gear ownership and loadout

- Millwarden Blade, Ashguard Mantle, and Veyron Heirloom pickups now record ownership without silently replacing equipped gear.
- The Equipment page lists owned weapons and armor, offers comparison details, and provides explicit Equip actions. Existing owned-item flags and `weapon_id` / `armor_id` save fields remain in use for compatibility.
- Focused QA passed collecting each test item without loadout changes, deliberately equipping items, and reading back saved ownership/equipped slots. Appearance and quest-reward armor stats still need in-game review.

## Southwatch side story — Names Returned by the Tide

- Added Lantern Keeper Sella and survivor Maren Venn around Old Tovin's lighthouse mystery. The player compares a wick-book, survivor testimony, and the official wreck list; the record called escaped census-transfer families dead.
- Choose to return names to requesting families, publish only names from survivors who consent, or expose the false wreck record while keeping names private. Outcomes persist, update Chronicle/codex and follow-up dialogue, and grant XP/coin.
- All three outcomes passed a real disk save/load round trip. Resolution flags, 140 XP, 35 coins, codex entry and altered follow-up dialogue restored; revisiting an NPC did not award rewards twice. Physical NPC approach and dialogue pacing remain unverified.

## Gullwatch physical fixes

- Rebuilt the quay causeway as 25 traversable treads that follow sampled terrain; tested risers stay at or below 0.4 m.
- Aligned the ferry gangplank with the pier and deck and moved the Sea-Watch tower so its upper landing is not blocked by a fort tower.
- Doorway rays reached both harbor interior triggers before the facade; support probes covered the treads, quay/piers, gangplank, and both tower landing points.
- These are focused collider probes. Player walking/jumping and in-game visual checks are still needed.

## Validation

- Godot 4.8 editor import/script parse and 300-frame startup: pass.
- Gear ownership/equip/save readback, three story outcomes, and Gullwatch doorway/structure collider probes: pass.
- v135 boss skeleton/clip playback, v134 terrain seam/guardian/ambience, and v133 twelve-interior transition checks remain included in the current source.
- The live game still requires manual review of UI layout, walking paths, save/load, boss poses, and low-end session performance.

## Production gaps

- The world remains about 0.375 km². Sector ownership exists, but all four terrain sectors load together; the 40–42 km² target, runtime streaming, distant LODs, and long-distance authored regions are not implemented.
- The full inventory, accessory/loadout breadth, campaigns, bestiary, character animation, audio performances, city vertical slice, and production art remain incomplete. See the master tracker and continuation notes for the roadmap.
