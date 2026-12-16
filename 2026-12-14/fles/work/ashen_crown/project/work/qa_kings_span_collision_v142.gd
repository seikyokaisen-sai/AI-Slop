extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	assert(packed != null, "Main scene must load.")
	var game := packed.instantiate()
	root.add_child(game)
	for _frame in range(4):
		await physics_frame
	var bridge_base := Vector3(0.0, float(game.call("_terrain_height", 0.0, -83.0)) + 2.0, -83.0)
	var bridge_offset: Vector3 = game.call("_frontier_offset_for_point", bridge_base)
	var bridge_center := bridge_base + bridge_offset
	var bridge_y := bridge_center.y
	var expected_deck_z := -84.8 + bridge_offset.z
	var deck_body: StaticBody3D
	for node in game.find_children("*", "StaticBody3D", true, false):
		var body := node as StaticBody3D
		if absf(body.global_position.x) > 0.1 or absf(body.global_position.z - expected_deck_z) > 0.03:
			continue
		var collision := body.get_child(0) as CollisionShape3D if body.get_child_count() > 0 else null
		if collision != null and collision.shape is BoxShape3D:
			var box := collision.shape as BoxShape3D
			if box.size.is_equal_approx(Vector3(9.4, 0.22, 1.05)):
				deck_body = body
	assert(deck_body != null, "A King's Span deck plank must have a matching solid collision body.")
	var player := game.get("player") as CharacterBody3D
	assert(player != null, "Player must be present for the bridge probe.")
	var probe_position := Vector3(0.0, bridge_y + 2.0, -84.5 + bridge_offset.z)
	player.global_position = probe_position
	await physics_frame
	await physics_frame
	var query := PhysicsRayQueryParameters3D.create(Vector3(0.0, bridge_y + 3.0, probe_position.z), Vector3(0.0, bridge_y - 3.0, probe_position.z))
	query.collision_mask = 1
	var hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(query)
	assert(not hit.is_empty(), "Bridge ray must hit a solid surface.")
	var hit_position: Vector3 = hit.get("position", Vector3.ZERO)
	assert(hit.get("collider") == deck_body, "Ray must contact the bridge deck rather than only the lower terrain.")
	var expected_deck_top := deck_body.global_position.y + 0.11
	assert(absf(hit_position.y - expected_deck_top) < 0.03, "Ray contact must match the top face of the deck collider.")
	print("KINGS_SPAN_COLLISION_V142_PASS hit_y=", hit_position.y, " deck_top=", expected_deck_top)
	quit()
