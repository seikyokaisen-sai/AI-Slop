extends SceneTree

const CORRIDOR := preload("res://scripts/thatchmere_corridor.gd")
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("THATCHMERE ROOF QA: " + message)

func _run() -> void:
	var corridor := CORRIDOR.new()
	root.add_child(corridor)
	await process_frame
	var house := corridor.get_node_or_null("TollHouse") as Node3D
	_expect(house != null, "Nine-Bell Toll House retains its story node")
	if house == null:
		await _finish(corridor)
		return

	var house_roof := house.get_node_or_null("NineBellRoof") as MeshInstance3D
	_check_roof(house_roof, 4.35, "Nine-Bell roof")
	_expect(house.get_node_or_null("NineBellRoof_GableLeft_1") is MeshInstance3D, "tollhouse gable has timber rake detailing")
	_expect(house.get_node_or_null("NineBellRoof_RidgeCap") is MeshInstance3D, "tollhouse ridge keeps its timber cap")
	_expect(house.get_node_or_null("NineBellGableFront") is MeshInstance3D and house.get_node_or_null("NineBellGableRear") is MeshInstance3D, "tollhouse keeps plastered triangular end walls")
	var cottage_roofs := 0
	for child in corridor.get_children():
		if child is Node3D and child.has_node("GabledRoof"):
			cottage_roofs += 1
			_check_roof(child.get_node("GabledRoof") as MeshInstance3D, 0.0, "%s cottage roof" % child.name)
			_expect(child.has_node("GableFront") and child.has_node("GableRear"), "%s cottage keeps both gable end faces" % child.name)
	_expect(cottage_roofs == 3, "all three cottages use authored gabled roof geometry")
	_expect(house.get_node_or_null("InteriorFloor") is MeshInstance3D, "tollhouse interior floor node remains available")
	_expect(house.get_node_or_null("LedgerBook") is MeshInstance3D, "inspected toll ledger node remains available")

	var floor := house.get_node("InteriorFloor") as MeshInstance3D
	var floor_box := floor.mesh as BoxMesh
	_expect(floor_box != null and floor_box.size.is_equal_approx(Vector3(13.3, 0.14, 9.3)), "interior floor footprint and traversable clearance are unchanged")
	_expect(_has_south_doorway_clearance(house), "south entrance remains open between its paired lower-wall collision segments")
	_expect(_has_collision_box(house, Vector3(15.8, 0.4, 12.0), Vector3(0, 4.35, 0)), "tollhouse eave collision footprint is preserved")
	_expect(_has_collision_box(house, Vector3(11.0, 2.1, 10.0), Vector3(0, 5.5, 0)), "tollhouse ridge collision footprint is preserved")
	var areas: Dictionary = corridor.get("areas")
	for marker in ["parish_toll_ledger", "parish_lintel_tally", "parish_bell_signal", "parish_noticeboard"]:
		_expect(areas.has(marker), "story interaction marker %s remains registered" % marker)
		if areas.has(marker):
			_expect(str(areas[marker].get_meta("thatchmere_interaction", "")) == marker, "%s keeps its interaction metadata" % marker)
	var actors: Dictionary = corridor.get("actors")
	for actor_name in ["Ada Venn", "Sella Morn", "Reed Marshal"]:
		_expect(actors.has(actor_name), "story cast entry %s remains registered" % actor_name)
	await _finish(corridor)

func _check_roof(roof: MeshInstance3D, min_height: float, description: String) -> void:
	if roof == null:
		_expect(false, "%s mesh exists" % description)
		return
	var array_mesh := roof.mesh as ArrayMesh
	_expect(array_mesh != null and array_mesh.get_surface_count() == 1, "%s is authored triangle mesh geometry, not a box silhouette" % description)
	if array_mesh != null and array_mesh.get_surface_count() == 1:
		var vertices: PackedVector3Array = array_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var highest := min_height
		for vertex in vertices:
			highest = maxf(highest, vertex.y)
		_expect(vertices.size() >= 12 and highest > min_height + 0.5, "%s has a raised ridge and two sloped roof planes" % description)
	var material := roof.material_override as StandardMaterial3D
	_expect(material != null and material.albedo_texture != null, "%s reuses the authored roof texture" % description)

func _has_south_doorway_clearance(house: Node3D) -> bool:
	var left_segment := false
	var right_segment := false
	for child in house.get_children():
		if not (child is StaticBody3D):
			continue
		var body := child as StaticBody3D
		var shape_node := body.get_node_or_null("CollisionShape3D") as CollisionShape3D
		if shape_node == null or not (shape_node.shape is BoxShape3D):
			continue
		var box := shape_node.shape as BoxShape3D
		if is_equal_approx(body.position.y, 2.1) and is_equal_approx(body.position.z, 5.0) and box.size.is_equal_approx(Vector3(4.8, 3.3, 0.45)):
			if body.position.x < 0:
				left_segment = true
			else:
				right_segment = true
	return left_segment and right_segment and house.get_node_or_null("InteriorFloor") != null

func _has_collision_box(parent: Node3D, size: Vector3, at: Vector3) -> bool:
	for child in parent.get_children():
		if not (child is StaticBody3D):
			continue
		var body := child as StaticBody3D
		var shape_node := body.get_node_or_null("CollisionShape3D") as CollisionShape3D
		if shape_node != null and shape_node.shape is BoxShape3D:
			var box := shape_node.shape as BoxShape3D
			if box.size.is_equal_approx(size) and body.position.is_equal_approx(at):
				return true
	return false

func _finish(corridor: Node) -> void:
	if is_instance_valid(corridor):
		corridor.queue_free()
	await process_frame
	if failures.is_empty():
		print("THATCHMERE_ROOFS_V148_PASS roof_meshes, textured_materials, cottage_count, interior_clearance, doorway_collision, story_nodes_and_markers")
		quit(0)
	else:
		push_error("THATCHMERE_ROOFS_V148_FAIL count=%d" % failures.size())
		quit(1)
