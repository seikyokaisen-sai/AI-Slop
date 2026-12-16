extends SceneTree

const TEST_PREFIX := "user://qa_v142_manual_restore_"
const TEST_STATE := "user://qa_v142_manual_restore_state.cfg"
const TEST_RECOVERY := "user://qa_v142_recovery_restore.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	assert(packed != null)
	var world := packed.instantiate()
	# Override every save destination before _ready() can initialize the world.
	world.set("save_slot_prefix", TEST_PREFIX)
	world.set("save_slot_state_path", TEST_STATE)
	world.set("recovery_save_path", TEST_RECOVERY)
	root.add_child(world)
	current_scene = world
	for _frame in range(3):
		await process_frame
	var player := world.get("player") as Node3D
	var expansion := world.get_node("V40OpenWorldExpansion")
	expansion.set("current_interior", "Valdris Inn")
	expansion.set("return_position", Vector3(27.5, 0.0, -19.5))
	world.set("quest_stage", 2)
	world.set("objective", "QA MANUAL CHRONICLE RESTORE")
	world.get("world_flags").append("qa_manual_restore_flag")
	world.set("loot_spawned", true)
	world.set("loot_position", Vector3(14.0, 0.15, -8.0))
	world.set("loot_type", "mana_vial")
	world.get("collected_pickups").append("Hollowborn_Loot")
	world.get("world_flags").append("qa_manual_evidence_recorded")
	player.global_position = Vector3(44, 2, 33)
	assert(bool(world.call("save_game_to_slot", 2, true)), "isolated manual save should succeed")
	var manual_path := TEST_PREFIX + "2.cfg"
	assert(FileAccess.file_exists(manual_path), "manual save should write to selected isolated slot")
	var manual := ConfigFile.new()
	assert(manual.load(manual_path) == OK, "manual chronicle should be readable")
	assert(manual.get_value("progress", "player_position") == Vector3(27.5, 0.0, -19.5), "interior save should anchor at its outside return position")
	assert(bool(manual.get_value("world", "loot_spawned", false)), "manual save should preserve whether the one-time reward was spawned")
	assert(manual.get_value("world", "loot_position", Vector3.ZERO) == Vector3(14.0, 0.15, -8.0), "manual save should preserve the reward's stable world position")
	assert(str(manual.get_value("world", "loot_type", "")) == "mana_vial", "manual save should preserve the chosen reward type")
	world.set("quest_stage", 0)
	world.set("objective", "MUTATED AFTER SAVE")
	world.set("loot_spawned", false)
	world.set("loot_position", Vector3.ZERO)
	world.set("loot_type", "health_potion")
	world.get("collected_pickups").clear()
	world.get("world_flags").clear()
	player.global_position = Vector3(-80, 9, 70)
	expansion.set("current_interior", "")
	world.call("load_game", 2)
	await process_frame
	assert(int(world.get("quest_stage")) == 2, "manual load should restore chapter progress")
	assert(str(world.get("objective")) == "QA MANUAL CHRONICLE RESTORE", "manual load should restore objective")
	assert(world.get("world_flags").has("qa_manual_restore_flag"), "manual load should restore world flags")
	assert(bool(world.get("loot_spawned")) and world.get("loot_position") == Vector3(14.0, 0.15, -8.0) and str(world.get("loot_type")) == "mana_vial", "manual load should restore the reward state without rerolling it")
	assert(world.get("collected_pickups").has("Hollowborn_Loot"), "manual load should retain the reward-claimed marker and prevent a duplicate")
	assert(world.get_node_or_null("Hollowborn_Loot") == null, "a previously collected reward must not respawn on manual load")
	assert(world.get("world_flags").has("qa_manual_evidence_recorded"), "manual load should retain independent quest evidence")
	var expected_y := float(world.call("_terrain_height", 27.5, -19.5)) + 0.08
	assert(player.global_position.is_equal_approx(Vector3(27.5, expected_y, -19.5)), "manual load should restore the safe outside-door position on the terrain")
	assert(str(world.get("save_path")) == manual_path and int(world.get("active_save_slot")) == 2, "loading should retain the selected manual Chronicle")
	assert(not FileAccess.file_exists(TEST_RECOVERY), "manual slot save/load should not write a recovery file")
	_cleanup()
	world.queue_free()
	await process_frame
	print("SAVE_RESTORE_AUDIT_V142_PASS: isolated manual slot restored story state and safehouse exterior position; recovery file remained untouched.")
	quit(0)

func _cleanup() -> void:
	for path in [TEST_PREFIX + "2.cfg", TEST_STATE, TEST_RECOVERY]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
