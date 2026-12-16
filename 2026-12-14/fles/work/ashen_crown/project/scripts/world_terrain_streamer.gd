extends Node3D
class_name WorldTerrainStreamer

## Runtime terrain extension for the planned Eldervale mainland grid.
## The authored island remains owned by world.gd; generated meshes are clipped
## to the exterior of its legacy sampling envelope and never replace that data.

const SECTOR_SIZE := WorldSectorCatalog.SECTOR_SIZE_METERS
const SPATIAL_CONTRACT := preload("res://scripts/world_spatial_contract.gd")
const GRID_STEP := 4.0
const STREAM_RADIUS := 1
const MAX_SECTOR_BUILDS_PER_FRAME := 1
const LEGACY_BOUNDS := WorldSectorCatalog.CURRENT_TERRAIN_ENVELOPE
const EDGE_BLEND_METERS := 180.0
const LEGACY_CLIP_GUARD_METERS := 6.0
const COASTLINE := preload("res://scripts/world_spatial_contract.gd")
const RIVER_SAMPLE_SPACING := 6.0
const RIVER_SURFACE_OFFSET := 0.12

var world: Node3D
var active_sectors: Dictionary = {}
var requested_center := Vector2i(999999, 999999)
var pending: Array[Vector2i] = []
var terrain_material: Material
var river_material: ShaderMaterial
var noise_low := FastNoiseLite.new()
var noise_high := FastNoiseLite.new()
var noise_ridge := FastNoiseLite.new()
var _legacy_sector_nodes: Array[Node3D] = []
var _legacy_collision_bodies: Array[StaticBody3D] = []
var _legacy_visibility_initialized := false
var _legacy_is_near := false


func configure(target_world: Node3D, material: Material) -> void:
	world = target_world
	terrain_material = material
	river_material = _create_river_material()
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
		_cleanup_distant(requested_center)
	var builds := 0
	while not pending.is_empty() and builds < MAX_SECTOR_BUILDS_PER_FRAME:
		var coords: Vector2i = pending.pop_front()
		var key := _key(coords)
		if not active_sectors.has(key) and _in_stream_range(coords, requested_center):
			var tile := _build_sector(coords)
			if tile != null:
				active_sectors[key] = tile
			builds += 1


func _cache_legacy_sectors() -> void:
	_legacy_sector_nodes.clear()
	_legacy_collision_bodies.clear()
	_legacy_visibility_initialized = false
	for child in world.get_children():
		if child is Node3D and str(child.name).begins_with("TerrainSector_"):
			var sector := child as Node3D
			_legacy_sector_nodes.append(sector)
			for body in sector.find_children("TerrainCollision", "StaticBody3D", true, false):
				_legacy_collision_bodies.append(body as StaticBody3D)


func _update_legacy_visibility(player_position: Vector3) -> void:
	var bounds := WorldSectorCatalog.current_terrain_bounds()
	var closest_x := clampf(player_position.x, bounds.position.x, bounds.end.x)
	var closest_z := clampf(player_position.z, bounds.position.y, bounds.end.y)
	var distance_x := player_position.x - closest_x
	var distance_z := player_position.z - closest_z
	var stream_distance := SECTOR_SIZE * float(STREAM_RADIUS)
	var near_legacy := distance_x * distance_x + distance_z * distance_z <= stream_distance * stream_distance
	if _legacy_visibility_initialized and near_legacy == _legacy_is_near:
		return
	_legacy_visibility_initialized = true
	_legacy_is_near = near_legacy
	for sector in _legacy_sector_nodes:
		if not is_instance_valid(sector):
			continue
		sector.visible = near_legacy
	for terrain_body in _legacy_collision_bodies:
		if not is_instance_valid(terrain_body):
			continue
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
	var has_land := false
	for piece in pieces:
		has_land = _add_patch(sector, piece) or has_land
	if not has_land:
		sector.queue_free()
		return null
	_add_river_surfaces(sector, sector_bounds)
	return sector


func _add_river_surfaces(parent: Node3D, sector_bounds: Rect2) -> void:
	var rivers: Array[Dictionary] = [
		{"id": "western_river", "points": COASTLINE.WESTERN_DRAINAGE, "width": 18.0},
		{"id": "eastern_river", "points": COASTLINE.EASTERN_DRAINAGE, "width": 16.0}
	]
	for river in rivers:
		var river_id: String = river["id"]
		var points: Array = river["points"]
		var half_width: float = float(river["width"]) * 0.5
		var vertices := PackedVector3Array()
		var normals := PackedVector3Array()
		var uvs := PackedVector2Array()
		var indices := PackedInt32Array()
		var distance_along := 0.0
		for segment_index in range(points.size() - 1):
			var segment_start: Vector2 = points[segment_index]
			var segment_end: Vector2 = points[segment_index + 1]
			var segment := segment_end - segment_start
			var segment_length := segment.length()
			if segment_length <= 0.001:
				continue
			var segment_bounds := Rect2(
				Vector2(minf(segment_start.x, segment_end.x), minf(segment_start.y, segment_end.y)),
				Vector2(absf(segment.x), absf(segment.y))
			)
			if not segment_bounds.grow(half_width + RIVER_SAMPLE_SPACING).intersects(sector_bounds):
				distance_along += segment_length
				continue
			var sample_count := maxi(1, ceili(segment_length / RIVER_SAMPLE_SPACING))
			var direction := segment / segment_length
			for sample_index in range(sample_count):
				var start_distance := segment_length * float(sample_index) / float(sample_count)
				var end_distance := segment_length * float(sample_index + 1) / float(sample_count)
				var start_center := segment_start + direction * start_distance
				var end_center := segment_start + direction * end_distance
				var midpoint := start_center.lerp(end_center, 0.5)
				if not sector_bounds.has_point(midpoint):
					continue
				var start_bank_offset := _river_bank_offset(points, segment_index, start_distance, segment_length, half_width)
				var end_bank_offset := _river_bank_offset(points, segment_index, end_distance, segment_length, half_width)
				var start_left := start_center + start_bank_offset
				var start_right := start_center - start_bank_offset
				var end_left := end_center + end_bank_offset
				var end_right := end_center - end_bank_offset
				if not _is_open_river_point(start_left) \
					or not _is_open_river_point(start_right) \
					or not _is_open_river_point(end_left) \
					or not _is_open_river_point(end_right):
					continue
				var start_surface_y := height_at(start_center.x, start_center.y) + RIVER_SURFACE_OFFSET
				var end_surface_y := height_at(end_center.x, end_center.y) + RIVER_SURFACE_OFFSET
				var start_uv := (distance_along + start_distance) / 14.0
				var end_uv := (distance_along + end_distance) / 14.0
				var first_index := vertices.size()
				for sample in [
					[start_left, start_surface_y, Vector2(0.0, start_uv)],
					[end_left, end_surface_y, Vector2(0.0, end_uv)],
					[start_right, start_surface_y, Vector2(1.0, start_uv)],
					[end_right, end_surface_y, Vector2(1.0, end_uv)]
				]:
					var point: Vector2 = sample[0]
					vertices.append(Vector3(point.x, sample[1], point.y))
					normals.append(Vector3.UP)
					uvs.append(sample[2])
				indices.append_array(PackedInt32Array([
					first_index, first_index + 1, first_index + 2,
					first_index + 1, first_index + 3, first_index + 2
				]))
			distance_along += segment_length
		if indices.is_empty():
			continue
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_TEX_UV] = uvs
		arrays[Mesh.ARRAY_INDEX] = indices
		var river_mesh := ArrayMesh.new()
		river_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var surface := MeshInstance3D.new()
		surface.name = "RiverSurface_" + river_id
		surface.mesh = river_mesh
		surface.material_override = river_material
		surface.add_to_group("streamed_water")
		surface.set_meta("river_id", river_id)
		surface.set_meta("water_visual_only", true)
		surface.set_meta("water_vertex_count", vertices.size())
		parent.add_child(surface)


func _river_bank_offset(points: Array, segment_index: int, distance: float, segment_length: float, half_width: float) -> Vector2:
	var current_direction: Vector2 = (points[segment_index + 1] - points[segment_index]).normalized()
	var incoming_direction := current_direction
	var outgoing_direction := current_direction
	if distance <= 0.001 and segment_index > 0:
		incoming_direction = (points[segment_index] - points[segment_index - 1]).normalized()
	if distance >= segment_length - 0.001 and segment_index + 2 < points.size():
		outgoing_direction = (points[segment_index + 2] - points[segment_index + 1]).normalized()
	var incoming_normal := Vector2(-incoming_direction.y, incoming_direction.x)
	var outgoing_normal := Vector2(-outgoing_direction.y, outgoing_direction.x)
	var miter_normal := (incoming_normal + outgoing_normal).normalized()
	if miter_normal.length_squared() <= 0.001:
		return Vector2(-current_direction.y, current_direction.x) * half_width
	var miter_scale := minf(half_width / maxf(absf(miter_normal.dot(outgoing_normal)), 0.5), half_width * 2.0)
	return miter_normal * miter_scale


func _is_open_river_point(point: Vector2) -> bool:
	if not COASTLINE.is_mainland_land(point):
		return false
	for preserved_area in COASTLINE.PRESERVED_AREAS:
		if preserved_area.has_point(point):
			return false
	return true


func _create_river_material() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_disabled, blend_mix, depth_prepass_alpha;
uniform vec4 water_color : source_color = vec4(0.10, 0.28, 0.34, 0.86);
varying vec2 flow_uv;
void vertex() {
	flow_uv = UV;
	flow_uv.y -= TIME * 0.045;
}
void fragment() {
	float bands = sin(flow_uv.y * 48.0 + sin(flow_uv.x * 6.283) * 1.7);
	float glint = smoothstep(0.56, 0.96, bands);
	ALBEDO = water_color.rgb + vec3(0.08, 0.10, 0.10) * glint;
	ALPHA = water_color.a;
	ROUGHNESS = 0.28;
	METALLIC = 0.05;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	return material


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


func _add_patch(parent: Node3D, rect: Rect2) -> bool:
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
	var land_distances := PackedFloat32Array()
	land_distances.resize(vertices.size())
	for z in range(cells_z + 1):
		var wz := rect.position.y + float(z) * dz
		for x in range(cells_x + 1):
			var wx := rect.position.x + float(x) * dx
			var i := z * (cells_x + 1) + x
			var h := height_at(wx, wz)
			vertices[i] = Vector3(wx, h, wz)
			normals[i] = normal_at(wx, wz)
			var coast_distance := COASTLINE.mainland_land_distance(Vector2(wx, wz))
			land_distances[i] = coast_distance
			colors[i] = _surface_tint(wx, wz, h, coast_distance)
			uvs[i] = Vector2(wx / 18.0, wz / 18.0)
	var indices := PackedInt32Array()
	var faces := PackedVector3Array()
	for z in range(cells_z):
		for x in range(cells_x):
			var a := z * (cells_x + 1) + x
			var b := a + 1
			var d := a + cells_x + 1
			var c := d + 1
			# Match the authored world's upward-facing a,d,b / b,d,c winding.
			_append_land_triangle(a, d, b, vertices, normals, colors, uvs, land_distances, indices, faces)
			_append_land_triangle(b, d, c, vertices, normals, colors, uvs, land_distances, indices, faces)
	if indices.is_empty():
		return false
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
	collision.name = "TerrainCoastShape"
	var terrain_shape := ConcavePolygonShape3D.new()
	terrain_shape.set_faces(faces)
	collision.shape = terrain_shape
	body.add_child(collision)
	parent.add_child(body)
	return true


func _append_land_triangle(
	first_index: int,
	second_index: int,
	third_index: int,
	vertices: PackedVector3Array,
	normals: PackedVector3Array,
	colors: PackedColorArray,
	uvs: PackedVector2Array,
	land_distances: PackedFloat32Array,
	indices: PackedInt32Array,
	faces: PackedVector3Array
) -> void:
	var all_land := land_distances[first_index] >= 0.0 \
		and land_distances[second_index] >= 0.0 \
		and land_distances[third_index] >= 0.0
	if all_land:
		indices.append(first_index)
		indices.append(second_index)
		indices.append(third_index)
		# Concave collision faces need upward normals for downward rays and grounded bodies.
		faces.append(vertices[first_index])
		faces.append(vertices[third_index])
		faces.append(vertices[second_index])
		return
	var points: Array[Vector3] = []
	var distances: Array[float] = []
	points.append(vertices[first_index])
	points.append(vertices[second_index])
	points.append(vertices[third_index])
	distances.append(land_distances[first_index])
	distances.append(land_distances[second_index])
	distances.append(land_distances[third_index])
	var clipped := _clip_triangle_to_land(points, distances)
	if clipped.size() < 3:
		return
	var base := vertices.size()
	for point in clipped:
		var height := height_at(point.x, point.z)
		var coast_distance := COASTLINE.mainland_land_distance(Vector2(point.x, point.z))
		var grounded_point := Vector3(point.x, height, point.z)
		vertices.append(grounded_point)
		normals.append(normal_at(point.x, point.z))
		colors.append(_surface_tint(point.x, point.z, height, coast_distance))
		uvs.append(Vector2(point.x / 18.0, point.z / 18.0))
	for index in range(1, clipped.size() - 1):
		var first := base
		var second := base + index
		var third := base + index + 1
		indices.append_array(PackedInt32Array([first, second, third]))
		faces.append(vertices[first])
		faces.append(vertices[third])
		faces.append(vertices[second])


func _clip_triangle_to_land(points: Array[Vector3], distances: Array[float]) -> Array[Vector3]:
	var result: Array[Vector3] = []
	var previous_index := points.size() - 1
	var previous_point: Vector3 = points[previous_index]
	var previous_distance: float = distances[previous_index]
	for index in range(points.size()):
		var current_point: Vector3 = points[index]
		var current_distance: float = distances[index]
		var previous_inside := previous_distance >= 0.0
		var current_inside := current_distance >= 0.0
		if previous_inside != current_inside:
			result.append(_coast_intersection(previous_point, current_point, previous_distance))
		if current_inside:
			result.append(current_point)
		previous_point = current_point
		previous_distance = current_distance
	return result


func _coast_intersection(start: Vector3, end: Vector3, start_distance: float) -> Vector3:
	var low := 0.0
	var high := 1.0
	var start_is_land := start_distance >= 0.0
	for _iteration in range(10):
		var middle := (low + high) * 0.5
		var point := start.lerp(end, middle)
		var distance := COASTLINE.mainland_land_distance(Vector2(point.x, point.z))
		if (distance >= 0.0) == start_is_land:
			low = middle
		else:
			high = middle
	var point := start.lerp(end, (low + high) * 0.5)
	point.y = height_at(point.x, point.z)
	return point


func _surface_tint(x: float, z: float, height: float, coast_distance: float) -> Color:
	var tint: Color = world.call("_terrain_surface_tint", x, z, height)
	if coast_distance >= 0.0 and coast_distance < COASTLINE.SHORE_TINT_METERS:
		var shore_t := 1.0 - coast_distance / COASTLINE.SHORE_TINT_METERS
		tint = tint.lerp(Color(0.82, 0.78, 0.62), shore_t * 0.8)
	return tint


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
	raw += SPATIAL_CONTRACT.landform_height_delta(Vector2(x, z))
	# Thatchmere sits on a broad, walkable upland saddle; its floor props and
	# authored causeway can use the same sampler at (-1100,-300) and (-980,-300).
	var thaw_bowl := exp(-pow((x + 1100.0) / 205.0, 2.0) - pow((z + 300.0) / 175.0, 2.0))
	var saddle_height := 5.8 + noise_high.get_noise_2d(x, z) * 0.9
	raw = lerpf(raw, saddle_height, clampf(thaw_bowl * 0.93, 0.0, 1.0))
	var outside_distance := _distance_to_legacy_envelope(x, z)
	var blend_t := clampf(outside_distance / EDGE_BLEND_METERS, 0.0, 1.0)
	var blend := blend_t * blend_t * (3.0 - 2.0 * blend_t)
	var terrain_height := lerpf(float(world.call("_terrain_height", x, z)), raw, blend)
	var point := Vector2(x, z)
	if bounds.has_point(point):
		return terrain_height
	var coast_distance := COASTLINE.mainland_land_distance(point)
	if coast_distance < 0.0:
		return 0.0
	var coast_t := clampf(coast_distance / COASTLINE.COAST_RAMP_METERS, 0.0, 1.0)
	coast_t = coast_t * coast_t * (3.0 - 2.0 * coast_t)
	return lerpf(0.0, terrain_height, coast_t)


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

