# v150 — watershed, quest, and reliability pass

## Changed

- Added an irregular coastline mask to generated mainland terrain, with land-only terrain/collision and a gradual shore profile while preserving legacy and Thatchmere footprints and the nine-sector streaming cap.
- Added a restrained northern-spine and two-watershed overlay to the field chart, beneath existing labels, markers, and routes. It does not expose undiscovered state or add fast travel.
- Reworked The Uncounted into a three-part investigation with a choice about publishing a correction or preserving witness accounts with Elowen. Both outcomes retain the uncertain name, grant the one-time reward, record a Chronicle consequence, and leave the main objective independent.
- Made settings-file parse and write failures visible. Startup no longer overwrites a malformed settings file with defaults; a later successful write clears the notice.
- Kept the Chronicle archive open and displayed retry guidance when a manual save fails.

## Verification

- Godot 4.8 editor import and 60-frame main-scene startup pass on the merged project copy.
- `work/qa_world_topology_v149.gd`, `work/qa_fauna_facing_guard_v149.gd`, `work/qa_uncounted_investigation_v150.gd`, `work/qa_region_topography_v150.gd`, `work/qa_settings_persistence_v150.gd`, and `work/qa_save_error_feedback_v150.gd` pass.
- `git diff --check` passes.

The coastline and chart remain foundations, not a fully authored or content-streamed world. Physical walkability, visible in-world rivers, target-laptop performance, and visual review remain outstanding.
