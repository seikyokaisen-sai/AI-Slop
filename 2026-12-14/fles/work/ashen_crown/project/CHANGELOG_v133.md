# v133 — Return to the road

This bug-fix batch closes an interior transition loop found during a focused runtime review.

## Fixed

- Leaving a walk-in room could immediately fire its doorway trigger again. The return placement was only 2.5 m from the trigger center, while each entry area has a 2.3 m radius and overlaps the player capsule. The player could appear to leave and then be sent straight back indoors.
- Interior exits now place the player 4.5 m onto the public side of the authored doorway and sample the local ground height. All 12 current enterable rooms now use the same safe return path.

## Validation

- Godot 4.8 editor import/script scan: pass.
- Godot 4.8 headless startup (300 frames): pass.
- Focused runtime route check: pass for 12 rooms. It exercised each door trigger, room exit marker, proximity activation, the E-key input handler, and return beyond the entry volume. Covered Valdris, Greyfen, Cinderwatch, Gullwatch, Sunmere, Southwatch, Crownscar, and Vesper.
- The headless QA harness logged the existing scene-shutdown ObjectDB/resource cleanup warnings; they did not affect route results or process exit status. Full manual approach/collision checks remain open.

## Still unfinished

- Test reaching each threshold by walking, rather than placing the player at the trigger in the QA harness.
- Review every threshold, wall, furnishing, shoreline, quarry shelf, and cellar interaction in a live game session.
- The playable world, story, art, animation, item system, and authored content remain far short of the full production vision. See the continuation notes and development tracker for measured scope.
