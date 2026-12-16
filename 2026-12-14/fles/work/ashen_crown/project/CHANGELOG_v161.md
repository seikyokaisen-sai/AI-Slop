# Changelog v161 — Playable Opening and Gullwatch Routes

- Added a textured, terrain-following earth road from the Valdris village well to the old mill, plus a small roadside MILL ROAD marker.
- Added `work/qa_opening_route_v161.gd`, which uses normal player movement to walk from the intended spawn to Mira, through the Hollowborn encounter, into the mill, and back to Mira.
- The route harness saves and restores recovery checkpoints at the opening and post-seal beats, writes and loads a manual Chronicle from inside the mill, physically walks the recovered return to Mira, and verifies New Journey resets the opening.
- Added a Gate/Market and Quay/Ferry fingerpost at Gullwatch's market-to-harbor junction. Split the ferry's near-side rail around the gangplank, leaving a 2.2 m collision opening so the player can board and return.
- Acceptance passed with Godot 4.8: `qa_opening_route_v161.gd`, `qa_gullwatch_ferry_walk_v161.gd`, `qa_gullwatch_wayfinding_v161.gd`, and the existing `qa_gullwatch_quay_walk_v142.gd`.
- Updated the README, production handoff, and dependency roadmap to distinguish automated route acceptance from remaining human visual/traversal and target-laptop performance checks, and to keep the complete Gullwatch district as the next world gate.

The project remains playable in Godot 4.8; these focused simulations are not a full campaign playthrough or human visual/performance approval. The complete Gullwatch district slice remains open.
