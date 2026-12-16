# v155 — roadmap-aligned swarm pass

## Changed

- Unified title, pause, settings, Help, save/load, loading, dialogue, HUD, Journal, equipment, and field-supply surfaces around a clearer early-2000s dark-fantasy visual system.
- Added viewport-clamped overlays, compact layouts, stronger objective/location/interaction hierarchy, focus recovery, persistent remapping, and remapped-input QA coverage.
- Expanded The Last Watch with evidence/outcome/Journal/reward/save-recovery polish and visible beacon/lens aftermath.
- Hardened Hollowborn spawn/reward state across manual save, recovery save, and New Journey paths.
- Cached player camera/spring-arm lookups and bounded local rig, shrine/root, and terrain update work.

## Verification

- Integrated `git diff --check` and static contract checks passed.
- An integrated code-review pass found no significant GDScript, save-state, UI, quest, or streaming findings.
- Godot runtime, actual-laptop performance, and in-engine visual review remain unrun due to available memory and the existing editor process.
