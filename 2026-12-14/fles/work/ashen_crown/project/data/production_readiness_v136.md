# Production readiness and current gate — v136

The current project is a functioning content prototype, not a production-ready release. This note tracks implemented evidence separately from design targets.

## Implemented in this batch

- Owned gear now stays separate from equipped weapon/armor for the three exercised pickup examples; the Equipment page exposes ownership, comparison, and explicit equip controls. Legacy save keys remain compatible.
- Southwatch has a three-stage witness investigation and three persistent outcomes. Branches alter the Chronicle, codex, follow-up lines, XP and coin.
- Gullwatch's 25-tread quay stair, pier/gangplank alignment and tower landing were adjusted and checked with collision rays.
- Earlier v134/v135 work added four terrain-owned sectors, choice-aware guardian aftermaths, rapid ambience transition safety, and hit/death clips for four boss models.

## Verification

Godot 4.8 editor import/parse and bounded 300-frame startup pass for v136. Focused headless checks passed for gear ownership/equip/save readback, three Southwatch outcomes through a real disk save/load round trip (including reward idempotence and follow-up dialogue), Gullwatch geometry probes, boss rig/clip playback, terrain seam/collider ownership, guardian outcome lines, ambience transitions, and all 12 enterable-room transitions.

These checks do not prove polished visual presentation or full player navigation. Manual review still needs to verify item and quest UI fit, walking up to buildings and climbing the new quay stairs, three story conversations and their aftermath, boss motion in combat, fresh-save continuation through multiple chapters, and performance during a long session on the target laptop. Existing prototype complexity means more defects may remain.

## Map target remains open

The playable footprint is still approximately 0.375 km² against a 40–42 km² working target. The four 512 m terrain sectors are all loaded; there is no runtime sector streaming, distant LOD/horizon layer, region-owned actor/pickup persistence, or authored long-distance Westreach corridor yet. Do not advertise sectorization as a GTA: San Andreas-sized map.

Recommended next production gate: build one authored long-distance region route as a fresh-save vertical slice, including streaming/LOD transitions, reliable roads and collision, a settlement with distinct architecture and enterable purpose-built interiors, a multi-scene quest, memorable NPCs, local animals/enemies, matching score/ambience, meaningful gear rewards, map/tutorial/achievement updates, and save/load. Profile it on the laptop before expanding the same pattern to the remaining regions.
