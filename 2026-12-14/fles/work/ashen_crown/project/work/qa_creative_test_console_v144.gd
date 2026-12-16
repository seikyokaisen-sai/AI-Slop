extends SceneTree

const MAIN := preload("res://scenes/main.tscn")
const TEST_SAVE := "user://qa_creative_test_console_v144.cfg"
const TEST_RECOVERY := "user://qa_creative_test_console_v144.recovery.cfg"
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("CREATIVE CONSOLE QA: " + message)

func _run() -> void:
	_remove_file(TEST_SAVE)
	_remove_file(TEST_RECOVERY)
	var world := MAIN.instantiate() as Node3D
	world.set("save_path",TEST_SAVE)
	world.set("recovery_save_path",TEST_RECOVERY)
	root.add_child(world)
	current_scene = world
	paused = false
	for _frame in range(12): await process_frame
	var console := world.get_node_or_null("CreativeTestConsole")
	var player := world.get("player") as CharacterBody3D
	_expect(console != null and player != null,"world installs creative console and playable character")
	if console == null or player == null:
		await _finish(world)
		return
	_expect(not bool(console.get("overlay").visible),"console stays hidden until explicitly opened")
	var help_text := str(console.call("execute_command","HELP"))
	_expect(help_text.contains("FLIGHT") and help_text.contains("SKIP SPARE") and not bool(world.get("creative_test_mode")),"help includes direct quest test commands and stays read-only")
	_expect(str(console.call("execute_command","WARP NOT_A_REGION")).contains("Unknown region") and not bool(world.get("creative_test_mode")),"invalid cheat input does not activate or mutate the sandbox")
	var original_layer := player.collision_layer
	var original_mask := player.collision_mask
	var original_physics := player.is_physics_processing()
	_expect(str(console.call("execute_command","FLIGHT")).contains("enabled"),"flight cheat activates")
	_expect(bool(console.get("flight_enabled")) and not player.is_physics_processing() and player.collision_layer == 0 and player.collision_mask == 0,"flight disables collisions and normal player physics")
	_expect(bool(world.get("creative_test_mode")) and bool(world.get_meta("creative_test_mode",false)),"first cheat marks both property and metadata for save protection")
	console.call("execute_command","FLIGHT")
	_expect(not bool(console.get("flight_enabled")) and player.is_physics_processing() == original_physics and player.collision_layer == original_layer and player.collision_mask == original_mask,"flight exit restores original physics and collision settings")
	var invalid_item := str(console.call("execute_command","GIVE no_such_catalog_id"))
	_expect(invalid_item.contains("Unknown item") and bool(world.get("creative_test_mode")),"invalid item ID leaves the existing sandbox sticky")
	var warp_result := str(console.call("execute_command","WARP THATCHMERE"))
	_expect(warp_result.contains("Warped") and player.global_position.distance_to(Vector3(-1100.0,player.global_position.y,-300.0)) < 0.1,"region warp uses the authored Thatchmere anchor")
	var give_result := str(console.call("execute_command","GIVE briar_reed_knot"))
	_expect(give_result.contains("briar_reed_knot") and player.call("get_owned_relic_ids").has("briar_reed_knot"),"stable item IDs grant the real catalog entry")
	var skip_result := str(console.call("execute_command","SKIP PARISH"))
	_expect(skip_result.contains("community-held") and world.get("world_flags").has("thatchmere_parish_choice=community"),"bounded Parish skip resolves its authored community outcome")
	var spare_result := str(console.call("execute_command","SKIP SPARE"))
	_expect(spare_result.contains("resident-call") and world.get("world_flags").has("thatchmere_ferry_watch_choice=resident_call"),"bounded Spare Seat skip resolves its authored resident-call outcome")
	_expect(world.get("world_flags").has("xp_award_thatchmere_spare_seat"),"direct quest skip invokes the real episode reward path")
	_expect(bool(world.get("creative_test_mode")) and bool(world.get_meta("creative_test_mode",false)),"sandbox remains sticky after movement, rewards, and quest skips")
	var silent_save_result: Variant = world.call("save_progress_silent")
	var manual_save_result: Variant = world.call("save_game")
	var slot_save_result: Variant = world.call("save_game_to_slot",2,true)
	var recovery_save_result: Variant = world.call("save_recovery_checkpoint")
	_expect(silent_save_result == false and manual_save_result == false and slot_save_result == false and recovery_save_result == false,"creative session rejects autosave, manual slot, and recovery save requests")
	console.call("_open_console")
	_expect(bool(console.get("overlay").visible) and paused,"F8 console overlay can be opened as a pause-safe tool")
	console.call("_close_console")
	_expect(not bool(console.get("overlay").visible),"console closes without clearing the sandbox lock")
	_expect(bool(world.get("creative_test_mode")),"closing F8 does not re-enable saves in a cheated session")
	await _finish(world)

func _remove_file(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _finish(world: Node) -> void:
	if is_instance_valid(world): world.queue_free()
	await process_frame
	_remove_file(TEST_SAVE)
	_remove_file(TEST_RECOVERY)
	if failures.is_empty():
		print("CREATIVE_TEST_CONSOLE_V145_PASS hidden-by-default, flight restore, named warp, stable item grant, bounded Parish/Spare Seat skips, sticky save sandbox")
		quit(0)
	else:
		push_error("CREATIVE_TEST_CONSOLE_V144_FAIL count=%d" % failures.size())
		quit(1)
