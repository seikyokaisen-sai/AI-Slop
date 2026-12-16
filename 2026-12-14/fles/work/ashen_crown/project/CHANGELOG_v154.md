# v154 — HUD and menu visual overhaul

## Changed

- Applied an early-2000s dark-fantasy visual language across shared menus and HUD: iron-charcoal surfaces, worn brass borders, restrained ember action states, and brighter parchment text.
- Strengthened menu panel framing and button hover, pressed, keyboard-focus, and disabled states.
- Added defined slider thumbs/tracks and clearer check-button states for Settings.
- Framed HUD plates and meters consistently and improved label contrast with a subtle shadow.
- Adjusted title and pause-menu sizing for compact viewports without changing menu actions or settings behavior.
- Fixed horizontal and vertical separator themes so dividers render in the correct orientation.
- Added visible evidence markers and clearer Journal trace progress for Gullwatch's Last Signal, plus legacy-save recovery that preserves reward idempotency.

## Verification

- `git diff --check` and secret-pattern scan passed.
- `work/qa_retro_ui_skin_v154.gd` was added to check shared theme states, HUD frames/meters, and settings controls. Godot was not launched due to low available memory; the harness and in-engine visual layout remain unverified.
