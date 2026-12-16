extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const RECOVERY := "user://qa_v142_gullwatch_quay_walk.cfg"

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
	var start_x := -314.0
	var target_x := -352.4
	var start_y := float(game.call("_terrain_height", start_x, 42.0)) + 0.08
	player.global_position = Vector3(start_x, start_y, 42.0)
	player.global_rotation.y = PI / 2.0
	player.set("yaw", PI / 2.0)
	Input.action_press("move_forward")
	for _frame in range(620):
		await physics_frame
	Input.action_release("move_forward")
	var actual_x := player.global_position.x
	var progressed := start_x - actual_x
	print("GULLWATCH_QUAY_WALK start_x=", start_x, " end_x=", actual_x, " progress=", progressed, " target_x=", target_x, " grounded=", player.is_on_floor(), " y=", player.global_position.y)
	assert(player.is_on_floor(), "Kael must stay grounded while crossing the Gullwatch watch-plaza/quay approach.")
	assert(actual_x <= -347.0, "The West Quay approach should be continuously walkable from the harbor bluff.")
	game.queue_free()
	await process_frame
	if FileAccess.file_exists(RECOVERY):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RECOVERY))
	quit(0)
