extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	assert(packed != null)
	var game := packed.instantiate()
	root.add_child(game)
	for _frame in range(5):
		await physics_frame
	var player := game.get("player") as CharacterBody3D
	var model := game.get("kael_imported_model") as Node3D
	assert(player != null and model != null, "The authored player body and imported model should both exist.")
	var lowest_mesh_y := INF
	var mesh_count := 0
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		mesh_count += 1
		var bounds := mesh_instance.get_aabb()
		for x in [bounds.position.x, bounds.end.x]:
			for y in [bounds.position.y, bounds.end.y]:
				for z in [bounds.position.z, bounds.end.z]:
					var world_corner: Vector3 = mesh_instance.global_transform * Vector3(x, y, z)
					lowest_mesh_y = minf(lowest_mesh_y, world_corner.y)
	assert(mesh_count > 0, "The imported player model should contain renderable mesh instances.")
	var ground_gap := lowest_mesh_y - player.global_position.y
	print("KAEL_GROUND_CONTACT mesh_count=", mesh_count, " player_y=", player.global_position.y, " mesh_min_y=", lowest_mesh_y, " offset=", ground_gap)
	assert(ground_gap > -0.25 and ground_gap < 0.35, "Kael's model feet should align close to the collision body's ground origin.")
	var start_position := player.global_position
	var ui := game.get_node_or_null("RetroUI")
	if ui != null and ui.has_method("hide_title_screen"):
		ui.call("hide_title_screen")
	else:
		paused = false
	player.set_physics_process(true)
	Input.action_press("move_forward")
	for _frame in range(60):
		await physics_frame
	Input.action_release("move_forward")
	var travel := player.global_position.distance_to(start_position)
	print("OPENING_MOVEMENT distance=", travel, " grounded=", player.is_on_floor())
	assert(travel > 1.0, "Holding forward input should move Kael through the opening area.")
	assert(player.is_on_floor(), "Kael should remain grounded while walking on the starter terrain.")
	quit()
