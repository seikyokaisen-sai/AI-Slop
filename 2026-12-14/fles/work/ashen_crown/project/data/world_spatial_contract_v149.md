# World Spatial Contract — v149

This is the canonical geography target for Ashen Crown's eventual connected world. It is a design contract, not a claim that the full map, routes, or content are implemented. Keep the established story coordinates and save IDs stable while expanding; any relocation requires an explicit save-migration plan.

## World shape

- Build one main landmass with an irregular coastline and a readable interior watershed, plus only the story-relevant Crownscar and Vesper island approaches. Do not present the current square sector envelope as a finished map.
- Retain the long-range target of roughly 20–25 km² of unique, traversable land, but size the coastline and offshore water around the land rather than counting a rectangular planning envelope as playable acreage. Keep named islands separate from mainland land-area totals.
- Use a connected but asymmetrical silhouette: broad western and southern coasts, an indented tidal reach, a firred northern upland, a broken eastern escarpment, and a high northern spine that bends inland rather than running as a straight wall. Shape bays, headlands, and passes around travel and settlement needs; avoid a uniform oval, repeated lobes, or procedural noise as the only coast authoring.
- A long north-eastern upland watershed feeds two distinct systems: a western river and peat basin that widens into Greyfen's marsh and the Gullwatch harbor; and an eastern/southern drainage that cuts the Cinderwatch escarpment, feeds Sunmere's irrigation terraces, and reaches the Southwatch coast. Water should explain wet ground, bridges, ferry landings, mills, flood defenses, and settlement positions.
- Place the central Ashen Vale at a river crossing above flood level. Put Greyfen where the western river slows and spreads; Blackpine in the northern fir foothills; High Crown along the colder high ridge and its usable passes; Cinderwatch beside exposed ore-bearing rock and an engineered lift; Sunmere downstream on workable terraces; and Southwatch on a storm-facing coast with tide caves. Westreach's harbor uses a sheltered western inlet with a defensible approach. Crownscar and Vesper remain distinct island/coastal destinations with authored reasons and return routes.

## Region transitions and travel

Regions are political and cultural identities; biomes are ecological transitions that may cross their borders. Preserve named transitional country so adjacent regions do not touch as abrupt color bands:

| Route | Natural transition and route logic |
| --- | --- |
| Valdris–Greyfen | Ashen Vale farm lanes descend through the bracken-and-peat Briar March; raised causeways, a tide landing, and Thatchmere explain how people cross wet ground. |
| Valdris–Blackpine–High Crown | Settled river terraces thin into mixed fir woodland, then exposed foothills and a small number of snow-prone passes. |
| Valdris–Cinderwatch–Sunmere | The valley road follows a tributary to quarry shelves and a working lift, then descends through a managed aqueduct and field terraces. |
| Valdris–Westreach | The road tracks a western ridge before dropping to a sheltered harbor; salt cliffs, signal stations, ropewalks, and ferry traffic shape the approach. |
| Sunmere–Southwatch | Irrigated ground gives way to dry scrub, wind-cut salt grass, and sea walls; tide and weather, not an arbitrary gate, determine access to caves. |
| Crownscar–Vesper | The opened campaign route follows a visible coastward approach and a narratively earned crossing; both destinations remain connected to a credible return journey. |

Use natural choke points sparingly. Roads should follow traversable grades and lead toward useful crossings, shelter, work, or settlements. Avoid uniformly spaced hubs, repeated switchbacks, long featureless buffers, and dead-end space whose only purpose is to inflate area. Quiet stretches are deliberate pacing, not missing content.

## v149 terrain foundation

The generated mainland terrain now consumes the authored macro-relief paths in `scripts/world_spatial_contract.gd`:

- The northern spine bends from the north-western upland through the high north-east before turning inland.
- The western drainage leaves the watershed and descends through a broad western valley toward the marsh country.
- The eastern drainage descends around the escarpment toward the southern terraces and coast.

These are elevation guides: each drainage creates a shallow channel and a broader lower floodplain, while the spine lifts nearby terrain. Their influence fades around the existing authored island and Thatchmere corridor, so current hub and save coordinates remain stable. The generated mainland now uses an authored irregular coastline inside the planning grid: terrain and static collision are clipped to the land side, a gradual shore ramp meets sea level, and all-sea sectors create no terrain body. Sea samples have no walkable floor. The 9×9 grid remains a streaming envelope, not a square landmass or an acreage claim. Rendered rivers, detailed passes, settlement routes, and unique playable-land measurement remain open.

## Content fit and production use

- Each major settlement must have a reason to occupy its site: water, defensible ground, a crossing, mineral work, a harbor, a pass, or cultivated land. Its roads, architecture, trade, and local conflicts should reflect that reason.
- Each major route must connect an authored destination and carry at least one optional discovery or encounter, while leaving room for quiet travel. Use landmarks and terrain to teach orientation; the chart supplements rather than replaces them.
- Every region needs a distinct skyline and a gradual approach that previews its geography. Region ownership, ambient audio, materials, vegetation, and NPC routines should change at believable transition country, not at arbitrary sector edges.
- Make the current 512 m sector grid a streaming and authoring aid only. Terrain seams, collisions, quest state, settlement edges, rivers, and roads must cross sector boundaries cleanly. Nearby sectors receive gameplay detail; distant sectors need only low-cost terrain and silhouettes.
- Do not multiply the current coordinates, fill the larger footprint with generic terrain noise, or label empty land as finished. Author a complete route-and-landform sketch, measure unique land separately from envelope area, and prove one long corridor and one full settlement slice before scaling content.

## Story and lore fit

Every geography choice should support a human use and a story pressure: who maintains the bridge, who controls the sluice, why a road is watched, where a displaced family can shelter, and what a landmark means after testimony changes. The landscape must not exist only to funnel Kael between quest markers.

Keep the established canon in `story_canon_v97.md` and `story_bible.md` authoritative. New lore must distinguish confirmed facts from character belief, rumor, institutional propaganda, and unresolved supernatural interpretation. Seed important reveals before they pay off; preserve cause and effect across regions; do not make every local tragedy a single hidden plot. If a new idea contradicts established canon, revise it deliberately and update the canon references rather than silently retconning it.

The campaign's benchmark is classic open-world RPG craft—coherent places, discoverable routes, memorable characters, and quests with consequences—adapted to modern accessibility and save-safe world state. The goal is to exceed that benchmark through original work, not to copy another game's setting, prose, missions, or assets.
