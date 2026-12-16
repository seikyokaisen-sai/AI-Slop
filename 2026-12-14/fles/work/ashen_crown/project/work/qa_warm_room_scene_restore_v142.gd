extends SceneTree

const TEST_RECOVERY := "user://qa_v142_warm_room_scene.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	var world := packed.instantiate()
	world.set("recovery_save_path", TEST_RECOVERY)
	root.add_child(world)
	current_scene = world
	for _frame in range(6):
		await process_frame
	var expansion := world.get_node("V40OpenWorldExpansion")
	var flags: Array = world.get("world_flags")
	flags.append("tavin_warm_public_method")
	await process_frame
	var board := expansion.get_node_or_null("WarmRoomChoiceBoard") as Node3D
	assert(board != null, "The live world should build the public-method board after the saved choice state appears.")
	assert(board.get_node("ResidentNoticeText").text.begins_with("THE METHOD IS OPEN"), "The live board should display the public-method outcome.")	
	world.call("save_progress_silent")
	flags.erase("tavin_warm_public_method")
	flags.append("tavin_warm_key_rota")
	for _frame in range(2):
		await process_frame
	board = expansion.get_node_or_null("WarmRoomChoiceBoard") as Node3D
	print("WARM_ROOM_SWITCH flags=", flags, " board=", board.get_meta("choice_id", "missing") if board != null else "missing")
	assert(board != null and str(board.get_meta("choice_id")) == "key_rota", "Changing to the residents' key rota should replace the previous notice.")
	var count := 0
	for child in expansion.get_children():
		if child.name == "WarmRoomChoiceBoard":
			count += 1
	assert(count == 1, "The live expansion should keep exactly one choice notice.")
	world.call("load_recovery")
	for _frame in range(3):
		await process_frame
	flags = world.get("world_flags")
	assert(flags.has("tavin_warm_public_method") and not flags.has("tavin_warm_key_rota"), "Recovery load should restore the saved Warm Room branch." )
	board = expansion.get_node_or_null("WarmRoomChoiceBoard") as Node3D
	assert(board != null and str(board.get_meta("choice_id")) == "public_method", "The live world should rebuild the board from the restored choice.")
	print("WARM_ROOM_SCENE_RESTORE_V142_PASS: choice changes and rebuilds from recovery flags")
	world.queue_free()
	await process_frame
	if FileAccess.file_exists(TEST_RECOVERY):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_RECOVERY))
	quit(0)
