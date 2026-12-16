extends Node3D
class_name WorldTerrainStreamer

## Runtime terrain extension for the planned Eldervale mainland grid.
## The authored island remains owned by world.gd; generated meshes are clipped
## to the exterior of its legacy sampling envelope and never replace that data.

const SECTOR_SIZE := WorldSectorCatalog.SECTOR_SIZE_METERS
const GRID_STEP := 4.0
const STREAM_RADIUS := 1
const MAX_SECTOR_BUILDS_PER_FRAME := 1
const LEGACY_BOUNDS := WorldSectorCatalog.CURRENT_TERRAIN_ENVELOPE
const EDGE_BLEND_METERS := 180.0
const LEGACY_CLIP_GUARD_METERS := 6.0

var world: Node3D
var active_sectors: Dictionary = {}
var requested_center := Vector2i(999999, 999999)
var pending: Array[Vector2i] = []
var terrain_material: Material
var noise_low := FastNoiseLite.new()
var noise_high := FastNoiseLite.new()
var noise_ridge := FastNoiseLite.new()
var _legacy_sector_nodes: Array[Node3D] = []


func configure(target_world: Node3D, material: Material) -> void:
	world = target_world
	terrain_material = material
	noise_low.seed = 470219
	noise_low.frequency = 0.0018
	noise_low.fractal_octaves = 4
	noise_low.fractal_lacunarity = 2.1
	noise_low.fractal_gain = 0.48
	noise_high.seed = 10837
	noise_high.frequency = 0.018
	noise_high.fractal_octaves = 2
	noise_high.fractal_lacunarity = 2.0
	noise_high.fractal_gain = 0.42
	noise_ridge.seed = 91379
	noise_ridge.frequency = 0.0009
	noise_ridge.fractal_octaves = 3
	noise_ridge.fractal_lacunarity = 2.0
	noise_ridge.fractal_gain = 0.5
	_cache_legacy_sectors()


func _ready() -> void:
	# Streaming must continue behind the title/menu pause so loading a save or
	# starting a journey never exposes the player to an unbuilt nearby sector.
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(true)


func _process(_delta: float) -> void:
	if not is_instance_valid(world) or not is_instance_valid(world.get("player")):
		return
	var player := world.get("player") as Node3D
	var center := WorldSectorCatalog.world_to_sector_coords(player.global_position, "eld_mainland")
	_update_legacy_visibility(player.global_position)
	if center != requested_center:
		requested_center = center
		_refresh_pending()
	var builds := 0
	while not pending.is_empty() and builds < MAX_SECTOR_BUILDS_PER_FRAME:
		var coords: Vector2i = pending.pop_front()
		var key := _key(coords)
		if not active_sectors.has(key) and _in_stream_range(coords, requested_center):
			var tile := _build_sector(coords)
			if tile != null:
				active_sectors[key] = tile
			builds += 1
	_cleanup_distant(requested_center)


func _cache_legacy_sectors() -> void:
	_legacy_sector_nodes.clear()
	for child in world.get_children():
		if child is Node3D and str(child.name).begins_with("TerrainSector_"):
			_legacy_sector_nodes.append(child as Node3D)


func _update_legacy_visibility(player_position: Vector3) -> void:
	var bounds := WorldSectorCatalog.current_terrain_bounds()
	var closest_x := clampf(player_position.x, bounds.position.x, bounds.end.x)
	var closest_z := clampf(player_position.z, bounds.position.y, bounds.end.y)
	var near_legacy := Vector2(player_position.x - closest_x, player_position.z - closest_z).length() <= SECTOR_SIZE * float(STREAM_RADIUS)
	for sector in _legacy_sector_nodes:
		if not is_instance_valid(sector):
			continue
		sector.visible = near_legacy
		for body in sector.find_children("TerrainCollision", "StaticBody3D", true, false):
			var terrain_body := body as StaticBody3D
			terrain_body.collision_layer = 1 if near_legacy else 0
			terrain_body.collision_mask = 1 if near_legacy else 0


func _refresh_pending() -> void:
	pending.clear()
	var wanted: Array[Vector2i] = []
	for dz in range(-STREAM_RADIUS, STREAM_RADIUS + 1):
		for dx in range(-STREAM_RADIUS, STREAM_RADIUS + 1):
			var coords := requested_center + Vector2i(dx, dz)
			if WorldSectorCatalog.is_planned_mainland_sector(coords.x, coords.y):
				wanted.append(coords)
	# Prefer the player sector, then nearer neighbors, for a predictable first load.
	wanted.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var da := maxi(absi(a.x - requested_center.x), absi(a.y - requested_center.y))
		var db := maxi(absi(b.x - requested_center.x), absi(b.y - requested_center.y))
		if da == db:
			return a.y == requested_center.y and a.x == requested_center.x
		return da < db
	)
	for coords in wanted:
		if not active_sectors.has(_key(coords)):
			pending.append(coords)


func _cleanup_distant(center: Vector2i) -> void:
	for key in active_sectors.keys():
		var coords: Vector2i = active_sectors[key].get_meta("sector_coords", Vector2i(999999, 999999))
		if not _in_stream_range(coords, center):
			var node: Node = active_sectors[key]
			active_sectors.erase(key)
			node.queue_free()


func _in_stream_range(coords: Vector2i, center: Vector2i) -> bool:
	return maxi(absi(coords.x - center.x), absi(coords.y - center.y)) <= STREAM_RADIUS \
		and WorldSectorCatalog.is_planned_mainland_sector(coords.x, coords.y)


func _key(coords: Vector2i) -> String:
	return "%d:%d" % [coords.x, coords.y]


func _build_sector(coords: Vector2i) -> Node3D:
	var sector_bounds := WorldSectorCatalog.sector_bounds(coords.x, coords.y)
	var pieces := _subtract_legacy_envelope(sector_bounds)
	if pieces.is_empty():
		return null
	var sector := Node3D.new()
	sector.name = "StreamedTerrain_" + WorldSectorCatalog.sector_id("eld_mainland", coords.x, coords.y).replace("/", "_")
	sector.set_meta("sector_id", WorldSectorCatalog.sector_id("eld_mainland", coords.x, coords.y))
	sector.set_meta("sector_coords", coords)
	sector.set_meta("region_id", WorldSectorCatalog.region_for_world_position(Vector3(sector_bounds.get_center().x, 0.0, sector_bounds.get_center().y)))
	add_child(sector)
	for piece in pieces:
		_add_patch(sector, piece)
	return sector


func _subtract_legacy_envelope(rect: Rect2) -> Array[Rect2]:
	var envelope := Rect2(Vector2(float(LEGACY_BOUNDS[0]), float(LEGACY_BOUNDS[1])), Vector2(float(LEGACY_BOUNDS[2]), float(LEGACY_BOUNDS[3]))).grow(LEGACY_CLIP_GUARD_METERS)
	var overlap := rect.intersection(envelope)
	if overlap.size.x <= 0.001 or overlap.size.y <= 0.001:
		return [rect]
	var result: Array[Rect2] = []
	_add_rect_if_valid(result, Rect2(rect.position.x, rect.position.y, rect.size.x, overlap.position.y - rect.position.y))
	_add_rect_if_valid(result, Rect2(rect.position.x, overlap.end.y, rect.size.x, rect.end.y - overlap.end.y))
	_add_rect_if_valid(result, Rect2(rect.position.x, overlap.position.y, overlap.position.x - rect.position.x, overlap.size.y))
	_add_rect_if_valid(result, Rect2(overlap.end.x, overlap.position.y, rect.end.x - overlap.end.x, overlap.size.y))
	return result


func _add_rect_if_valid(target: Array[Rect2], rect: Rect2) -> void:
	if rect.size.x > 0.001 and rect.size.y > 0.001:
		target.append(rect)


func _add_patch(parent: Node3D, rect: Rect2) -> void:
	var cells_x := maxi(1, ceili(rect.size.x / GRID_STEP))
	var cells_z := maxi(1, ceili(rect.size.y / GRID_STEP))
	var dx := rect.size.x / float(cells_x)
	var dz := rect.size.y / float(cells_z)
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	vertices.resize((cells_x + 1) * (cells_z + 1))
	normals.resize(vertices.size())
	colors.resize(vertices.size())
	uvs.resize(vertices.size())
	for z in range(cells_z + 1):
		var wz := rect.position.y + float(z) * dz
		for x in range(cells_x + 1):
			var wx := rect.position.x + float(x) * dx
			var i := z * (cells_x + 1) + x
			var h := height_at(wx, wz)
			vertices[i] = Vector3(wx, h, wz)
			normals[i] = normal_at(wx, wz)
			colors[i] = world.call("_terrain_surface_tint", wx, wz, h)
			uvs[i] = Vector2(wx / 18.0, wz / 18.0)
	var indices := PackedInt32Array()
	indices.resize(cells_x * cells_z * 6)
	var cursor := 0
	for z in range(cells_z):
		for x in range(cells_x):
			var a := z * (cells_x + 1) + x
			var b := a + 1
			var d := a + cells_x + 1
			var c := d + 1
			# Match the authored world's a,d,b / b,d,c winding.
			indices[cursor] = a
			indices[cursor + 1] = d
			indices[cursor + 2] = b
			indices[cursor + 3] = b
			indices[cursor + 4] = d
			indices[cursor + 5] = c
			cursor += 6
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var visual := MeshInstance3D.new()
	visual.name = "TerrainMesh"
	visual.mesh = mesh
	visual.material_override = terrain_material
	parent.add_child(visual)
	var body := StaticBody3D.new()
	body.name = "TerrainCollision"
	body.collision_layer = 1
	body.collision_mask = 1
	var collision := CollisionShape3D.new()
	collision.name = "TerrainHeightfieldShape"
	var heightfield := HeightMapShape3D.new()
	heightfield.map_width = cells_x + 1
	heightfield.map_depth = cells_z + 1
	var heights := PackedFloat32Array()
	heights.resize(vertices.size())
	for index in range(vertices.size()):
		heights[index] = vertices[index].y
	heightfield.map_data = heights
	collision.shape = heightfield
	collision.scale = Vector3(dx, 1.0, dz)
	collision.position = Vector3(rect.get_center().x, 0.0, rect.get_center().y)
	body.add_child(collision)
	parent.add_child(body)


func height_at(x: float, z: float) -> float:
	var bounds := WorldSectorCatalog.current_terrain_bounds()
	if bounds.has_point(Vector2(x, z)):
		return float(world.call("_terrain_height", x, z))
	var raw := 9.5 + noise_low.get_noise_2d(x, z) * 8.0 + noise_high.get_noise_2d(x, z) * 2.2
	# Region-length ridges and low basins give neighboring sectors a coherent
	# landform instead of a flat 21 km² collision sheet.
	raw += noise_ridge.get_noise_2d(x + 2380.0, z - 611.0) * 13.0
	var ridge_line := 1.0 - absf(noise_low.get_noise_2d(x - 420.0, z + 830.0))
	raw += ridge_line * ridge_line * 9.0
	# Thatchmere sits on a broad, walkable upland saddle; its floor props and
	# authored causeway can use the same sampler at (-1100,-300) and (-980,-300).
	var thaw_bowl := exp(-pow((x + 1100.0) / 205.0, 2.0) - pow((z + 300.0) / 175.0, 2.0))
	var saddle_height := 5.8 + noise_high.get_noise_2d(x, z) * 0.9
	raw = lerpf(raw, saddle_height, clampf(thaw_bowl * 0.93, 0.0, 1.0))
	var outside_distance := _distance_to_legacy_envelope(x, z)
	var blend_t := clampf(outside_distance / EDGE_BLEND_METERS, 0.0, 1.0)
	var blend := blend_t * blend_t * (3.0 - 2.0 * blend_t)
	return lerpf(float(world.call("_terrain_height", x, z)), raw, blend)


func normal_at(x: float, z: float) -> Vector3:
	const OFFSET := 0.5
	var dx := (height_at(x + OFFSET, z) - height_at(x - OFFSET, z)) / (OFFSET * 2.0)
	var dz := (height_at(x, z + OFFSET) - height_at(x, z - OFFSET)) / (OFFSET * 2.0)
	return Vector3(-dx, 1.0, -dz).normalized()


func _distance_to_legacy_envelope(x: float, z: float) -> float:
	var bounds := WorldSectorCatalog.current_terrain_bounds()
	var dx := maxf(maxf(bounds.position.x - x, 0.0), x - bounds.end.x)
	var dz := maxf(maxf(bounds.position.y - z, 0.0), z - bounds.end.y)
	return sqrt(dx * dx + dz * dz)

