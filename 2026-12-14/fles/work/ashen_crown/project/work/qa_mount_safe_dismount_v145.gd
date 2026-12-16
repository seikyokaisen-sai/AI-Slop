extends SceneTree

const MAIN := preload("res://scenes/main.tscn")
const TEST_SAVE := "user://qa_mount_safe_dismount_v145.cfg"
const TEST_RECOVERY := "user://qa_mount_safe_dismount_v145.recovery.cfg"
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("MOUNT SAFE DISMOUNT QA: " + message)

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
	world.get_node("RetroUI").call("hide_title_screen")
	var player := world.get("player") as CharacterBody3D
	var expansion := world.get_node_or_null("V40OpenWorldExpansion")
	_expect(is_instance_valid(player), "main scene installs the actual player controller")
	_expect(is_instance_valid(expansion), "main scene installs mount controller")
	if not is_instance_valid(player) or not is_instance_valid(expansion):
		await _finish(world, player, expansion)
		return
	player.set_physics_process(false)
	expansion.set_process(false)
	var test_x := 1800.0
	var test_z := 1100.0
	var terrain_y := float(world.call("_streamed_terrain_height", test_x, test_z))
	var floor_body := _box_body("SyntheticMountTestFloor", Vector3(28.0, 1.0, 28.0), Vector3(test_x, terrain_y - 0.5, test_z))
	root.add_child(floor_body)
	var mount := expansion.get("mount_node") as Node3D
	if not is_instance_valid(expansion.get("wind_mount_node")):
		expansion.call("_build_wind_mount")
	var glider := expansion.get("wind_mount_node") as Node3D
	_expect(is_instance_valid(mount) and is_instance_valid(glider), "ground mount and Galestrider prototypes can be created")
	if not is_instance_valid(mount) or not is_instance_valid(glider):
		await _finish(world, player, expansion)
		return
	for _frame in range(2): await physics_frame
	var base := Vector3(test_x, terrain_y + 0.035, test_z)
	_arm_mount(player, expansion, mount, base, false)
	var clear_preview: Variant = expansion.call("_find_safe_dismount_position")
	print("MOUNT_SAFE_DISMOUNT_PROBE preview=%s base=%s mask=%d" % [str(clear_preview), str(base), player.collision_mask])
	expansion.call("_toggle_mount")
	_expect(not bool(expansion.get("mounted")) and not bool(player.get("is_mounted")), "clear ground mount dismount succeeds")
	_expect(player.global_position.distance_to(base) > 1.0, "ground rider exits beside the mount rather than remaining overlapped")
	_expect(is_equal_approx(player.global_position.y, terrain_y + 0.045), "ground dismount settles to the nearby floor surface")
	_expect(expansion.get("mounted_node") == null, "successful dismount clears mounted-node state")

	# Re-arm at the same test point and occupy every authored candidate position.
	var blocked_positions: Array[Vector3] = []
	var forward := Vector3.FORWARD
	var right := Vector3.RIGHT
	var offsets: Array[Vector3] = [right * 1.65, -right * 1.65, -forward * 2.35, forward * 2.35, -forward * 1.55 + right * 1.35, -forward * 1.55 - right * 1.35]
	_arm_mount(player, expansion, mount, base, false)
	for index in range(offsets.size()):
		var point := base + offsets[index]
		blocked_positions.append(point)
		root.add_child(_box_body("DismountBlocker_%d" % index, Vector3(1.35, 2.0, 1.35), Vector3(point.x, terrain_y + 1.0, point.z)))
	for _frame in range(2): await physics_frame
	expansion.call("_toggle_mount")
	_expect(bool(expansion.get("mounted")) and bool(player.get("is_mounted")), "blocked dismount keeps rider mounted")
	_expect(expansion.get("mounted_node") == mount, "blocked dismount preserves the chosen mount")

	# Remove blockers and verify retry succeeds; the failure must not strand a flag.
	for node in root.get_children():
		if str(node.name).begins_with("DismountBlocker_"):
			node.queue_free()
	for _frame in range(2): await physics_frame
	expansion.call("_toggle_mount")
	_expect(not bool(expansion.get("mounted")) and not bool(player.get("is_mounted")), "dismount succeeds after the obstruction is cleared")

	# Galestrider dismounts preserve altitude so its distinct glide route does not
	# snap a rider to a remote terrain sampler or put the capsule inside the ground.
	var airborne := Vector3(test_x, terrain_y + 8.0, test_z)
	_arm_mount(player, expansion, glider, airborne, true)
	expansion.call("_toggle_mount")
	_expect(not bool(expansion.get("mounted")) and not bool(player.get("is_gliding_mount")), "Galestrider dismount clears both mount states")
	_expect(player.global_position.y > terrain_y + 5.0, "Galestrider dismount preserves safe airborne height")
	_expect(expansion.get("mounted_node") == null, "Galestrider dismount clears mounted-node state")

	await _finish(world, player, expansion)

func _arm_mount(player: CharacterBody3D, expansion: Node, mount: Node3D, position: Vector3, gliding: bool) -> void:
	player.velocity = Vector3.ZERO
	player.global_position = position
	player.rotation.y = 0.0
	player.set("yaw", 0.0)
	player.set("is_mounted", true)
	player.set("is_gliding_mount", gliding)
	expansion.set("mounted", true)
	expansion.set("mounted_node", mount)
	mount.global_position = position
	mount.visible = true
	if gliding:
		expansion.set("wind_mount_node", mount)
	else:
		expansion.set("mount_node", mount)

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

func _finish(world: Node, player: Node, expansion: Node) -> void:
	if is_instance_valid(player): player.set_physics_process(true)
	if is_instance_valid(expansion): expansion.set_process(true)
	if is_instance_valid(world): world.queue_free()
	await process_frame
	_remove_file(TEST_SAVE)
	_remove_file(TEST_RECOVERY)
	if failures.is_empty():
		print("MOUNT_SAFE_DISMOUNT_V145_PASS ground_exit_floor_support, blocked_retry, state_preservation, glider_altitude")
		quit(0)
	else:
		push_error("MOUNT_SAFE_DISMOUNT_V145_FAIL count=%d" % failures.size())
		quit(1)
