# Interior route regression check — v133

## Defect and fix

The player could enter a room but immediately re-enter when leaving it. Entry recorded the trigger center as the return position, and `_leave_interior()` added only 2.5 m. The doorway Area3D has a 2.3 m radius; the player's capsule overlaps that volume, so teleporting back still generated the entry callback.

`_on_door_body_entered()` now selects a return point 4.5 m in front of the door's public side (negative Z, matching the authored doorway facade) and samples the regional terrain height there. `_leave_interior()` uses that point directly. This keeps the player clear of the entry sphere.

## Runtime verification

A temporary headless Godot 4.8 harness instantiated the main scene and exercised all 12 current interior routes:

- Valdris Inn
- Greyfen Archive
- Cinderwatch Smithy
- Gullwatch Barracks
- Sunmere Granary
- Southwatch Tavern
- Gullwatch Harbor Archive
- Tidewatch Inn
- Crownscar Archive
- Vesper Listening House
- Vesper Spring House
- Crownscar Warm Room

For each room, the harness activated the door trigger, waited for the interior and exit marker, moved the player into the exit's proximity area, sent E through the expansion's actual input handler, and confirmed exterior return stayed clear of the same door. All 12 passed.

The harness was removed after the check. Its headless exit emitted ObjectDB/resource cleanup warnings (8 objects and 4 resources); the validation process still exited successfully. The normal full-project check is recorded in `CHANGELOG_v133.md` and `README.md`.

## Remaining gaps

The automated route test places the player at the door trigger; it does not prove the approach is reachable through the actual building geometry. Threshold height, furniture obstruction, exterior walls, quay edges, the Veyron cellar puzzle, and long-session save/load still need hands-on review. The 12-room test is not evidence that every visible building has a designed interior.
