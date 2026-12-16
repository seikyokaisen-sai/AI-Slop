extends SceneTree

const Spatial := preload("res://scripts/world_spatial_contract.gd")
const Catalog := preload("res://scripts/world_sector_catalog.gd")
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
	_expect(is_equal_approx(Spatial.landform_height_delta(Vector2.ZERO), 0.0), "the authored legacy island remains unchanged")
	_expect(is_equal_approx(Spatial.landform_height_delta(Vector2(-1100.0, -300.0)), 0.0), "Thatchmere's authored corridor remains unchanged")
	_expect(Catalog.world_to_sector_id(Vector3(-1100.0, 0.0, -300.0), "eld_mainland") == "eld_mainland/w03_n01", "the established Thatchmere sector ID remains stable")
	_expect(Catalog.region_for_world_position(Vector3(0.0, 0.0, 40.0)) == "valdris", "the established Valdris region remains stable")
	_expect(Catalog.region_for_world_position(Vector3(-1100.0, 0.0, -300.0)) == "briar_march", "the established Briar March region remains stable")
	_expect(Spatial.mainland_land_distance(Vector2(-1536.0, -300.0)) > 0.0, "the current Thatchmere approach remains on land")
	_expect(Spatial.mainland_land_distance(Vector2(0.0, 0.0)) > 0.0, "the established authored island remains within the mainland land mask")
	_expect(Spatial.mainland_land_distance(Vector2(2200.0, 0.0)) < 0.0, "planned grid sectors beyond the east coast classify as sea")
	for preserved_corner in [
		Vector2(-1536.0, -512.0), Vector2(-512.0, -512.0),
		Vector2(-1536.0, 0.0), Vector2(-512.0, 0.0)
	]:
		_expect(Spatial.mainland_land_distance(preserved_corner) > Spatial.COAST_RAMP_METERS, "the preserved Thatchmere corridor stays clear of the shoreline ramp")
	_expect(Catalog.planned_mainland_sector_coords().size() == 81, "the planned 9x9 grid remains unchanged")

	var ridge_center := Spatial.landform_height_delta(Vector2(-1180.0, -1120.0))
	var ridge_saddle := Spatial.landform_height_delta(Vector2(-1180.0, -1520.0))
	_expect(ridge_center > 25.0, "the northern spine creates a meaningful highland")
	_expect(ridge_center - ridge_saddle > 12.0, "the spine has a readable saddle-to-ridge elevation change")

	for drainage in [
		[Vector2(-920.0, 720.0), Vector2(-920.0, 1020.0), "western"],
		[Vector2(430.0, 1370.0), Vector2(730.0, 1370.0), "eastern"]
	]:
		var channel_point: Vector2 = drainage[0]
		var floodplain_point: Vector2 = drainage[1]
		var label: String = drainage[2]
		var channel_relief := Spatial.landform_height_delta(channel_point)
		var floodplain_relief := Spatial.landform_height_delta(floodplain_point)
		_expect(channel_relief < floodplain_relief - 3.0, "%s drainage has a lower channel and a broad floodplain" % label)

	var max_four_meter_delta := 0.0
	var sample_count := 0
	for z in range(-1984, 2497, 64):
		for x in range(-1984, 2497, 64):
			var point := Vector2(float(x), float(z))
			var height := Spatial.landform_height_delta(point)
			var east_height := Spatial.landform_height_delta(point + Vector2(4.0, 0.0))
			var south_height := Spatial.landform_height_delta(point + Vector2(0.0, 4.0))
			_expect(is_finite(height), "topography remains finite at %s" % [point])
			max_four_meter_delta = maxf(
				max_four_meter_delta,
				maxf(absf(height - east_height), absf(height - south_height))
			)
			sample_count += 1
	_expect(max_four_meter_delta < 1.0, "macro landforms stay smooth at the terrain grid scale (max 4 m delta %.3f)" % max_four_meter_delta)

	var mock_world := TerrainWorldMock.new()
	root.add_child(mock_world)
	var streamer := Streamer.new()
	root.add_child(streamer)
	streamer.configure(mock_world, null)
	_expect(is_equal_approx(streamer.height_at(0.0, 0.0), mock_world._terrain_height(0.0, 0.0)), "legacy terrain samples remain exact")
	var thatchmere_height := streamer.height_at(-1100.0, -300.0)
	_expect(is_equal_approx(thatchmere_height, streamer.height_at(-1100.0, -300.0)), "Thatchmere's current route height remains deterministic")
	_expect(streamer.height_at(2200.0, 0.0) == 0.0, "sea samples resolve to sea level rather than an artificial terrain floor")
	_expect(streamer.height_at(1710.0, -20.0) == 0.0, "the coastline reaches sea level at its authored edge")
	_expect(is_equal_approx(streamer.height_at(1300.0, 0.0), streamer.height_at(1300.0, 0.0)), "generated mainland heights are deterministic")
	_expect(streamer.normal_at(1300.0, 0.0).y > 0.55, "generated mainland terrain remains within a walkable slope at the test sample")
	var coast_inward := Vector2(-1.0, 1.0).normalized()
	var shore_near := Vector2(1610.0, -120.0) + coast_inward * 32.0
	var shore_far := Vector2(1610.0, -120.0) + coast_inward * 100.0
	_expect(Spatial.mainland_land_distance(shore_near) > 0.0, "the shoreline ramp has a landward sample")
	_expect(streamer.height_at(shore_far.x, shore_far.y) > streamer.height_at(shore_near.x, shore_near.y), "the gradual coastline ramp rises inland instead of forming a sheer step")
	_expect(streamer.normal_at(shore_near.x, shore_near.y).y > 0.55, "the generated coast ramp avoids a dangerously steep sample")
	_expect(Streamer.STREAM_RADIUS == 1, "the streaming cap remains a 3x3 sector neighborhood")
	streamer.requested_center = Vector2i(0, 0)
	streamer._refresh_pending()
	_expect(streamer.pending.size() == 9, "one stream refresh requests no more than nine sectors")

	var sea_sector := streamer._build_sector(Vector2i(4, 0))
	_expect(sea_sector == null, "an all-sea planned sector creates neither terrain nor collision")
	var coast_sector := streamer._build_sector(Vector2i(-4, 0))
	_expect(coast_sector != null, "the irregular western shoreline creates a partial land sector")
	if coast_sector != null:
		var coast_shape_node := coast_sector.find_child("TerrainCoastShape", true, false) as CollisionShape3D
		_expect(coast_shape_node != null and coast_shape_node.shape is ConcavePolygonShape3D, "coastal collision uses only the clipped terrain surface")
		if coast_shape_node != null and coast_shape_node.shape is ConcavePolygonShape3D:
			var coast_faces := (coast_shape_node.shape as ConcavePolygonShape3D).get_faces()
			_expect(not coast_faces.is_empty(), "the partial land sector retains collision on its land")
			for face_index in range(0, coast_faces.size(), 3):
				var face_center := (coast_faces[face_index] + coast_faces[face_index + 1] + coast_faces[face_index + 2]) / 3.0
				_expect(Spatial.mainland_land_distance(Vector2(face_center.x, face_center.z)) >= -1.5, "coastal collision faces do not extend into open sea")
				if not failures.is_empty() and failures.size() > 20:
					break

	if failures.is_empty():
		print("WORLD_TOPOLOGY_V149_PASS samples=%d ridge_relief=%.2f max_4m_delta=%.3f legacy_hubs_preserved=yes coast_collision=clipped" % [sample_count, ridge_center, max_four_meter_delta])
		quit(0)
	else:
		push_error("WORLD_TOPOLOGY_V149_FAIL count=%d" % failures.size())
		quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)
