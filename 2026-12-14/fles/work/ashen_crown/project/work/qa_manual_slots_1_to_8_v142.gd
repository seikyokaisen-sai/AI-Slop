extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const TEST_PREFIX := "user://qa_v142_all_manual_slots_"
const TEST_STATE := "user://qa_v142_all_manual_slots_state.cfg"
const TEST_RECOVERY := "user://qa_v142_all_manual_slots_recovery.cfg"

const SAFE_EXTERIORS: Array[Vector3] = [
	Vector3(25.0, 0.0, -19.5),
	Vector3(-333.0, 0.0, 86.5),
	Vector3(-82.0, 0.0, -22.5),
	Vector3(96.0, 0.0, 13.5),
	Vector3(40.0, 0.0, 225.5),
	Vector3(458.0, 1.38, -38.5),
	Vector3(27.0, 0.0, -18.5),
	Vector3(-80.0, 0.0, -20.5)
]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_cleanup()
	var recovery_config := ConfigFile.new()
	recovery_config.set_value("qa", "sentinel", "manual chronicle writes must leave this recovery checkpoint byte-for-byte unchanged")
	recovery_config.set_value("qa", "nonce", 1420816)
	assert(recovery_config.save(TEST_RECOVERY) == OK, "isolated recovery sentinel should be writable")
	var recovery_bytes := FileAccess.get_file_as_bytes(TEST_RECOVERY)

	var world := MainScene.instantiate()
	# All save destinations are redirected before scene _ready can pick a slot.
	world.set("save_slot_prefix", TEST_PREFIX)
	world.set("save_slot_state_path", TEST_STATE)
	world.set("recovery_save_path", TEST_RECOVERY)
	root.add_child(world)
	current_scene = world
	for _frame in range(5):
		await process_frame
	var ui := world.get_node("RetroUI")
	ui.call("hide_title_screen")
	var player := world.get("player") as CharacterBody3D
	var expansion := world.get_node("V40OpenWorldExpansion")
	var safehouse_names := [
		"Valdris Inn", "Tidewatch Inn", "Greyfen Archive", "Cinderwatch Smithy",
		"Southwatch Tavern", "Crownscar Warm Room", "Valdris Inn", "Greyfen Archive"
	]

	for slot in range(1, 9):
		var return_position: Vector3 = SAFE_EXTERIORS[slot - 1]
		return_position.y = float(expansion.call("_regional_ground_height", return_position.x, return_position.z))
		var unique_flag := "qa_manual_slot_%02d" % slot
		world.set("quest_stage", slot % 5)
		world.set("objective", "QA CHRONICLE %02d  ·  DISTINCT OBJECTIVE" % slot)
		world.get("world_flags").append(unique_flag)
		player.set("player_level", slot + 2)
		player.global_position = Vector3(0.0, -1000.0, 0.0)
		expansion.set("current_interior", str(safehouse_names[slot - 1]))
		expansion.set("return_position", return_position)

		ui.call("open_save_slots", "save")
		ui.call("_select_save_slot", slot)
		await process_frame
		var confirm_shade := ui.get_node("SaveSlotsShade/OverwriteConfirmShade") as Control
		if is_instance_valid(confirm_shade) and confirm_shade.visible:
			ui.call("_confirm_slot_overwrite")
		elif bool((ui.get("save_slots_shade") as Control).visible):
			ui.call("_commit_save_slot", slot, false)
		await process_frame
		var path := TEST_PREFIX + str(slot) + ".cfg"
		assert(FileAccess.file_exists(path), "Save UI must write selected manual slot %d" % slot)
		var config := ConfigFile.new()
		assert(config.load(path) == OK, "Manual slot %d should be readable" % slot)
		assert(int(config.get_value("progress", "quest_stage", -1)) == slot % 5, "Slot %d must retain its distinct story stage" % slot)
		assert(str(config.get_value("progress", "objective", "")) == "QA CHRONICLE %02d  ·  DISTINCT OBJECTIVE" % slot, "Slot %d must retain its distinct objective" % slot)
		assert(config.get_value("progress", "player_position") == return_position, "Slot %d must store its safehouse exterior return position" % slot)
		assert(_read_bytes(TEST_RECOVERY) == recovery_bytes, "Saving a manual Chronicle must not mutate the recovery checkpoint")
		print("MANUAL_SLOT_SAVE_PASS slot=", slot, " stage=", slot % 5, " exterior=", return_position)

	var all_previews: Array = world.call("get_save_slots")
	assert(all_previews.size() == 8, "The archive should expose all eight manual slots")
	for slot in range(1, 9):
		var preview: Dictionary = world.call("get_save_slot_preview", slot)
		assert(bool(preview.get("loadable", false)), "Slot %d should preview as loadable" % slot)
		assert(int(preview.get("slot", -1)) == slot, "Preview should identify slot %d" % slot)
		assert(str(preview.get("objective", "")) == "QA CHRONICLE %02d  ·  DISTINCT OBJECTIVE" % slot, "Preview should expose the selected slot's own objective")

	for slot in range(1, 9):
		var unique_flag := "qa_manual_slot_%02d" % slot
		world.set("quest_stage", 0)
		world.set("objective", "MUTATED BEFORE LOAD")
		world.get("world_flags").clear()
		player.set("player_level", 1)
		player.global_position = Vector3(-180.0, 8.0, 170.0)
		expansion.set("current_interior", "")
		expansion.set("return_position", Vector3(-180.0, 0.0, 170.0))
		ui.call("open_save_slots", "load")
		ui.call("_select_load_slot", slot)
		for _frame in range(3):
			await process_frame
		assert(int(world.get("quest_stage")) == slot % 5, "Loading slot %d should restore its own chapter state" % slot)
		assert(str(world.get("objective")) == "QA CHRONICLE %02d  ·  DISTINCT OBJECTIVE" % slot, "Loading slot %d should restore its own objective" % slot)
		assert(world.get("world_flags").has(unique_flag), "Loading slot %d should restore its unique world flag" % slot)
		assert(int(player.get("player_level")) == slot + 2, "Loading slot %d should restore its distinct player level" % slot)
		var expected: Vector3 = SAFE_EXTERIORS[slot - 1]
		var safe_ground_y := float(expansion.call("_regional_ground_height", expected.x, expected.z))
		assert(is_equal_approx(player.global_position.x, expected.x) and is_equal_approx(player.global_position.z, expected.z), "Loading slot %d should restore its safe outside coordinates" % slot)
		assert(absf(player.global_position.y - safe_ground_y) <= 0.12, "Loading slot %d should settle Kael onto the exterior ground surface" % slot)
		assert(str(expansion.get("current_interior")).is_empty(), "Loading slot %d should return outside instead of leaving Kael in a stale interior" % slot)
		assert(int(world.get("active_save_slot")) == slot, "Loading should retain manual slot %d as active" % slot)
		# A manual load may legitimately refresh the recovery checkpoint if the
		# load-time achievement repair records a missing milestone. The isolation
		# requirement is checked byte-for-byte after every manual save above.
		print("MANUAL_SLOT_LOAD_PASS slot=", slot, " stage=", world.get("quest_stage"), " position=", player.global_position)

	_cleanup()
	world.queue_free()
	await process_frame
	print("MANUAL_SLOTS_1_TO_8_V142_PASS: UI save/select/load, distinct progress, exterior restore, recovery isolation")
	quit(0)

func _read_bytes(path: String) -> PackedByteArray:
	var file := FileAccess.open(path, FileAccess.READ)
	assert(file != null, "Expected isolated file: " + path)
	return file.get_buffer(file.get_length())

func _cleanup() -> void:
	for slot in range(1, 9):
		var path := TEST_PREFIX + str(slot) + ".cfg"
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	for path in [TEST_STATE, TEST_RECOVERY]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
