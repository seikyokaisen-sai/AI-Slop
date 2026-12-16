extends SceneTree

const Catalog := preload("res://scripts/world_sector_catalog.gd")
const Spatial := preload("res://scripts/world_spatial_contract.gd")
const Streamer := preload("res://scripts/world_terrain_streamer.gd")

var failures: Array[String] = []


class TerrainWorldMock extends Node3D:
	func _terrain_height(x: float, z: float) -> float:
		return 3.0 + x * 0.001 + z * 0.002

	func _terrain_surface_tint(_x: float, _z: float, _height: float) -> Color:
		return Color.WHITE


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var mock_world := TerrainWorldMock.new()
	root.add_child(mock_world)
	var streamer := Streamer.new()
	root.add_child(streamer)
	streamer.configure(mock_world, null)

	var western_sector := Node3D.new()
	root.add_child(western_sector)
	streamer._add_river_surfaces(western_sector, Catalog.sector_bounds(-2, 1))
	_check_river(western_sector, "western_river", Catalog.sector_bounds(-2, 1), 18.0, streamer)

	var eastern_sector := Node3D.new()
	root.add_child(eastern_sector)
	streamer._add_river_surfaces(eastern_sector, Catalog.sector_bounds(1, 1))
	_check_river(eastern_sector, "eastern_river", Catalog.sector_bounds(1, 1), 16.0, streamer)

	_expect(
		Spatial.mainland_land_distance(Spatial.WESTERN_DRAINAGE.back()) >= -0.01,
		"the western drainage reaches its authored coast mouth"
	)
	_expect(
		Spatial.mainland_land_distance(Spatial.EASTERN_DRAINAGE.back()) >= -0.01,
		"the eastern drainage reaches its authored coast mouth"
	)

	if failures.is_empty():
		print("STREAMED_RIVERS_V151_PASS watersheds=2 visual_only=yes protected_areas=clear coast_mouths=authored")
		quit(0)
	else:
		push_error("STREAMED_RIVERS_V151_FAIL count=%d" % failures.size())
		quit(1)


func _check_river(
	parent: Node3D,
	river_id: String,
	bounds: Rect2,
	expected_width: float,
	streamer: WorldTerrainStreamer
) -> void:
	var surface := parent.find_child("RiverSurface_" + river_id, false, false) as MeshInstance3D
	_expect(surface != null, "%s creates a streamed mesh in its watershed sector" % river_id)
	if surface == null:
		return
	_expect(surface.get_meta("water_visual_only", false), "%s remains non-colliding visual water" % river_id)
	_expect(surface.is_in_group("streamed_water"), "%s is identifiable as streamed water" % river_id)
	_expect(surface.mesh is ArrayMesh, "%s uses a generated mesh" % river_id)
	if not surface.mesh is ArrayMesh:
		return

	var arrays := (surface.mesh as ArrayMesh).surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	_expect(vertices.size() >= 12, "%s contains multiple channel sections" % river_id)
	_expect(indices.size() == vertices.size() / 4 * 6, "%s has complete indexed channel quads" % river_id)
	if vertices.size() < 4:
		return

	var first_width := Vector2(vertices[0].x - vertices[2].x, vertices[0].z - vertices[2].z).length()
	_expect(is_equal_approx(first_width, expected_width), "%s retains its authored width" % river_id)
	for vertex in vertices:
		var point := Vector2(vertex.x, vertex.z)
		_expect(Spatial.is_mainland_land(point), "%s stays on the land side of the coastline" % river_id)
		_expect(bounds.grow(expected_width).has_point(point), "%s stays within its owning streamed sector" % river_id)
		for preserved_area in Spatial.PRESERVED_AREAS:
			_expect(not preserved_area.has_point(point), "%s avoids preserved terrain and settlement footprints" % river_id)
	for quad_start in range(0, vertices.size(), 4):
		var start_center := (vertices[quad_start] + vertices[quad_start + 2]) * 0.5
		var end_center := (vertices[quad_start + 1] + vertices[quad_start + 3]) * 0.5
		var expected_start_y := streamer.height_at(start_center.x, start_center.z) + Streamer.RIVER_SURFACE_OFFSET
		var expected_end_y := streamer.height_at(end_center.x, end_center.z) + Streamer.RIVER_SURFACE_OFFSET
		_expect(is_equal_approx(vertices[quad_start].y, expected_start_y), "%s follows the sampled terrain at its upstream edge" % river_id)
		_expect(is_equal_approx(vertices[quad_start + 1].y, expected_end_y), "%s follows the sampled terrain at its downstream edge" % river_id)
	_expect(parent.find_children("*", "CollisionObject3D", true, false).is_empty(), "%s adds no water collision" % river_id)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)
