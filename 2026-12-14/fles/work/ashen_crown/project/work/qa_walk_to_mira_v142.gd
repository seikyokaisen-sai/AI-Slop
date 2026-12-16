extends SceneTree

const TestWorldScene := preload("res://scenes/main.tscn")
const TEST_RECOVERY_PATH := "user://qa_v142_walk_to_mira.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := TestWorldScene.instantiate()
	root.add_child(world)
	current_scene = world
	for _frame in range(5):
		await process_frame
	world.set("recovery_save_path", TEST_RECOVERY_PATH)
	world.get_node("RetroUI").call("hide_title_screen")
	world.set("opening_cinematic_running", false)
	var player := world.get("player") as CharacterBody3D
	var mira := world.get_node("Mira") as Area3D
	var start := player.global_position
	Input.action_press("move_forward")
	for _frame in range(240):
		await physics_frame
	Input.action_release("move_forward")
	var look_offset := mira.global_position - player.global_position
	var facing_yaw := atan2(-look_offset.x, -look_offset.z)
	player.set("yaw", facing_yaw)
	player.global_rotation.y = facing_yaw
	await physics_frame
	var distance := player.global_position.distance_to(mira.global_position)
	var camera := player.find_child("Camera3D", true, false) as Camera3D
	var target := player.call("_interaction_target_for_camera", camera) as Area3D
	print("WALK_TO_MIRA start=", start, " end=", player.global_position, " distance=", distance, " grounded=", player.is_on_floor())
	assert(player.is_on_floor(), "A continuous walk across the opening village should keep Kael grounded.")
	assert(distance <= 5.0, "A short continuous walk from spawn should bring Mira into talk range.")
	assert(target == mira, "Turning toward Mira should restore the real camera-targeted talk interaction.")
	assert(str(player.call("get_interaction_prompt")).begins_with("E  TALK"), "The talk prompt should appear after walking to the well.")
	player.call("_interact")
	assert(int(world.get("quest_stage")) == 1 and bool(world.get("dialogue_choice_active")), "Walking to Mira and pressing E should advance the opening and present its trust choice.")
	print("WALK_TO_MIRA_V142_PASS: continuous movement, ground contact, camera target, E interaction and trust choice")
	world.queue_free()
	await process_frame
	if FileAccess.file_exists(TEST_RECOVERY_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_RECOVERY_PATH))
	quit(0)
