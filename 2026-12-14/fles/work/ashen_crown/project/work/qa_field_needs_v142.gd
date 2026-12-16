extends SceneTree

const TestWorldScene := preload("res://scenes/main.tscn")
const TEST_RECOVERY_PATH := "user://qa_v142_field_needs.cfg"
const TEST_LEGACY_PATH := "user://qa_v142_legacy_needs.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := TestWorldScene.instantiate()
	root.add_child(world)
	current_scene = world
	for _frame in range(4):
		await process_frame
	world.get_node("RetroUI").call("hide_title_screen")
	world.set("recovery_save_path", TEST_RECOVERY_PATH)
	world.set("survival_pressure_mode", "standard")
	var player := world.get("player") as CharacterBody3D
	assert(player != null)
	var valdris := Vector3(0.0, 0.1, 15.0)
	player.global_position = valdris
	player.velocity = Vector3(0.0, 0.0, -2.0)
	player.set("provisions", 100.0)
	player.set("exposure", 100.0)
	player.call("_tick_field_needs", 60.0, world)
	var standard_provisions := float(player.get("provisions"))
	assert(is_equal_approx(standard_provisions, 99.28), "Standard travel should drain provisions slowly.")
	assert(is_equal_approx(float(player.get("exposure")), 100.0), "Clear Valdris weather should not drain exposure.")
	print("FIELD NEEDS 1/6  standard travel is slow; safe weather remains calm")

	world.set("survival_pressure_mode", "relaxed")
	player.set("provisions", 100.0)
	player.call("_tick_field_needs", 60.0, world)
	assert(is_equal_approx(float(player.get("provisions")), 99.856), "Relaxed mode should reduce travel drain by 80 percent.")
	print("FIELD NEEDS 2/6  Relaxed pressure eases drain")

	world.set("survival_pressure_mode", "standard")
	player.global_position = Vector3(0.0, float(world.call("_terrain_height", 0.0, -260.0)) + 0.1, -260.0)
	world.set("weather_state", "Rain")
	player.set("provisions", 100.0)
	player.set("exposure", 100.0)
	player.call("_tick_field_needs", 60.0, world)
	assert(float(player.get("exposure")) < 94.0, "High Crown rain should drain exposure at a gentle rate.")
	assert(float(player.get("health")) == float(player.call("get_max_health")), "Survival pressure must never drain health.")
	print("FIELD NEEDS 3/6  severe regional weather affects Exposure only")

	player.global_position = valdris
	player.set("provisions", 58.0)
	player.set("exposure", 42.0)
	player.set("item_stacks", {"waybread_ration": 1, "warming_broth": 1, "windbreak_wrap": 1})
	assert(bool(player.call("consume_field_supply", "waybread_ration")), "Waybread should restore provisions.")
	assert(is_equal_approx(float(player.get("provisions")), 93.0), "Waybread should restore 35 points.")
	assert(int((player.get("item_stacks") as Dictionary).get("waybread_ration", 0)) == 0, "A successful use should consume exactly one ration.")
	assert(bool(player.call("consume_field_supply", "warming_broth")), "Broth should restore both field needs.")
	assert(is_equal_approx(float(player.get("exposure")), 77.0), "Broth should ease exposure by 35 points.")
	assert(bool(player.call("consume_field_supply", "windbreak_wrap")), "The wrap should help under exposure pressure.")
	assert(is_equal_approx(float(player.get("exposure")), 100.0), "The wrap should cap Exposure at 100.")
	print("FIELD NEEDS 4/6  supplies restore correct meters and consume one stack each")

	var expansion := world.get_node("V40OpenWorldExpansion")
	expansion.set("current_interior", "Valdris Inn")
	var provisions_before_shelter := float(player.get("provisions"))
	player.set("exposure", 50.0)
	player.call("_tick_field_needs", 20.0, world)
	assert(is_equal_approx(float(player.get("provisions")), provisions_before_shelter), "Indoor shelter should stop provision drain.")
	assert(float(player.get("exposure")) > 50.0, "A shelter should restore Exposure.")
	expansion.set("current_interior", "")
	paused = true
	var provisions_before_pause := float(player.get("provisions"))
	player.call("_tick_field_needs", 20.0, world)
	assert(is_equal_approx(float(player.get("provisions")), provisions_before_pause), "Paused play should not drain supplies.")
	paused = false
	print("FIELD NEEDS 5/6  shelter recovers Exposure; pause stops drain")

	player.set("provisions", 61.5)
	player.set("exposure", 27.25)
	assert(bool(world.call("save_progress_silent")), "Recovery should save field meter values.")
	var saved := ConfigFile.new()
	assert(saved.load(TEST_RECOVERY_PATH) == OK)
	assert(is_equal_approx(float(saved.get_value("progress", "provisions", -1)), 61.5))
	assert(is_equal_approx(float(saved.get_value("progress", "exposure", -1)), 27.25))
	player.set("provisions", 100.0)
	player.set("exposure", 100.0)
	world.call("load_game", world.get("RECOVERY_LOAD_SENTINEL"))
	await process_frame
	assert(is_equal_approx(float(player.get("provisions")), 61.5), "Recovery load should restore Provisions.")
	assert(is_equal_approx(float(player.get("exposure")), 27.25), "Recovery load should restore Exposure.")
	var legacy := ConfigFile.new()
	legacy.set_value("meta", "save_version", 18)
	legacy.set_value("progress", "quest_stage", 0)
	legacy.set_value("progress", "player_position", Vector3(0.0, 0.08, 15.0))
	legacy.set_value("progress", "objective", "Speak with Mira at the village well.")
	legacy.set_value("inventory", "item_stacks", {"health_potion": 2})
	assert(legacy.save(TEST_LEGACY_PATH) == OK, "Legacy-save fixture should be writable.")
	world.set("save_path", TEST_LEGACY_PATH)
	world.set("active_save_slot", 0)
	world.call("load_game")
	await process_frame
	assert(is_equal_approx(float(player.get("provisions")), 100.0), "Legacy saves should receive full Provisions by default.")
	assert(is_equal_approx(float(player.get("exposure")), 100.0), "Legacy saves should receive full Exposure by default.")
	var migrated_stacks: Dictionary = player.get("item_stacks")
	assert(int(migrated_stacks.get("waybread_ration", 0)) >= 2 and int(migrated_stacks.get("clean_water_flask", 0)) >= 2, "Legacy saves should receive starter field supplies.")
	print("FIELD_NEEDS_V142_PASS 7/7  recovery round-trip and legacy-save defaults preserve a forgiving start")
	for path in [TEST_RECOVERY_PATH, TEST_LEGACY_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	world.queue_free()
	await process_frame
	quit(0)
