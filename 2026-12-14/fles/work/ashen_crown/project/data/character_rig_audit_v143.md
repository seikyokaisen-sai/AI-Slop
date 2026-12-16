# Character rig and animation asset audit — v143

## Scope and result

`work/qa_character_rigs_v143.gd` loads 14 current assets in Godot 4.8: Kael, seven named recurring cast members, three story bosses plus Vaelor, and three representative fauna. Its fail-fast run passes mesh, skeleton, skin binding, AnimationPlayer, role-required clip, and nonzero plausible source-bounds checks.

- Every inspected asset has one rendered mesh, a skin bound to a Skeleton3D, and an AnimationPlayer.
- Core named cast rigs range from 20 to 31 bones. The Bell-Mire Bride and Kiln Warden each have 19 bones; Root-Eater has 20. These are structurally articulated, not a visual-quality or deformation approval.
- Story NPCs Mira, Nessa, Aldric, Elowen, and Ysabet expose `idle`, `walk`, `run`, `interact`, `talk`, `gesture`, and `attack`, matching the current authored story-NPC loader contract. Tavin contains `idle`, `walk`, `run`, `talk`, `gesture`, and `inspect_case`. The runtime now attaches this imported rig through the standard `CharacterModel` path, validates its role-specific clip set, and routes story talk/gesture actions through it. `work/qa_tavin_authored_animation_v143.gd` verifies his authored talk and gesture clips play and return to idle.
- Kael's imported rig has `idle`, `walk`, `run`, `attack`, `block`, and `climb` among its clips. It lacks authored `interact`, `talk`, and `gesture`; player action posing currently uses the procedural rig path. This is a known limitation, not a failed runtime loader contract.
- All three inspected fauna expose `idle`, `walk`, and `run`; representative rigs have 13–20 bones.
- Raw imported model bounds range from approximately 1.4 to 3.3 metres in diagonal length. These values do not include runtime actor scale, camera framing, or animation displacement.

## What this does not establish

The harness checks structural import data only. It does not judge silhouette, materials, facial expression, skin-weight deformation, foot sliding, clip timing, combat readability, cinematography, or whether the in-game scaled character looks proportional beside buildings. The inspected three fauna are not a validation of the complete species catalog.

## Next art/animation action

Review the cast and bosses at gameplay camera scale in a posed preview scene, especially mesh deformations at wrists, shoulders, knees, and weapon grips. Review Tavin's authored gesture/talk acting in the actual story scene and decide whether Kael needs authored social interaction clips or a polished procedural set. Do not count this import audit as approval of final models or animation quality.
