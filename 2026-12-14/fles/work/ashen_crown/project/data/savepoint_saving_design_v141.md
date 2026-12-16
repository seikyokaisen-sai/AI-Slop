# Save-point design — v141 roadmap

## Player-facing intent

Saving should feel like arriving somewhere safe and making a deliberate record, inspired by the ritual of saving at a GTA San Andreas safehouse. The player's physical journey to a stable refuge gives saving a place in the world and makes settlements useful beyond quest markers.

## Proposed loop

1. Reach an authored safe place: the Valdris inn, Gullwatch's Tidewatch Inn, Cinderwatch's guild hearth, Greyfen's dry archive room, and the Crownscar Warm Room when story access opens.
2. Approach its distinctive brass-and-ash chronicle marker and interact. Combat, boss arenas and travel interiors do not offer a world save point.
3. Choose one of several Chronicle slots. An occupied slot preview shows character level/class, region, chapter/active story, and save date. Confirm before replacing an occupied record.
4. Loading a Chronicle restores the saved world, player and relationship/story state; the current session checkpoint remains available until a loaded slot is confirmed.

## Continuity and usability

- Preserve old `user://ashen_crown_save.cfg` saves as slot 1; never silently clear them or a newer slot.
- Keep the full existing configuration schema for equipment, skills, flags, NPC dispositions, map reveals, weather, fauna, and interiors.
- Save only at the marker through ordinary play. An unobtrusive recovery checkpoint may still protect against technical failure, but it must not silently overwrite the player's selected manual slot.
- Show the slot menu from each safehouse and title Load Chronicle. The pause menu can open it as a convenience, but the in-world points remain the expected story-facing ritual.
- Persist current objective/story thread so a restored location and HUD objective agree.

## Current state and blocking integrity issue

The v141 code now has an eight-slot manual-save backend and slot-preview UI, and those paths passed focused headless checks. Chronicle stands have been added to six interior candidates (Valdris Inn, Tidewatch Inn, Greyfen Archive, Cinderwatch Smithy, Southwatch Tavern, and Crownscar Warm Room), but the in-room interaction still needs end-to-end validation.

Manual saves are **not yet protected**: `save_progress_silent()` and F5 still write to the active `save_path`, which can silently replace a manual Chronicle. Before considering the feature complete, redirect recovery/autosave writes to a separate checkpoint file, make it a distinct load-only Last Recovery entry, retarget F5 to that recovery file, and prove manual slots and the original legacy file remain untouched. Keep the eight manual slots independent of recovery. No rest/heal/time-skip effect is promised until the game has a coherent world clock and balancing pass.
