extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const RECOVERY := "user://qa_v161_gullwatch_ferry_walk.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var game := MainScene.instantiate()
	root.add_child(game)
	for _frame in range(6):
		await physics_frame
	game.set("recovery_save_path", RECOVERY)
	game.get_node("RetroUI").call("hide_title_screen")
	game.set("opening_cinematic_running", false)

	var player := game.get("player") as CharacterBody3D
	var quay_y := float(game.call("_terrain_height", -354.0, 42.0)) + 0.35
	var start_x := -352.4
	var start_z := 42.0
	player.global_position = Vector3(start_x, quay_y + 0.08, start_z)
	player.global_rotation.y = PI / 2.0
	player.set("yaw", PI / 2.0)
	for _frame in range(3):
		await physics_frame

	Input.action_press("move_forward")
	for _frame in range(480):
		await physics_frame
		if player.global_position.x <= -382.1:
			break
	Input.action_release("move_forward")
	for _frame in range(3):
		await physics_frame

	var pier_position := player.global_position
	var on_pier := player.is_on_floor() and pier_position.x <= -381.0
	Input.action_press("move_left")
	for _frame in range(180):
		await physics_frame
		if player.global_position.z >= 50.0:
			break
	Input.action_release("move_left")
	for _frame in range(24):
		await physics_frame

	var on_ferry_deck := player.is_on_floor() \
		and player.global_position.x >= -391.5 and player.global_position.x <= -376.5 \
		and player.global_position.z >= 48.0 and player.global_position.z <= 53.0
	var ferry_position := player.global_position

	Input.action_press("move_right")
	for _frame in range(180):
		await physics_frame
		if player.global_position.z <= 42.5:
			break
	Input.action_release("move_right")
	for _frame in range(3):
		await physics_frame
	player.global_rotation.y = -PI / 2.0
	player.set("yaw", -PI / 2.0)

	Input.action_press("move_forward")
	for _frame in range(480):
		await physics_frame
		if player.global_position.x >= start_x - 0.8:
			break
	Input.action_release("move_forward")
	for _frame in range(6):
		await physics_frame

	var returned_to_quay := player.is_on_floor() \
		and absf(player.global_position.x - start_x) <= 2.0 \
		and absf(player.global_position.z - start_z) <= 1.0
	var quay_position := player.global_position
	print(
		"GULLWATCH_FERRY_WALK start=", Vector3(start_x, quay_y + 0.08, start_z),
		" pier=", on_pier, " pier_position=", pier_position,
		" ferry=", ferry_position, " ferry_grounded=", on_ferry_deck,
		" quay_return=", quay_position, " returned=", returned_to_quay,
		" final_grounded=", player.is_on_floor()
	)

	game.queue_free()
	await process_frame
	if FileAccess.file_exists(RECOVERY):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RECOVERY))

	if not on_pier or not on_ferry_deck or not returned_to_quay:
		push_error("Gullwatch ferry route failed: pier=%s deck=%s return=%s; boarding position=%s" % [
			on_pier, on_ferry_deck, returned_to_quay, ferry_position
		])
		quit(1)
		return
	assert(on_pier, "Kael must stay grounded while reaching the Gullwatch ferry pier.")
	assert(on_ferry_deck, "Kael must walk across the gangplank onto the ferry deck and remain grounded.")
	assert(returned_to_quay, "Kael must walk back from the ferry deck to the quay start.")
	quit(0)
