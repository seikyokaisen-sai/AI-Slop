extends SceneTree

const TestWorldScene := preload("res://scenes/main.tscn")
const SAVE_PREFIX := "user://qa_v142_cinematic_slot_"
const SAVE_STATE := "user://qa_v142_cinematic_state.cfg"
const RECOVERY_PATH := "user://qa_v142_cinematic_recovery.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := TestWorldScene.instantiate()
	root.add_child(world)
	current_scene = world
	for _frame in range(5):
		await process_frame
	world.set("save_slot_prefix", SAVE_PREFIX)
	world.set("save_slot_state_path", SAVE_STATE)
	world.set("recovery_save_path", RECOVERY_PATH)
	world.get_node("RetroUI").call("_begin_new_journey")
	var started := false
	for _frame in range(120):
		await process_frame
		if bool(world.get("opening_cinematic_running")):
			started = true
			break
	assert(started, "New Journey should launch its authored opening cinematic.")
	var opening_camera := world.get_node_or_null("OpeningCamera") as Camera3D
	assert(opening_camera != null and is_equal_approx(opening_camera.far, 768.0), "Opening camera should obey the streamed-world render distance.")
	world.set("opening_skip_requested", true)
	var finished := false
	var frames_after_skip := 0
	for frame_number in range(360):
		await process_frame
		frames_after_skip = frame_number + 1
		if not bool(world.get("opening_cinematic_running")):
			finished = true
			break
	assert(finished, "The opening should return control after the skip request.")
	var player := world.get("player") as CharacterBody3D
	var camera := player.find_child("Camera3D", true, false) as Camera3D
	assert(world.get("world_flags").has("opening_seen"), "The skipped opening should still be recorded once.")
	assert(str(world.get("objective")) == "Speak with Mira at the village well.", "New Journey should leave the intended opening objective active.")
	assert(player.is_physics_processing() and not paused, "The player and game tree should resume after the cinematic.")
	assert(camera != null and camera.current, "The player camera should be restored after the cinematic camera is removed.")
	assert((world.get_node("HUD") as CanvasLayer).visible, "Gameplay HUD should return after the opening.")
	print("OPENING_CINEMATIC_V142_PASS frames=", frames_after_skip, " start, skip, story flag/objective, camera and control return")
	world.queue_free()
	await process_frame
	_cleanup()
	quit(0)

func _cleanup() -> void:
	for path in [SAVE_PREFIX + "1.cfg", SAVE_STATE, RECOVERY_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
