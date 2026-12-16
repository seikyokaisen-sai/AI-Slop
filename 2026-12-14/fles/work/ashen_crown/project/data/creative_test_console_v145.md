# Creative Test Console and PC Scope — v145

## Test without replaying the campaign

In a running scene, press **F8** to open the session-only test console. Use `WARP <region>` to move to an authored anchor and `GIVE <item_id> [count]` to grant an item. `FLIGHT` enables free movement; `RESTORE` refills survival/combat meters. `SKIP PARISH` resolves The Parish Road with the community-held record. `SKIP SPARE` resolves Sella's ferry-watch follow-up with the resident-call rule, first settling the Parish if needed.

The first cheat locks the running scene into sandbox mode. Autosave, manual Chronicle saves, and recovery saves are suppressed for that session, even after F8 closes. Restart the game to return to an ordinary saveable session. These commands are only for testing; normal gameplay has no region teleport or general quest skip.

Use focused fresh-scene harnesses for checks that require a known starting save, startup state, legacy migration or deterministic save/reload. They are regression tests, not a request to replay the whole campaign. For exploratory checks in a running session, use F8 to reach the needed place or quest state.

## Platform scope

The target is PC/Desktop, including a low-end laptop. Keyboard and mouse are the required input path. Xbox/PlayStation ports, certification and gamepad hardware compatibility are out of scope. Existing optional gamepad bindings may remain if they do not add production work.

## Verification

`work/qa_creative_test_console_v144.gd` covers session isolation, movement/flight restore, region/item tools, Parish and Spare Seat skips, and save suppression.
