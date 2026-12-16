extends SceneTree

const MAIN := preload("res://scenes/main.tscn")
const TEST_SAVE := "user://qa_contextual_mantle_v144.cfg"
const TEST_RECOVERY := "user://qa_contextual_mantle_v144.recovery.cfg"
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("CONTEXTUAL MANTLE QA: " + message)

func _run() -> void:
	_remove_file(TEST_SAVE)
	_remove_file(TEST_RECOVERY)
	var world := MAIN.instantiate() as Node3D
	world.set("save_path", TEST_SAVE)
	world.set("recovery_save_path", TEST_RECOVERY)
	root.add_child(world)
	current_scene = world
	paused = false
	for _frame in range(18): await process_frame
	world.get_node("RetroUI").call("hide_title_screen")
	var player := world.get("player") as CharacterBody3D
	_expect(is_instance_valid(player), "main world installs the real player controller")
	if not is_instance_valid(player):
		await _finish(world)
		return
	var test_x := 1800.0
	var test_z := 1100.0
	var terrain_y := float(world.call("_streamed_terrain_height", test_x, test_z))
	var expansion := world.get_node_or_null("V40OpenWorldExpansion")
	_expect(is_instance_valid(expansion), "mount traversal is installed in the main expansion")
	if is_instance_valid(expansion):
		var mount_ground_y := float(expansion.call("_regional_ground_height", test_x, test_z))
		_expect(is_equal_approx(mount_ground_y, terrain_y), "ground mount terrain sampling matches the streamed terrain surface")
	var floor_top := terrain_y + 1.0
	var floor_body := _box_body("SyntheticTestFloor", Vector3(10.0,1.0,18.0), Vector3(test_x,terrain_y+0.5,test_z))
	root.add_child(floor_body)
	for _frame in range(20): await process_frame
	var low_wall := _box_body("SyntheticLowFence", Vector3(3.0,0.9,0.30), Vector3(test_x,floor_top+0.45,test_z-1.2))
	root.add_child(low_wall)
	for _frame in range(2): await physics_frame
	await _place_player(player, Vector3(test_x,floor_top+0.035,test_z))
	var success_started := await _try_jump_mantle(player)
	_expect(success_started, "forward+jump activates a mantle over a reachable low fence")
	var landing_reached := await _wait_for_traversal_end(player)
	_expect(landing_reached, "low-fence mantle completes and restores normal controller processing")
	_expect(not bool(player.get("authored_traversal_active")), "mantle control lock clears at landing")
	_expect(player.is_on_floor(), "player returns to grounded state after mantling")
	_expect(player.global_position.z < test_z-2.0, "player lands beyond the fence instead of atop its collision")
	var saved_point: Vector3 = world.call("_position_for_save")
	_expect(saved_point.distance_to(player.global_position) < 0.001, "safe save position resolves to the post-mantle player location")
	# Normal movement resumes after the authored motion.
	var landing_z := player.global_position.z
	Input.action_press("move_forward")
	for _frame in range(10): await physics_frame
	Input.action_release("move_forward")
	_expect(player.global_position.z < landing_z-0.12, "forward controls resume after the mantle animation")

	# A wall taller than the explicit mantle bound remains a normal jump target.
	low_wall.queue_free()
	await process_frame
	var high_wall := _box_body("SyntheticHighWall", Vector3(3.0,2.4,0.35), Vector3(test_x,floor_top+1.2,test_z-1.2))
	root.add_child(high_wall)
	await _place_player(player, Vector3(test_x,floor_top+0.035,test_z))
	var high_started := await _try_jump_mantle(player)
	_expect(not high_started and not bool(player.get("authored_traversal_active")), "high walls refuse contextual mantle")
	Input.action_release("move_forward")
	Input.action_release("jump")
	# Restore a predictable test position and make a low fence with a blocked
	# capsule landing area immediately beyond it.
	high_wall.queue_free()
	await process_frame
	var blocked_wall := _box_body("SyntheticBlockedFence", Vector3(3.0,0.9,0.30), Vector3(test_x,floor_top+0.45,test_z-1.2))
	var landing_blocker := _box_body("SyntheticLandingBlocker", Vector3(2.0,2.2,1.2), Vector3(test_x,floor_top+1.1,test_z-3.0))
	root.add_child(blocked_wall)
	root.add_child(landing_blocker)
	for _frame in range(2): await physics_frame
	await _place_player(player, Vector3(test_x,floor_top+0.035,test_z))
	var blocked_started := await _try_jump_mantle(player)
	_expect(not blocked_started and not bool(player.get("authored_traversal_active")), "occupied landing capsule rejects contextual mantle")
	Input.action_release("move_forward")
	Input.action_release("jump")

	# Mount state has its own movement rules; human mantle cannot trigger while mounted.
	player.set("is_mounted",true)
	_expect(not bool(player.call("_try_contextual_mantle")), "mounted movement does not use human mantle")
	_expect(not bool(player.get("authored_traversal_active")), "mount remains outside the human traversal tween")
	player.set("is_gliding_mount",false)
	player.set("ground_mount_hop_cooldown",0.0)
	player.velocity = Vector3.ZERO
	var ground_hop_started := bool(player.call("_try_ground_mount_hop"))
	_expect(ground_hop_started, "ground mount can make a short hop when grounded")
	_expect(is_equal_approx(player.velocity.y, 3.1), "ground mount hop uses bounded lift instead of human jump height")
	_expect(not bool(player.get("authored_traversal_active")), "ground mount hop never starts a human mantle")
	_expect(not bool(player.call("_try_ground_mount_hop")), "ground mount hop cooldown prevents repeated air boosts")
	player.set("is_gliding_mount",true)
	player.set("ground_mount_hop_cooldown",0.0)
	player.velocity = Vector3.ZERO
	_expect(not bool(player.call("_try_ground_mount_hop")), "gliding mount does not use ground mount hop")
	player.set("is_gliding_mount",false)
	player.set("is_mounted",false)
	Input.action_release("sprint")
	Input.action_release("move_forward")
	Input.action_release("jump")
	await _finish(world)

func _try_jump_mantle(player: CharacterBody3D) -> bool:
	Input.action_press("move_forward")
	Input.action_press("jump")
	var started := bool(player.call("_try_contextual_mantle"))
	if not started:
		print("MANTLE_QA_PROBE_MISS floor=%s position=%s input=%s" % [str(player.is_on_floor()),str(player.global_position),str(Input.get_vector("move_left","move_right","move_forward","move_back"))])
	Input.action_release("jump")
	return started

func _wait_for_traversal_end(player: CharacterBody3D) -> bool:
	for _frame in range(90):
		if not bool(player.get("authored_traversal_active")):
			for _settle in range(4): await physics_frame
			return true
		await physics_frame
	return false

func _place_player(player: CharacterBody3D, point: Vector3) -> void:
	player.set_physics_process(false)
	player.velocity = Vector3.ZERO
	player.global_position = point
	player.rotation.y = 0.0
	player.set("yaw",0.0)
	player.set_physics_process(true)
	for _frame in range(55): await physics_frame

func _box_body(body_name: String, dimensions: Vector3, center: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = body_name
	body.position = center
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = dimensions
	shape.shape = box
	body.add_child(shape)
	return body

func _remove_file(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _finish(world: Node) -> void:
	Input.action_release("move_forward")
	Input.action_release("jump")
	Input.action_release("sprint")
	if is_instance_valid(world): world.queue_free()
	await process_frame
	_remove_file(TEST_SAVE)
	_remove_file(TEST_RECOVERY)
	if failures.is_empty():
		print("CONTEXTUAL_MANTLE_V144_PASS low_fence, high_wall_refusal, blocked_landing_refusal, grounded_return, save_position, control_resume, mounted_exclusion, bounded_ground_mount_hop, mount_hop_cooldown, glider_exclusion")
		quit(0)
	else:
		push_error("CONTEXTUAL_MANTLE_V144_FAIL count=%d" % failures.size())
		quit(1)
