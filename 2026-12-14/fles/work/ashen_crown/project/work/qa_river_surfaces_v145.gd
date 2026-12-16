extends SceneTree

const MAIN := preload("res://scenes/main.tscn")
const TEST_SAVE := "user://qa_river_surfaces_v145.cfg"
const TEST_RECOVERY := "user://qa_river_surfaces_v145.recovery.cfg"
const EXPECTED_SEGMENTS := 11
const SURFACE_OFFSET := 0.04

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("RIVER SURFACE QA: " + message)

func _run() -> void:
	_remove_file(TEST_SAVE)
	_remove_file(TEST_RECOVERY)
	var world := MAIN.instantiate() as Node3D
	world.set("save_path", TEST_SAVE)
	world.set("recovery_save_path", TEST_RECOVERY)
	root.add_child(world)
	current_scene = world
	paused = false
	for _frame in range(18):
		await process_frame
	var expansion := world.get_node_or_null("V40OpenWorldExpansion") as Node3D
	_expect(is_instance_valid(expansion), "main scene installs the regional water builder")
	if not is_instance_valid(expansion):
		await _finish(world)
		return
	var surfaces: Array[MeshInstance3D] = []
	_collect_river_surfaces(expansion, surfaces)
	_expect(surfaces.size() == EXPECTED_SEGMENTS, "three authored channels create eleven named river segments (found %d)" % surfaces.size())
	var route_points := {
		"west_vale_run":[Vector3(-170,0,-170),Vector3(-145,0,-120),Vector3(-130,0,-70),Vector3(-105,0,-25),Vector3(-80,0,35)],
		"sunmere_cut":[Vector3(150,0,-190),Vector3(135,0,-140),Vector3(160,0,-95),Vector3(190,0,-55),Vector3(225,0,-25)],
		"southwatch_rill":[Vector3(-30,0,90),Vector3(-5,0,130),Vector3(15,0,165),Vector3(40,0,205)]
	}
	var routes: Dictionary = {}
	var max_rise := 0.0
	var sloped_segments := 0
	for water in surfaces:
		var river_id := str(water.get_meta("river_id", ""))
		var index := int(water.get_meta("segment_index", -1))
		_expect(not river_id.is_empty(), "%s has a stable river ID" % water.name)
		_expect(bool(water.get_meta("water_visual_only", false)), "%s is marked cosmetic only" % water.name)
		_expect(water.mesh is BoxMesh, "%s uses a low-cost mesh section" % water.name)
		_expect(water.get_node_or_null("CollisionShape3D") == null, "%s has no added collision shape" % water.name)
		var has_collision_child := false
		for child in water.get_children():
			if child is CollisionObject3D:
				has_collision_child = true
		_expect(not has_collision_child, "%s remains visual-only with no collision child" % water.name)
		_expect(route_points.has(river_id), "%s belongs to an authored channel route" % water.name)
		if not route_points.has(river_id):
			continue
		var points: Array = route_points[river_id]
		_expect(index >= 0 and index < points.size() - 1, "%s has a valid segment index" % water.name)
		if index < 0 or index >= points.size() - 1:
			continue
		var point_a: Vector3 = points[index]
		var point_b: Vector3 = points[index + 1]
		var height_a := float(world.call("_streamed_terrain_height", point_a.x, point_a.z))
		var height_b := float(world.call("_streamed_terrain_height", point_b.x, point_b.z))
		var start := Vector3(point_a.x, height_a + SURFACE_OFFSET, point_a.z)
		var finish := Vector3(point_b.x, height_b + SURFACE_OFFSET, point_b.z)
		var horizontal_length := Vector2(finish.x - start.x, finish.z - start.z).length()
		var expected_tangent := (finish - start).normalized()
		var actual_tangent := water.transform.basis.z.normalized()
		_expect(horizontal_length > 0.1, "%s has positive channel length" % water.name)
		_expect(actual_tangent.dot(expected_tangent) > 0.999, "%s mesh axis follows the channel segment" % water.name)
		var actual_horizontal := Vector2(actual_tangent.x, actual_tangent.z).length()
		var actual_grade := actual_tangent.y / maxf(0.001, actual_horizontal)
		var expected_grade := (finish.y - start.y) / maxf(0.001, horizontal_length)
		_expect(absf(actual_grade - expected_grade) < 0.002, "%s surface slope matches its sampled terrain endpoints" % water.name)
		var mesh := water.mesh as BoxMesh
		_expect(absf(mesh.size.z - (finish - start).length() - 2.0) < 0.02, "%s keeps a one-metre overlap beyond both segment joints" % water.name)
		var local_mid := water.position.y
		var expected_mid := (start.y + finish.y) * 0.5
		if absf(local_mid - expected_mid) >= 0.03 or Vector2(water.position.x, water.position.z).distance_to(Vector2((start.x + finish.x) * 0.5, (start.z + finish.z) * 0.5)) >= 0.002:
			print("RIVER_SURFACE_CENTER_DIAG name=%s local_position=%s expected_midpoint=%s endpoint_mid_y=%.5f" % [water.name, str(water.position), str((start + finish) * 0.5), expected_mid])
		_expect(absf(local_mid - expected_mid) < 0.03, "%s midpoint follows the sampled terrain with a small water offset" % water.name)
		_expect(Vector2(water.position.x, water.position.z).distance_to(Vector2((start.x + finish.x) * 0.5, (start.z + finish.z) * 0.5)) < 0.002, "%s center follows the authored path midpoint" % water.name)
		max_rise = maxf(max_rise, absf(finish.y - start.y))
		if absf(finish.y - start.y) > 0.01:
			sloped_segments += 1
		if not routes.has(river_id):
			routes[river_id] = []
		(routes[river_id] as Array).append({"index":index,"start":start,"end":finish})
	_expect(routes.size() == 3, "water segments belong to three named waterways")
	for river_id in routes:
		var segments: Array = routes[river_id]
		segments.sort_custom(func(left: Dictionary, right: Dictionary) -> bool: return int(left["index"]) < int(right["index"]))
		for i in range(segments.size() - 1):
			var current: Dictionary = segments[i]
			var next: Dictionary = segments[i + 1]
			_expect(int(next["index"]) == int(current["index"]) + 1, "%s segment indices are consecutive" % river_id)
			_expect((current["end"] as Vector3).distance_to(next["start"] as Vector3) < 0.001, "%s neighboring surfaces share an exact endpoint" % river_id)
	_expect(sloped_segments > 0, "at least one water segment exercises non-flat terrain alignment")
	print("RIVER_SURFACES_V145_METRICS count=%d routes=%d sloped_segments=%d max_endpoint_rise=%.3fm" % [surfaces.size(), routes.size(), sloped_segments, max_rise])
	await _finish(world)

func _collect_river_surfaces(parent: Node, output: Array[MeshInstance3D]) -> void:
	for child in parent.get_children():
		if child is MeshInstance3D and str(child.name).begins_with("RiverSurface_"):
			output.append(child as MeshInstance3D)
		_collect_river_surfaces(child, output)

func _remove_file(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _finish(world: Node) -> void:
	if is_instance_valid(world):
		world.queue_free()
	await process_frame
	_remove_file(TEST_SAVE)
	_remove_file(TEST_RECOVERY)
	if failures.is_empty():
		print("RIVER_SURFACES_V145_PASS three waterways, terrain-slope alignment, continuous segment joins, visual-only collision semantics")
		quit(0)
	else:
		push_error("RIVER_SURFACES_V145_FAIL count=%d" % failures.size())
		quit(1)
