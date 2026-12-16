extends SceneTree

const MAIN_SCENE := preload("res://scenes/main.tscn")
const RECOVERY_PATH := "user://qa_v142_widow_tide_orrery.cfg"
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := MAIN_SCENE.instantiate()
	root.add_child(world)
	current_scene = world
	world.set("recovery_save_path", RECOVERY_PATH)
	world.get_node("RetroUI").call("hide_title_screen")
	for _frame in range(6):
		await physics_frame
	var player := world.get("player") as CharacterBody3D
	var city := world.get_node("V40OpenWorldExpansion/GullwatchCityDistrict")
	var ladder := city.get_node_or_null("WidowTideOrreryLadder") as Area3D
	var inspect := world.get_node_or_null("Widow's Tide Orrery") as Area3D
	_expect(ladder != null, "Gullwatch should provide the authored tide orrery ladder")
	_expect(inspect != null, "The lookout should have a readable tide-channel clue")
	if ladder != null and inspect != null:
		var clue := str(world.call("interact_with", inspect))
		_expect(clue.contains("Crown omitted"), "The lookout clue should connect the landmark to the erased ferry route")
		var start: Vector3 = ladder.get_meta("traversal_start")
		var destination: Vector3 = ladder.get_meta("traversal_destination")
		_expect(absf(destination.y - start.y) >= 4.5 and absf(destination.y - start.y) <= 6.0, "The ladder should reach a plausible lookout height")
		player.global_position = Vector3(start.x, start.y, start.z + 0.5)
		player.velocity = Vector3.ZERO
		player.call("_begin_authored_traversal", ladder)
		for _frame in range(150):
			await physics_frame
			if not bool(player.get("authored_traversal_active")):
				break
		_expect(not bool(player.get("authored_traversal_active")), "The authored climb should complete")
		_expect(player.global_position.distance_to(destination) < 0.2, "The climb should end on the collision-backed lookout deck")
		var ray := PhysicsRayQueryParameters3D.create(destination + Vector3(0, 2.0, 0), destination + Vector3(0, -1.0, 0))
		ray.exclude = [player.get_rid()]
		var hit: Dictionary = world.get_world_3d().direct_space_state.intersect_ray(ray)
		_expect(not hit.is_empty() and absf((hit.get("position") as Vector3).y - destination.y) < 0.3, "The lookout deck should have a solid upper walking surface")
		var down: Area3D
		for child in city.get_children():
			if child is Area3D and str(child.get_meta("traversal_label", "")) == "GULLWATCH QUAY":
				down = child
		_expect(down != null, "The lookout must have a route back to the quay")
		if down != null:
			player.call("_begin_authored_traversal", down)
			for _frame in range(150):
				await physics_frame
				if not bool(player.get("authored_traversal_active")):
					break
			_expect(not bool(player.get("authored_traversal_active")), "The descent should complete")
			var lower: Vector3 = down.get_meta("traversal_destination")
			_expect(player.global_position.distance_to(lower) < 0.2, "The descent should return to the quay foot")
	var quay_start := Vector3(-314.0, float(world.call("_terrain_height", -314.0, 42.0)) + 0.08, 42.0)
	player.global_position = quay_start
	player.global_rotation.y = PI / 2.0
	player.set("yaw", PI / 2.0)
	Input.action_press("move_forward")
	for _frame in range(620):
		await physics_frame
	Input.action_release("move_forward")
	_expect(player.is_on_floor(), "The new lookout must not break grounded harbor traversal")
	_expect(player.global_position.x <= -347.0, "The proven quay approach must remain open beside the lookout")
	if failures.is_empty():
		print("WIDOW_TIDE_ORRERY_V142_PASS  clue, climb, solid deck, descent, existing quay walk")
	else:
		push_error("WIDOW_TIDE_ORRERY_V142_FAIL  " + " | ".join(failures))
		quit(1)
		return
	world.queue_free()
	await process_frame
	if FileAccess.file_exists(RECOVERY_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RECOVERY_PATH))
	quit(0)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)
