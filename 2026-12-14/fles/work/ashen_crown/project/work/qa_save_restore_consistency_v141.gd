extends SceneTree

const TEST_PREFIX := "user://qa_save_restore_consistency_v141_slot_"
const TEST_STATE := "user://qa_save_restore_consistency_v141_state.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	assert(packed != null, "main scene should load")
	var world := packed.instantiate()
	root.add_child(world)
	current_scene = world
	await process_frame

	# Route every test write, including the last-active-slot profile, to unique
	# QA paths. The player's real save files are never opened or modified.
	world.set("save_slot_prefix", TEST_PREFIX)
	world.set("save_slot_state_path", TEST_STATE)
	world.set("active_save_slot", 0)
	world.set("autosave_suspended", false)
	world.set("save_path", TEST_PREFIX + "1.cfg")
	var player := world.get("player") as Node3D
	assert(is_instance_valid(player), "world should contain the player")
	var sunmere_position := Vector3(300.0, 3.0, 0.0)
	player.global_position = sunmere_position
	world.set("quest_stage", 0)
	var saved_side_objective := "Recover the drowned ledger pages and learn why Lysa's witnesses disagree."
	world.set("objective", saved_side_objective)
	assert(bool(world.call("save_game_to_slot", 1, true)), "slot 1 should save successfully")

	# Simulate continuing from another state. The saved stage, active objective,
	# and exploratory location must return together rather than mixing a stale HUD
	# with a different player position.
	world.set("quest_stage", 3)
	world.set("objective", "Speak with Mira at the village well.")
	player.global_position = Vector3(-10.0, 3.0, 14.0)
	world.call("load_game_from_slot", 1)
	await process_frame
	assert(int(world.get("quest_stage")) == 0, "Continue should restore the saved main quest stage")
	assert(str(world.get("objective")) == saved_side_objective, "Continue should restore an active side-story objective rather than replacing it with the main quest default")
	assert(Vector2(player.global_position.x, player.global_position.z).distance_to(Vector2(sunmere_position.x, sunmere_position.z)) < 0.1, "Continue should restore the saved Sunmere exploration position")
	var preview: Dictionary = world.call("get_save_slot_preview", 1)
	assert(bool(preview.get("exists", false)) and bool(preview.get("loadable", false)), "slot preview should mark the saved chronicle occupied and loadable")
	assert(str(preview.get("objective", "")) == saved_side_objective, "slot preview should expose the saved objective")
	assert(str(preview.get("region", "")) == "SUNMERE", "slot preview should report the saved region")

	# No occupied slot, including the active one, is replaced without explicit confirmation.
	assert(not bool(world.call("save_game_to_slot", 1, false)), "active occupied slot should also reject an unconfirmed manual replacement")
	var active_check := ConfigFile.new()
	assert(active_check.load(TEST_PREFIX + "1.cfg") == OK, "active slot should remain readable")
	assert(str(active_check.get_value("progress", "objective", "")) == saved_side_objective, "rejected active-slot save must preserve its existing objective")

	var sentinel := ConfigFile.new()
	sentinel.set_value("qa", "sentinel", "preserve-me")
	assert(sentinel.save(TEST_PREFIX + "2.cfg") == OK, "sentinel slot should be prepared")
	assert(not bool(world.call("save_game_to_slot", 2, false)), "occupied non-active slot should reject an unconfirmed save")
	var sentinel_check := ConfigFile.new()
	assert(sentinel_check.load(TEST_PREFIX + "2.cfg") == OK, "sentinel slot should remain readable")
	assert(str(sentinel_check.get_value("qa", "sentinel", "")) == "preserve-me", "rejected save must not overwrite occupied data")

	# Blank-slot save is allowed and becomes the active autosave target.
	assert(bool(world.call("save_game_to_slot", 3, false)), "empty slot should accept a save")
	assert(int(world.get("active_save_slot")) == 3, "successful save should select the new active slot")
	assert(str(world.get("save_path")) == TEST_PREFIX + "3.cfg", "autosave target should follow the selected slot")

	world.queue_free()
	await process_frame
	for path in [TEST_PREFIX + "1.cfg", TEST_PREFIX + "2.cfg", TEST_PREFIX + "3.cfg", TEST_STATE]:
		var absolute_path := ProjectSettings.globalize_path(path)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(absolute_path)
	print("PASS: side-objective/stage/location Continue invariant, Sunmere slot preview, occupied-slot protection, and empty-slot manual save.")
	quit(0)
