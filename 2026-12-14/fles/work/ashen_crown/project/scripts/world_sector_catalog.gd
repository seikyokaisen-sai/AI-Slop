extends RefCounted
class_name WorldSectorCatalog

## Stable geography and terrain-sector metadata for the current streaming pass.
## WorldTerrainStreamer builds nearby procedural terrain only; region props,
## NPCs and the legacy authored island remain world-owned content.

const SECTOR_SIZE_METERS := 512.0
# 9 × 9 sectors define the mainland planning envelope (21.23 km²). Two
# nominal 512 m island envelopes sum to 0.52 km². Their current rectangles
# overlap the mainland envelope, so 21.76 km² is a nominal envelope sum, not
# unique land area. Resolve island placement or land masks before acreage claims.
# The Heartfire arena is an instance and is excluded from open-world acreage.
# This is a scale contract only; the current authored island is still ~0.375 km².
const MAINLAND_GRID_COLUMNS := 9
const MAINLAND_GRID_ROWS := 9
const MAINLAND_GRID_MIN_X := -4
const MAINLAND_GRID_MIN_Z := -4
# The zero-anchored 9x9 grid spans [-2048, 2560) on X and Z. Its center is
# offset +256 m because preserving 512 m sector IDs takes priority over shifting
# the current authored island to a half-sector origin.
const CURRENT_TERRAIN_CELLS_X := 256
const CURRENT_TERRAIN_CELLS_Z := 192

# Bounds are X/Z rectangles. The primary island's land is an irregular mask
# within its sampled envelope; its coast bounding box is approximate.
const CURRENT_TERRAIN_ENVELOPE := [-510.0, -390.0, 1020.0, 780.0]
const CURRENT_MAINLAND_COAST_BOUNDS := [-383.0, -315.0, 778.0, 581.0]

# Stable chunk-local origins. For eld_mainland, origin_x/origin_z are the
# sector-ID anchor (0,0), not the southwest edge; use planned_min_* for bounds.
# Crownscar/Vesper are intended as detached chunks, but their current planned
# bounds overlap the mainland envelope. Resolve actual island placement and
# non-overlapping land masks in the spatial contract before authoring those
# sectors. The Crownscar causeway remains owned by the mainland.
const CHUNKS := {
	"eld_mainland": {"label":"Eldervale Mainland", "origin_x":0.0, "origin_z":0.0, "width":4608.0, "depth":4608.0, "planned_min_x":-2048.0, "planned_min_z":-2048.0, "planned":true},
	"crownscar_isle": {"label":"Crownscar Island", "origin_x":384.0, "origin_z":-160.0, "width":512.0, "depth":512.0, "planned":false},
	"vesper_isle": {"label":"Vesper Strand", "origin_x":0.0, "origin_z":-512.0, "width":512.0, "depth":512.0, "planned":false},
	"heartfire_instance": {"label":"Heartfire Arena", "origin_x":768.0, "origin_z":768.0, "width":512.0, "depth":512.0, "planned":false}
}

# Entries contain an approximate center and an advisory rectangle in current
# world coordinates. The classifier below preserves _region_id_at() priority;
# these rectangles are envelopes, not exclusive polygons or sector boundaries.
const CURRENT_REGIONS := [
	{"id":"valdris", "chunk":"eld_mainland", "center_x":0.0, "center_z":40.0, "bounds":[-48.0,-38.0,96.0,228.0]},
	{"id":"greyfen", "chunk":"eld_mainland", "center_x":-145.0, "center_z":12.0, "bounds":[-245.0,-190.0,197.0,380.0]},
	{"id":"cinderwatch", "chunk":"eld_mainland", "center_x":145.0, "center_z":16.0, "bounds":[48.0,-190.0,197.0,380.0]},
	{"id":"blackpine", "chunk":"eld_mainland", "center_x":-24.0, "center_z":-89.0, "bounds":[-70.0,-190.0,140.0,152.0]},
	{"id":"highcrown", "chunk":"eld_mainland", "center_x":16.0, "center_z":-250.0, "bounds":[-383.0,-315.0,778.0,125.0]},
	{"id":"westreach", "chunk":"eld_mainland", "center_x":-285.0, "center_z":-38.0, "bounds":[-383.0,-190.0,138.0,456.0]},
	{"id":"sunmere", "chunk":"eld_mainland", "center_x":280.0, "center_z":-44.0, "bounds":[245.0,-190.0,150.0,456.0]},
	{"id":"southwatch", "chunk":"eld_mainland", "center_x":42.0, "center_z":244.0, "bounds":[-245.0,190.0,490.0,76.0]},
	{"id":"crownscar", "chunk":"crownscar_isle", "center_x":478.0, "center_z":-55.0, "bounds":[407.0,-131.0,142.0,152.0]},
	{"id":"vesper", "chunk":"vesper_isle", "center_x":174.0, "center_z":-480.0, "bounds":[112.0,-546.0,124.0,132.0]},
	{"id":"heartfire", "chunk":"heartfire_instance", "center_x":820.0, "center_z":820.0, "bounds":[785.0,785.0,70.0,70.0]}
]

static func current_terrain_bounds() -> Rect2:
	return _rect_from_array(CURRENT_TERRAIN_ENVELOPE)


static func current_coast_bounds() -> Rect2:
	return _rect_from_array(CURRENT_MAINLAND_COAST_BOUNDS)


static func current_terrain_sample_step() -> Vector2:
	# These values follow the current world.gd sampling envelope and cell counts.
	return Vector2(1020.0 / float(CURRENT_TERRAIN_CELLS_X), 780.0 / float(CURRENT_TERRAIN_CELLS_Z))


static func region_for_world_position(point: Vector3) -> String:
	# Match the present world.gd classifier, including its precedence where
	# rectangular region bands overlap. Keep synchronized until callers migrate.
	if point.x > 750.0 and point.z > 750.0:
		return "heartfire"
	# Thatchmere and the old causeway approach occupy the western expansion
	# corridor. Give this named region priority over the broad High Crown and
	# Westreach bands so the newly streamed land classifies consistently.
	if point.x >= -1536.0 and point.x < -512.0 and point.z >= -512.0 and point.z < 0.0:
		return "briar_march"
	if point.x > 100.0 and point.x < 250.0 and point.z < -400.0:
		return "vesper"
	if point.x > 375.0 and point.z < 30.0 and point.z > -145.0:
		return "crownscar"
	# Keep the authored Thatchmere causeway in the Westreach approach until it
	# crosses the Briar boundary; otherwise the broad latitude band mislabels
	# its middle as High Crown and switches music/ecology on the wrong route.
	if point.x <= -240.0 and point.x >= -512.0 and point.z >= -240.0 and point.z <= -170.0:
		return "westreach"
	if point.z < -190.0:
		return "highcrown"
	if point.x <= -240.0:
		return "westreach"
	if point.x > 245.0:
		return "sunmere"
	if point.z > 190.0:
		return "southwatch"
	if point.z < -38.0 and absf(point.x) < 70.0:
		return "blackpine"
	if point.x < -48.0:
		return "greyfen"
	if point.x > 48.0:
		return "cinderwatch"
	return "valdris"


static func chunk_for_region(region_id: String) -> String:
	match region_id.to_lower():
		"crownscar": return "crownscar_isle"
		"vesper", "vesper strand": return "vesper_isle"
		"heartfire", "the heartfire": return "heartfire_instance"
	return "eld_mainland"


static func chunk_for_world_position(point: Vector3) -> String:
	return chunk_for_region(region_for_world_position(point))


static func world_to_sector_coords(point: Vector3, chunk_id: String = "") -> Vector2i:
	var resolved_chunk := chunk_id if not chunk_id.is_empty() else chunk_for_world_position(point)
	var origin := _chunk_origin(resolved_chunk)
	return Vector2i(
		floori((point.x - origin.x) / SECTOR_SIZE_METERS),
		floori((point.z - origin.y) / SECTOR_SIZE_METERS)
	)


static func world_to_sector_id(point: Vector3, chunk_id: String = "") -> String:
	var resolved_chunk := chunk_id if not chunk_id.is_empty() else chunk_for_world_position(point)
	var coords := world_to_sector_coords(point, resolved_chunk)
	return sector_id(resolved_chunk, coords.x, coords.y)


static func sector_id(chunk_id: String, sector_x: int, sector_z: int) -> String:
	return "%s/%s_%s" % [chunk_id, _axis_id(sector_x, "w", "e"), _axis_id(sector_z, "n", "s")]


static func sector_bounds(sector_x: int, sector_z: int, chunk_id: String = "eld_mainland") -> Rect2:
	var origin := _chunk_origin(chunk_id)
	return Rect2(
		origin.x + float(sector_x) * SECTOR_SIZE_METERS,
		origin.y + float(sector_z) * SECTOR_SIZE_METERS,
		SECTOR_SIZE_METERS,
		SECTOR_SIZE_METERS
	)


static func sectors_intersecting(world_bounds: Rect2, chunk_id: String = "eld_mainland") -> Array[String]:
	var origin := _chunk_origin(chunk_id)
	var normalized := world_bounds.abs()
	var min_x := floori((normalized.position.x - origin.x) / SECTOR_SIZE_METERS)
	var min_z := floori((normalized.position.y - origin.y) / SECTOR_SIZE_METERS)
	var max_x := floori((normalized.end.x - origin.x - 0.001) / SECTOR_SIZE_METERS)
	var max_z := floori((normalized.end.y - origin.y - 0.001) / SECTOR_SIZE_METERS)
	var results: Array[String] = []
	for sector_z in range(min_z, max_z + 1):
		for sector_x in range(min_x, max_x + 1):
			results.append(sector_id(chunk_id, sector_x, sector_z))
	return results


static func current_mainland_sector_ids() -> Array[String]:
	return sectors_intersecting(current_terrain_bounds(), "eld_mainland")


static func planned_mainland_sector_ids() -> Array[String]:
	var results: Array[String] = []
	for sector_z in range(MAINLAND_GRID_MIN_Z, MAINLAND_GRID_MIN_Z + MAINLAND_GRID_ROWS):
		for sector_x in range(MAINLAND_GRID_MIN_X, MAINLAND_GRID_MIN_X + MAINLAND_GRID_COLUMNS):
			results.append(sector_id("eld_mainland", sector_x, sector_z))
	return results


static func planned_mainland_bounds() -> Rect2:
	return Rect2(
		float(MAINLAND_GRID_MIN_X) * SECTOR_SIZE_METERS,
		float(MAINLAND_GRID_MIN_Z) * SECTOR_SIZE_METERS,
		float(MAINLAND_GRID_COLUMNS) * SECTOR_SIZE_METERS,
		float(MAINLAND_GRID_ROWS) * SECTOR_SIZE_METERS
	)


static func planned_mainland_sector_coords() -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for sector_z in range(MAINLAND_GRID_MIN_Z, MAINLAND_GRID_MIN_Z + MAINLAND_GRID_ROWS):
		for sector_x in range(MAINLAND_GRID_MIN_X, MAINLAND_GRID_MIN_X + MAINLAND_GRID_COLUMNS):
			result.append(Vector2i(sector_x, sector_z))
	return result


static func is_planned_mainland_sector(sector_x: int, sector_z: int) -> bool:
	return sector_x >= MAINLAND_GRID_MIN_X and sector_x < MAINLAND_GRID_MIN_X + MAINLAND_GRID_COLUMNS \
		and sector_z >= MAINLAND_GRID_MIN_Z and sector_z < MAINLAND_GRID_MIN_Z + MAINLAND_GRID_ROWS


static func current_region_entry(region_id: String) -> Dictionary:
	for entry in CURRENT_REGIONS:
		if str(entry["id"]) == region_id.to_lower():
			return entry.duplicate(true)
	return {}


static func _rect_from_array(values: Array) -> Rect2:
	return Rect2(float(values[0]), float(values[1]), float(values[2]), float(values[3]))


static func _chunk_origin(chunk_id: String) -> Vector2:
	var chunk: Dictionary = CHUNKS.get(chunk_id, CHUNKS["eld_mainland"])
	return Vector2(float(chunk["origin_x"]), float(chunk["origin_z"]))


static func _axis_id(value: int, negative_prefix: String, positive_prefix: String) -> String:
	var prefix := negative_prefix if value < 0 else positive_prefix
	return "%s%02d" % [prefix, absi(value)]
