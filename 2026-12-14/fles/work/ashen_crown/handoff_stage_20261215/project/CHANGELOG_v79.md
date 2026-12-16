# The Ashen Crown — v79

## Living NPC animation

- Added schedule-aware sleep and occupation animation loops.
- Added ambient fear, prayer, gathering, smithing, sitting and injured-idle clips, plus a greet gesture for future social-event hooks.
- Connected resident dialogue interactions to the talk gesture.
- Kept locomotion, schedule state, and one-shot action locks coordinated so routine animation does not interrupt dialogue/combat actions.

## QA status

Source-level changes only. Godot 4.3 runtime/parser/import verification is still pending; see `data/static_review_v79.txt`.
