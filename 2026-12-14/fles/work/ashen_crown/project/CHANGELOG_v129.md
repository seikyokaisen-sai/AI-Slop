# v129 — Working opening and first choice

This is one first-session playability batch: connect title input to the camera/controller, make the first talk reachable, and let the authored choice panel complete without a runtime node lookup failure.

- Named the generated player camera explicitly `Camera3D`. The controller's E targeting path and the opening cinematic's return-to-player-camera path locate this node by name; before this fix Godot generated a name like `@Camera3D@2206`, so neither path could reliably find it.
- Measure fallback talk reach from Kael instead of from the third-person camera behind him. At the 5 m NPC reach, E now continues to respect which visible person is in front of the camera. Nearby non-person objects use a shorter 3.7 m reach.
- Gave the dialogue-choice column an explicit `ChoiceStack` name and updated its lookups. The first conversation previously tried to fetch `ChoicePanel/VBoxContainer/...`; Godot had auto-generated a different name, so Mira advanced the quest and then the first choice crashed.
- Modal choices hide any overlapping field lesson and clear a leftover subtitle. The lesson timer pauses while a choice is open and the lesson can return afterward; a quest-specific follow-up lesson can replace it normally.

## Runtime review

Godot 4.8 runtime sequence: title **Begin the Chronicle** → skip opening → player camera, HUD and physics restored → walk from about 23 m to Mira → player remains grounded within 0.12 m of sampled terrain → contextual `E TALK · MIRA` prompt → press E → quest stage 1 and two response buttons → activate the trust button → choice flag is stored and the choice closes. A 990×557 renderer capture confirms the choice layout after hiding the competing tutorial/subtitle layers. Headless editor import/script scan and bounded 300-frame startup pass without recognized script/parse errors. The managed runner still logs user:// write failures and shutdown cleanup warnings.

This check validates only the opening conversation handoff. It does not establish a complete campaign, normal-profile save/load, all structure/interior collisions, combat mission, or production readiness.
