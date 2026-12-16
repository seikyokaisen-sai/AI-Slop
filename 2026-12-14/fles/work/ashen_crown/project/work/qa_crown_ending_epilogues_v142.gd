extends SceneTree

const MAIN_SCENE := preload("res://scenes/main.tscn")
const TEST_ENDINGS := ["extinguished", "crowned", "shared"]
const TEST_SAVE_PREFIX := "user://qa_v142_ending_"
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	for ending_id in TEST_ENDINGS:
		await _verify_ending(str(ending_id))
	if failures.is_empty():
		print("CROWN_ENDING_EPILOGUES_V142_PASS  three outcomes, scene skip/control return, memorial persistence/reload, interrupted scene resumes")
		quit(0)
	else:
		push_error("CROWN_ENDING_EPILOGUES_V142_FAIL  " + " | ".join(failures))
		quit(1)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)

func _verify_ending(ending_id: String) -> void:
	var world := MAIN_SCENE.instantiate()
	var recovery_path := TEST_SAVE_PREFIX + ending_id + "_recovery.cfg"
	var slots_path := TEST_SAVE_PREFIX + ending_id + "_slots.cfg"
	var state_path := TEST_SAVE_PREFIX + ending_id + "_state.cfg"
	world.set("recovery_save_path", recovery_path)
	world.set("save_slot_prefix", TEST_SAVE_PREFIX + ending_id + "_slot_")
	world.set("save_slot_state_path", state_path)
	root.add_child(world)
	current_scene = world
	for _frame in range(5):
		await process_frame
	paused = false
	var retro_ui := world.get("retro_ui") as Node
	if is_instance_valid(retro_ui):
		var title_layer := retro_ui.get_node_or_null("TitleShade") as Control
		if title_layer != null:
			title_layer.visible = false
	print("ENDING_TEST_START ", ending_id, " paused=", paused, " title=", retro_ui.get_node("TitleShade").visible if is_instance_valid(retro_ui) and retro_ui.get_node_or_null("TitleShade") != null else "none")
	var flags: Array = world.get("world_flags")
	flags.clear()
	var expected_actors: Array[String] = []
	if ending_id == "extinguished":
		expected_actors.append_array(["Mira", "Nessa", "Elowen"])
	elif ending_id == "crowned":
		expected_actors.append_array(["Sir Aldric", "Magistrate Ysabet Rook", "Mira"])
	else:
		expected_actors.append_array(["Mira", "Magistrate Ysabet Rook", "Elowen"])
	var actor_positions: Dictionary = {}
	for actor_name in expected_actors:
		var actor := world.get_node_or_null(NodePath(actor_name)) as Node3D
		_expect(actor != null, ending_id + " epilogue cast member " + actor_name + " must exist in the authored world")
		if actor != null:
			actor_positions[actor_name] = actor.global_position
	if ending_id == "shared":
		flags.append("ninth_witness_found")
		for site_id in ["valdris", "greyfen", "cinderwatch", "blackpine", "high_crown", "westreach", "sunmere", "southwatch"]:
			flags.append("echo_witness_" + str(site_id))
	var hud := world.get_node("HUD") as CanvasLayer
	hud.visible = true
	world.call("_finish_crown_ending", ending_id)
	_expect(flags.has("ending_resolved") and flags.has("ending_" + ending_id), ending_id + " must persist its ending choice")
	_expect(world.has_recovery_save(), ending_id + " must write the outcome before starting its epilogue")
	# The runtime cutscene is asynchronous. Send the normal skip key during each
	# visible frame so every route verifies reliable return to gameplay control.
	var skip := InputEventKey.new()
	skip.pressed = true
	skip.keycode = KEY_ESCAPE
	for _frame in range(300):
		await process_frame
		if flags.has("ending_epilogue_seen_" + ending_id):
			break
		if bool(world.get("ending_cinematic_running")):
			world.call("_unhandled_input", skip)
	print("ENDING_TEST_STATE ", ending_id, " running=", world.get("ending_cinematic_running"), " requested=", world.get("opening_skip_requested"), " seen=", flags.has("ending_epilogue_seen_" + ending_id), " paused=", paused)
	_expect(flags.has("ending_epilogue_seen_" + ending_id), ending_id + " epilogue must finish and record that it was seen")
	_expect(not bool(world.get("ending_cinematic_running")), ending_id + " epilogue must return to gameplay")
	_expect(hud.visible, ending_id + " epilogue must restore the HUD")
	_expect(world.get_node_or_null("Prince Vaelor") != null, ending_id + " scene must stage Vaelor as an accountable character")
	for actor_name in actor_positions:
		var restored_actor := world.get_node_or_null(NodePath(str(actor_name))) as Node3D
		_expect(restored_actor != null and restored_actor.global_position.distance_to(actor_positions[actor_name]) < 0.02, ending_id + " must return " + str(actor_name) + " to their original place")
	var memorial := world.get_node_or_null("Afterwinter Chronicle") as Area3D
	_expect(memorial != null, ending_id + " needs a visible world aftermath marker")
	var title: Label3D
	if memorial != null:
		_expect(str(memorial.get_meta("ending_id", "")) == ending_id, ending_id + " memorial must match the ending choice")
		title = memorial.get_node_or_null("AfterwinterTitle") as Label3D
		_expect(title != null and title.visible, ending_id + " needs a distinct, visible memorial title")
		memorial.free()
	_expect(world.call("save_progress_silent"), ending_id + " post-epilogue recovery save must succeed")
	world.call("load_recovery")
	for _frame in range(6):
		await process_frame
	memorial = world.get_node_or_null("Afterwinter Chronicle") as Area3D
	_expect(memorial != null and str(memorial.get_meta("ending_id", "")) == ending_id, ending_id + " visible aftermath must rebuild after reload")
	_expect(world.get("world_flags").has("ending_epilogue_seen_" + ending_id), ending_id + " reload must preserve epilogue completion")
	# Simulate a crash-save before epilogue completion, then reload; that route
	# must replay rather than leave the player with a permanent half-finished ending.
	var reloaded_flags: Array = world.get("world_flags")
	reloaded_flags.erase("ending_epilogue_seen_" + ending_id)
	reloaded_flags.append("ending_epilogue_started_" + ending_id)
	_expect(world.call("save_progress_silent"), ending_id + " interrupted-route checkpoint must save")
	world.call("load_recovery")
	for _frame in range(6):
		await process_frame
	for _frame in range(300):
		await process_frame
		if world.get("world_flags").has("ending_epilogue_seen_" + ending_id):
			break
		if bool(world.get("ending_cinematic_running")):
			world.call("_unhandled_input", skip)
	_expect(world.get("world_flags").has("ending_epilogue_seen_" + ending_id), ending_id + " interrupted epilogue should replay after reload")
	print("ENDING_ROUTE_OK ", ending_id, " title=", title.text if is_instance_valid(title) else "reloaded")
	world.queue_free()
	await process_frame
	for path in [recovery_path, state_path]:
		var absolute := ProjectSettings.globalize_path(path)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(absolute)
	for slot in range(1, 9):
		var slot_path := ProjectSettings.globalize_path(TEST_SAVE_PREFIX + ending_id + "_slot_" + str(slot) + ".cfg")
		if FileAccess.file_exists(TEST_SAVE_PREFIX + ending_id + "_slot_" + str(slot) + ".cfg"):
			DirAccess.remove_absolute(slot_path)
