# v157 — Tavin's No Passenger List

## Changed

- Added the optional *No Passenger List* story beat after Tavin's Greyfen chapter, reusing Gullwatch's existing ferry manifest, Ferryman Corin, and Harbor Clerk Maraen.
- Added three evidence beats: the manifest's load-mark contradiction, the crew's account of Tavin's deck-lock repair and delayed crossing, and the clerk's account of the edited cargo tally.
- Added sealed-manifest, false-cargo-tally, and public-challenge outcomes with distinct persisted harbor/NPC aftermath. The quest never writes passenger identities and does not replace the main objective or unlock Crownscar.
- Added a ferry-cabin slate that reflects the saved outcome, restores on Continue, and clears when story flags reset. The Field Journal tracks the three evidence beats and records the final custody choice.
- Made the ferry manifest's existing noticeboard interaction handle this story specifically instead of accidentally starting the unrelated village noticeboard quest.
- Added focused QA for start gating, evidence/reward idempotence, all three choices, private passenger identities, Journal status, visible aftermath/reset, and recovery-checkpoint Continue.

## Verification

- `work/qa_tavin_no_passenger_list_v157.gd` passed under Godot 4.8. The headless harness reports existing ObjectDB/resource cleanup warnings at shutdown.
- Target-laptop performance, visual review, and the designed timed landing/breakwater sequence remain outstanding.
