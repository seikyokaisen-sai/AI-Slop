# World Spatial Contract — v144 planning gate

**Status: planning contract only.** This document defines the order and checks for expanding Eldervale. It does not move or resize any current settlement, change terrain, or promise the planned acreage is playable. Read it with `production_baseline_v142.md`, `world_atlas_biome_and_quest_plan_v142.md`, `world_art_audio_pipeline_plan_v142.md`, and `production_handoff_v142.md` before changing coordinates.

## Spatial decisions held stable

- The production target remains **20–25 km² of unique, authored, traversable land**, with routes physically connecting the major destinations. Do not count overlapping rectangles, water, the Heartfire instance, or duplicated envelopes as land area.
- The current 9×9 plan uses 512 m sectors and a zero-based sector-ID anchor. Its envelope is `[-2048, 2560)` in both axes, centered at +256 m; preserve sector IDs. `planned_min_x/z` describe bounds; `origin_x/z` describe the legacy ID anchor.
- The 21.76 km² figure is an envelope sum, not a verified unique area. Crownscar's and Vesper's current 512 m rectangles overlap the mainland envelope. Resolve this with explicit coast/land masks and/or new detached-island bounds, then calculate polygon/mesh area without double-counting. Do not move either region yet.
- Existing authored hub centers remain in prototype coordinates. Current catalog centers cluster roughly around X -285…280 and Z -250…244; Thatchmere at (-1100,-300) is the first connected extension. Do not multiply all coordinates by a constant or move hubs before the route graph, terrain and save conversion are validated.
- There is **no fast travel**. Every connection is a continuous, navigable route by foot, mount, bridge, ferry, road, stairs, lift, or authored transport scene. Ferries and lifts move the character through the world; the map never teleports them.
- Mount traversal is species-specific. Ground mounts may step or hop over modest, clearly reachable obstacles, but must refuse steep ledges, narrow stairs, low interiors, and routes their body cannot fit. A gliding mount uses its own bounded flight/landing rules. Human vault/mantle never applies to a mounted player; no mount ability bypasses a story gate or makes an unreachable ledge reachable by accident.
- A region is a cultural/political territory, a biome is an ecological belt, and a settlement/district is an inhabited node. Labels and boundaries must remain separately defined in map data, music selection, quests, and UI.

## Proposed macro layout — topology before coordinates

Use a coastal and watershed-shaped mainland within the current planning grid. Establish a route graph first; select coordinates only after a height and shoreline pass demonstrates plausible grades, sightlines, water gaps, and travel time.

| Route chain | Spatial role and required transitions | Settlements / landmarks that anchor it |
|---|---|---|
| **Ashen Vale → Sable Downs → Westreach** | The prologue's river valley opens onto exposed chalk and basalt road country; sea visibility grows over distance before the harbor cliffs. | Valdris → Merecross roadstead → Gullwatch's Lower Harbor, Ropewalk, Tide Market, Old Wall, Signal Crown. |
| **Westreach → Briar March → Greyfen** | A working west-to-east crossing leaves the salt coast, climbs onto dry ground, descends into peat shelves and alder floodplain, then joins Greyfen's raised lanes. Thatchmere's current approach is only the first part of this full connection. | Existing Westreach shore approach → Thatchmere / Nine-Bell Toll House → ferry or winter road → Greyfen's Sluice Ring and Raised Archive. |
| **Briar March → Blackpine** | A northward or northeastward upland branch rises from the low wetland through coppice and fir foothills; avoid making Blackpine merely a road sign at the edge of Greyfen. | Thatchmere's winter path → watch/charcoal work sites → Blackpine settlement core, signal posts, root hollows. |
| **Cinderwatch → Embergrass Reach → Sunmere** | A physically legible descent from shale quarry terraces to dry agricultural ground; aqueduct grade and water flow connect industry to crop country. | Cinderwatch Chainlift / quarry galleries → Dovetail and irrigation corridor → Sunmere Golden Steps / Seven-Span Aqueduct. |
| **Southwatch coastal approach** | A separate storm-exposed branch from the southern inland roads, with tide-dependent caves and seawall approaches. Its route should not be a redundant copy of Gullwatch's harbor. | Southwatch, Storm Bell Sea Wall, tide cave, reef flats, old lighthouse. |
| **High Crown / Frostspine pass** | A high-elevation branch leaves the northern forests, climbs through avalanche shelves and winter stores, and terminates at the observatory. Seasonal hazards need sheltered alternatives and guaranteed supplies. | Blackpine foothills → pass inn and avalanche shelters → High Crown observatory / Starless Vault. |
| **Crownscar revelation route** | A chapter-gated road and causeway lead to administrative ruins. The gate is explained by a changed civic route, testimony, or physical danger; it is not an invisible wall or generic boss lock. | Mainland petition road → Census Spire, petition court, counting galleries, warm-room refuge. Current island geometry is unresolved. |
| **Vesper late-game coast** | A later-revealed saltglass shore has a distinct physical approach, shared interiors, and a return route through tide geography. It must be demonstrably separated from the mainland if called an island. | Tide causeway or ferry → listening house, cylinder library, spring houses, wind shelters. Current island geometry is unresolved. |

Heartfire remains an encounter instance rather than part of open-world acreage. Region arrival can be story-gated by a physically visible cause (flood, pass closure, signal danger, administrative control, or an encounter that requires a story-earned capability); the map can show rumors early without promising an accessible route.

## Distance and density targets to test

Do not set distances by scaling the old map. First measure grounded walking speed and the continuous Briar route in play, then set route lengths that meet these pacing targets:

- First-time travel between **major** hubs should usually take several minutes, long enough for terrain and biome identity to change. Test an initial **6–10 minute** walking band for primary hub-to-hub journeys, then adjust by playtest; shorter branches can connect a hamlet to its nearby region core.
- Alternate routes should trade a clear cost: safer but longer road, exposed ridge with a view, tide/ferry timing, difficult climb, or a route unlocked by a quest. They must preserve physical travel and communicate the cost before commitment.
- Every long corridor needs authored pacing landmarks with variable spacing: distant skyline, working stop or shelter, one or two optional stories/ecology clues, and breathing room. Do not place identical POI intervals or quest icons every few metres.
- A low-density stretch still needs shape, navigation, and authored atmosphere (terrain silhouette, weather, sound, tracks, or a useful shelter). It must not be empty filler added to make distances look large.
- City footprints are district networks, not one street renamed as a city. Gullwatch and Cinderwatch each need civic, work, residential, service, and vertical/traversal districts; the other settlements keep their distinct intended scale from the atlas.

## Elevation, water, and sector ownership

For each future region, create a terrain sheet before meshes: coastal shelf and actual waterline; river/flood basin; ridges, passes and settlement plateaus; safe route grades; key sightlines and hidden approaches; and the major route's sector sequence. Terrain, visible materials, collision, vegetation bands, and water must use one authored source.

Every corridor and landmark has one owning region/sector ID, a stable world-state key, a collision owner, and an unload/reload rule. A sector unload must not erase discoveries, NPC decisions, rewards, or district changes. Keep current four authored terrain IDs stable. At most nine nearby terrain sectors are currently active; this is a terrain streamer only. Regional props, buildings, NPC schedules, animals, and quest actors still need a bounded content-streaming design.

The existing Briar March corridor is a reference slice, not proof of the entire map. Its current shore approach classifies as Westreach and its Thatchmere end as Briar March. The full intended Briar route must eventually join the Blackpine and Greyfen settlement cores without a classification seam, empty gap, duplicated terrain collision, or instant transition.

## Existing-save migration contract

Coordinate expansion is a versioned migration, not a global scale multiplier.

1. Add an explicit world-layout version to the save data while preserving story flags, Chronicle slots, recovery state, equipment, inventory, discoveries, and quest outcomes.
2. Make a copy of an old save set before migration. Test all eight manual Chronicle slots, the separate recovery file, missing/older fields, and interrupted writes. Keep the source files untouched until a migrated copy has been loaded and saved successfully.
3. Map old player positions through a named-region/settlement anchor table, not a blanket transform. If a legacy point lands inside new solid geometry or outside valid land, choose the nearest safe point in the same region and preserve a clear physical return route. Record the migration once so repeated loads do not move the player again.
4. Preserve authored quest and settlement state by stable IDs. A relocation must not change mission completion, NPC choice, discovery, or reward ownership. Test doorway/interior return positions as well as exterior positions.
5. Any old save whose point cannot be safely mapped must fail with a clear recovery option and retain the untouched original. Never silently reset story state or overwrite the only valid save.

## Spatial implementation gate

Do not move the current towns until these artifacts and checks are complete:

1. A versioned region/biome/settlement polygon sheet that fits the grid and identifies actual unique land area. Include Crownscar and Vesper land masks/bounds that no longer overlap other land.
2. A route graph with named edges, travel mode, route length, expected first-time walking time, elevation range, hazard, story lock cause, alternate path, and sectors crossed.
3. A district footprint and vertical-section plan for each city, plus the approach silhouette and transition-biome ownership for each hub.
4. A save migration table mapping each legacy settlement, interior, recovery point, and player position to its new region anchor and safe landing rule.
5. A prototype placement in a separate project copy. Do not edit canonical town coordinates until that copy passes the checks below.

## Future QA checklist

- **Area and bounds:** calculate unique land from non-overlapping masks; assert all land and route nodes fit the planned bounds, all stable IDs remain unique, and the Heartfire instance is excluded.
- **Topology:** graph traversal reaches every intended hub by physical edges; no route references a missing biome/settlement/sector; chapter gates have their physical cause and fail-forward path.
- **Distance:** run continuous, grounded movement on the actual player controller across each representative corridor. Measure time, slope and boundary changes; waypoint teleports do not count as a traversal pass.
- **Terrain and water:** compare visible surface, collision, ground-height sampler and waterline along route samples and sector seams; inspect bridges, tide paths, ladders, stairs, falls, interiors, and return exits.
- **Streaming:** cross sector boundaries in both directions; assert bounded terrain and content residency; save/reload after crossing; no double collision, floating prop, missing actor, or duplicated clue.
- **Density and identity:** at each route segment, list the distinct biome/ecology/structure/story/audio purpose; remove redundant filler; check landmarks are not visible as adjacent blocks across a supposedly long journey.
- **No fast travel:** inspect map, quest, mount, ferry, and loading interactions to ensure they do not skip world space; travel services move through the authored route.
- **Mount traversal:** test each mount's body clearance, slope limit, small-step/hop affordances, landing/recharge behavior, door/interior refusal, and safe dismount on both sides of route blockers. Confirm a mount cannot enter a path designed for a human-only mantle.
- **Migration:** run copied old saves through every manual slot and recovery; compare quest flags, inventory, gear, region, interior return, and exact save integrity before/after.
- **Laptop budget:** measure load hitch, frame time, memory, active actors, draw calls and audio decode in the densest city and on the longest transition route using the actual target device.

**Unlock condition:** only after the spatial sheet and project-copy migration pass should an implementation batch relocate the legacy hubs or author distant city districts. Until then, keep production coordinates stable and build the next content slice without pretending the envelope is finished land.
