# Changelog — v61

## Focus: The Seven Great Dungeons
- Added three connected chambers to each of the seven regional guardian sites: entrance, puzzle/reliquary chamber and guardian arena.
- Built a shared low-cost stone kit with floors, collision walls, door openings, ribs, ceilings and regional chamber lighting.
- Added three rune interactions per dungeon, with visible words and a regional inscription that communicates the required sequence.
- Added sequence validation, reset-on-error behavior and persistent progress through the existing `world_flags` save field.
- Added a regional seal sentinel as an escalation encounter after each puzzle; defeating it reveals the existing regional guardian.
- Sentinel defeat, guardian defeat and puzzle completion restore in the correct order after loading.
- Added optional reliquary caches, a 45-crown reward and seven distinct Chronicle testimonies connecting each region to the Crown's memory harvest.
- Added an exit passage and preserved underground player positions/orientation when saving/loading.
- Corrected expansion save restoration to read current v41 keys first, with v40 fallback compatibility.
- Added dungeon-aware guardian elevation so lunge/chase movement remains on the dungeon floor rather than snapping back to overworld terrain.
- Retained the existing guardian names, boss rewards, combat telegraphs, ordinary enemy behavior and save schema.

## Regional puzzle identities
- Greyfen: bell resonance — Reed, Stone, Bone.
- Cinderwatch: furnace valves — Ash, Ember, Flame.
- Blackpine: root-song — High, Middle, Low.
- High Crown: star alignment — East, North, Fallen.
- Westreach: tide wheel — Ebb, Slack, Flood.
- Sunmere: granary counterweights — Seed, Sheaf, Harvest.
- Southwatch: salt sluice — Brine, Rain, Spring.

## Validation
- Static source review and archive integrity checks only.
- Godot 4.3 is not installed in this environment; editor import, GDScript parser validation, visual inspection and gameplay playtesting remain outstanding.
