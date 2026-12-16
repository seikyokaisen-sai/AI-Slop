# Chronicle slot picker UI (v141)

The title screen's Continue action, the pause menu's Save Checkpoint and Load a Chronicle actions, and safehouse callers can open the same archive with `open_save_slots("load")` or `open_save_slots("save")` on `retro_ui.gd`. The visible slot count comes from the world's `get_save_slots()` result, currently eight.

Each card requests its preview list from `world.gd` using `get_save_slots()` (with `get_save_slot_preview(slot)` as a compatibility fallback). The card shows the chapter, region, level, saved date/time, and current objective. Empty slots are marked as ready. A load action is unavailable for empty or unreadable saves. Unreadable or newer-version saves remain marked as occupied and cannot be overwritten through the UI. Saving into a readable occupied slot asks for a second, explicit replacement confirmation; Escape first cancels that confirmation, then closes the archive. The Back button follows the same close path.

The UI calls `save_to_slot(slot, overwrite)` when available, with the current game's `save_game_to_slot(slot, allow_overwrite)` API as a compatibility path. Loading similarly prefers `load_from_slot(slot)` and falls back to `load_game_from_slot(slot)`. The modal remembers whether it came from the title, pause menu, or live world so closing it restores the prior pause and mouse state. Title Continue now presents the slot picker; Begin a New Journey retains its existing start-new-journey behavior.

Godot 4.8 headless editor and project startup passed. A focused headless UI probe confirmed eight cards, disabled unreadable saves, Escape restoration, overwrite confirmation, and load/save callbacks. A visual layout review at multiple window sizes is still outstanding.
