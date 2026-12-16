extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const RECOVERY := "user://qa_v142_greyfen_causeway_walk.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := MainScene.instantiate()
	root.add_child(world)
	for _frame in range(8):
		await physics_frame
	world.set("recovery_save_path", RECOVERY)
	world.get_node("RetroUI").call("hide_title_screen")
	world.set("opening_cinematic_running", false)
	var player := world.get("player") as CharacterBody3D
	var route: Array[Vector3] = []
	for source in [Vector3(-174.0, 0.0, 18.0), Vector3(-164.0, 0.0, 25.0), Vector3(-153.0, 0.0, 33.0), Vector3(-142.0, 0.0, 41.0), Vector3(-131.0, 0.0, 48.0), Vector3(-120.0, 0.0, 56.0), Vector3(-109.0, 0.0, 63.0)]:
		var adjusted: Vector3 = source + world.call("_frontier_offset_for_point", source)
		route.append(Vector3(adjusted.x, float(world.call("_terrain_height", adjusted.x, adjusted.z)), adjusted.z))
	var first_direction := Vector2(route[1].x - route[0].x, route[1].z - route[0].z).normalized()
	var start := Vector3(route[0].x - first_direction.x * 3.0, route[0].y + 0.08, route[0].z - first_direction.y * 3.0)
	player.global_position = start
	player.velocity = Vector3.ZERO
	var min_y := player.global_position.y
	var max_y := player.global_position.y
	var worst_ground_gap := 0.0
	var total_frames := 0
	print("GREYFEN_CAUSEWAY start=", player.global_position, " route_start=", route[0], " route_end=", route[-1])
	for waypoint_index in range(route.size()):
		var target: Vector3 = route[waypoint_index]
		var stagnant_frames := 0
		var prior_position := Vector2(player.global_position.x, player.global_position.z)
		var prior_distance := prior_position.distance_to(Vector2(target.x, target.z))
		while Vector2(player.global_position.x - target.x, player.global_position.z - target.z).length() > 1.1 and total_frames < 2200:
			var flat_delta := Vector2(target.x - player.global_position.x, target.z - player.global_position.z)
			var yaw := atan2(-flat_delta.x, -flat_delta.y)
			player.set("yaw", yaw)
			player.global_rotation.y = yaw
			Input.action_press("move_forward")
			await physics_frame
			total_frames += 1
			min_y = minf(min_y, player.global_position.y)
			max_y = maxf(max_y, player.global_position.y)
			if player.is_on_floor():
				worst_ground_gap = maxf(worst_ground_gap, absf(player.global_position.y - float(world.call("_terrain_height", player.global_position.x, player.global_position.z))))
			var now := Vector2(player.global_position.x, player.global_position.z)
			var current_distance := now.distance_to(Vector2(target.x, target.z))
			if current_distance >= prior_distance - 0.01:
				stagnant_frames += 1
			else:
				stagnant_frames = 0
			prior_position = now
			prior_distance = current_distance
			if stagnant_frames >= 90:
				break
		Input.action_release("move_forward")
		await physics_frame
		print("GREYFEN_CAUSE waypoint=", waypoint_index, " target=", target, " actual=", player.global_position, " floor=", player.is_on_floor(), " stagnant=", stagnant_frames)
		if stagnant_frames >= 90:
			break
	print("GREYFEN_CAUSEWAY_WALK end=", player.global_position, " frames=", total_frames, " floor=", player.is_on_floor(), " y_range=", Vector2(min_y, max_y), " terrain_delta_max=", worst_ground_gap)
	assert(player.is_on_floor(), "Kael must stay grounded on the Greyfen causeway crossing.")
	assert(total_frames < 2200, "The causeway should be continuously walkable from one bank to the other.")
	assert(Vector2(player.global_position.x - route[-1].x, player.global_position.z - route[-1].z).length() <= 1.1, "The player must reach the far bank instead of getting stuck at a causeway segment.")
	assert(min_y > -1.0, "Kael must not fall through the route into the surrounding water.")
	print("GREYFEN_CAUSEWAY_WALK_V142_PASS")
	world.queue_free()
	await process_frame
	if FileAccess.file_exists(RECOVERY):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RECOVERY))
	quit(0)


