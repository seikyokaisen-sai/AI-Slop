extends SceneTree

const TestWorldScene := preload("res://scenes/main.tscn")
const TEST_RECOVERY_PATH := "user://qa_v142_opening_interaction.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := TestWorldScene.instantiate()
	root.add_child(world)
	current_scene = world
	for _frame in range(5):
		await process_frame
	world.set("recovery_save_path", TEST_RECOVERY_PATH)
	var player := world.get("player") as CharacterBody3D
	var ui := world.get_node("RetroUI")
	ui.call("hide_title_screen")
	world.set("opening_cinematic_running", false)
	player.set_physics_process(false)
	var ground_y := float(world.call("_terrain_height", 3.0, -5.0))
	player.global_position = Vector3(3.0, ground_y + 0.08, -5.0)
	player.global_rotation = Vector3.ZERO
	player.set("yaw", 0.0)
	var camera := player.find_child("Camera3D", true, false) as Camera3D
	assert(camera != null)
	camera.make_current()
	await process_frame
	var target := player.call("_interaction_target_for_camera", camera) as Area3D
	assert(target != null and str(target.get_meta("npc_name", "")) == "Mira", "At the well, looking toward Mira should select her as the talk target.")
	assert(str(player.call("get_interaction_prompt")).begins_with("E  TALK"), "The opening HUD should offer a talk prompt for Mira.")
	player.call("_interact")
	assert(int(world.get("quest_stage")) == 1, "Pressing the real interaction path should advance the opening to the mill investigation.")
	assert(bool(world.get("dialogue_choice_active")), "Mira's first conversation should present its trust choice.")
	assert(str(world.get("objective")).contains("old mill"), "The opening interaction should set the next objective.")
	print("OPENING_INTERACTION_V142_PASS: Mira targeting, talk prompt, interaction, choice, objective")
	world.queue_free()
	await process_frame
	if FileAccess.file_exists(TEST_RECOVERY_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_RECOVERY_PATH))
	quit(0)
