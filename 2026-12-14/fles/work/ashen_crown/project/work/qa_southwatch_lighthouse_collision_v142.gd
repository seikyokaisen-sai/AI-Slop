extends SceneTree

const MainScene := preload("res://scenes/main.tscn")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var game := MainScene.instantiate()
	root.add_child(game)
	for _frame in range(5):
		await physics_frame
	var base_y := float(game.call("_terrain_height", 115.0, 285.0))
	var lighthouse_body: StaticBody3D
	for node in game.find_children("*", "StaticBody3D", true, false):
		var body := node as StaticBody3D
		if body.global_position.distance_to(Vector3(115.0, base_y + 9.0, 285.0)) > 0.25:
			continue
		for child in body.get_children():
			if child is CollisionShape3D and (child as CollisionShape3D).shape is CylinderShape3D:
				lighthouse_body = body
				break
			if is_instance_valid(lighthouse_body):
				break
	assert(is_instance_valid(lighthouse_body), "Southwatch Lighthouse must have a solid cylinder collider matching its visible tower.")
	var origin := Vector3(109.0, base_y + 9.0, 285.0)
	var target := Vector3(121.0, base_y + 9.0, 285.0)
	var query := PhysicsRayQueryParameters3D.create(origin, target)
	query.collision_mask = 1
	var hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(query)
	assert(not hit.is_empty() and hit.get("collider") == lighthouse_body, "A horizontal walk-height ray must stop at the lighthouse tower collider.")
	print("SOUTHWATCH_LIGHTHOUSE_COLLISION_PASS hit=", hit.get("position"), " tower_center=", lighthouse_body.global_position)
	game.queue_free()
	await process_frame
	quit(0)
