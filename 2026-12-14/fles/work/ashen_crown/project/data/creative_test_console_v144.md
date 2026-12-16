# Creative Test Console — v144

The console is an explicit development/playtest tool attached to the main scene. It is hidden by default; press **F8** in a running scene to open it. Commands work only after the console is open.

| Code | Effect |
|---|---|
| `FLIGHT` | Toggle free flight/no-clip. Move with WASD, rise with Space, descend with Guard, and boost with Shift. Turning it off restores the player's previous physics and collision settings. |
| `RESTORE` | Refill health, aether, stamina, provisions, and exposure. |
| `WARP <region>` | Jump to a named prototype anchor for testing. It does not discover or unlock the region and does not add a travel system to normal play. Current names include Valdris, Westreach, Greyfen, Thatchmere/Briar, Blackpine, Cinderwatch, Highcrown, Sunmere, Southwatch, Crownscar, and Vesper. |
| `GIVE <item_id> [count]` | Grant a real item by its stable catalog ID; count is capped at 99. |
| `SKIP PARISH` | Resolve the current Thatchmere side story using its community-held record outcome. This is a bounded test shortcut, not a general quest-flag editor. |
| `HELP` | List available commands without enabling the sandbox. |

The first valid cheat marks the current scene as a creative test session. Autosave, manual Chronicle writes, and recovery writes stay disabled for that session even after the console closes. The flag is deliberately not saved. Restart the game to return to a normal saveable session; do not use F8 cheats when you intend to preserve progress made in that run.

The console never teleports the player in ordinary gameplay. Region warps, free flight, item grants, and quest skipping are confined to the explicit F8 testing interface. There is no general arbitrary quest-state mutation command.

## Verification

`work/qa_creative_test_console_v144.gd` checks hidden-by-default behavior, invalid-command safety, flight collision/physics restore, region warp, stable item grants, the Parish skip, sticky sandbox state, and rejection of autosave, manual, Chronicle-slot, and recovery saves.
