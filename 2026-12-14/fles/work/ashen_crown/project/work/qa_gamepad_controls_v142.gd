extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const QA_SAVE_PATH := "user://qa_gamepad_controls_v142_save.cfg"
const QA_RECOVERY_PATH := "user://qa_gamepad_controls_v142_recovery.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _button_event(button: int, pressed: bool, device: int = -1) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.device = device
	event.button_index = button
	event.pressed = pressed
	event.pressure = 1.0 if pressed else 0.0
	return event

func _axis_event(axis: int, value: float, device: int = -1) -> InputEventJoypadMotion:
	var event := InputEventJoypadMotion.new()
	event.device = device
	event.axis = axis
	event.axis_value = value
	return event

func _has_key(action: StringName, keycode: int) -> bool:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey and ((event as InputEventKey).keycode == keycode or (event as InputEventKey).physical_keycode == keycode):
			return true
	return false

func _run() -> void:
	_remove_test_file(QA_SAVE_PATH)
	_remove_test_file(QA_RECOVERY_PATH)
	var world := MainScene.instantiate()
	world.set("save_path", QA_SAVE_PATH)
	world.set("recovery_save_path", QA_RECOVERY_PATH)
	root.add_child(world)
	current_scene = world
	for _frame in range(8):
		await process_frame
	var retro_ui := world.get_node("RetroUI")
	retro_ui.call("hide_title_screen")
	paused = false
	var player: CharacterBody3D = world.get("player")
	assert(player != null, "The player must exist for controller checks.")
	for action in ["move_left", "move_right", "move_forward", "move_back"]:
		assert(InputMap.has_action(action) and InputMap.action_get_deadzone(action) >= 0.12, "Movement action missing or has no usable deadzone: " + action)
	assert(InputMap.action_has_event("jump", _button_event(JOY_BUTTON_A, false)), "A must jump.")
	assert(InputMap.action_has_event("interact", _button_event(JOY_BUTTON_X, false)), "X must interact.")
	assert(InputMap.action_has_event("attack", _button_event(JOY_BUTTON_RIGHT_SHOULDER, false)), "RB must attack.")
	assert(InputMap.action_has_event("heavy_attack", _button_event(JOY_BUTTON_Y, false)), "Y must make a heavy attack.")
	assert(InputMap.action_has_event("guard", _button_event(JOY_BUTTON_LEFT_SHOULDER, false)), "LB must guard.")
	assert(InputMap.action_has_event("dodge", _button_event(JOY_BUTTON_B, false)), "B must dodge.")
	assert(InputMap.action_has_event("sprint", _button_event(JOY_BUTTON_LEFT_STICK, false)), "L3 must sprint.")
	assert(InputMap.action_has_event("lock_on", _button_event(JOY_BUTTON_RIGHT_STICK, false)), "R3 must lock on.")
	assert(InputMap.action_has_event("spell", _axis_event(JOY_AXIS_TRIGGER_RIGHT, 1.0)), "RT must cast.")
	assert(InputMap.action_has_event("pause", _button_event(JOY_BUTTON_START, false)), "Start must pause.")
	assert(InputMap.action_has_event("world_map", _button_event(JOY_BUTTON_BACK, false)), "View/Back must open the regional map.")
	assert(not InputMap.action_has_event("ui_cancel", _button_event(JOY_BUTTON_BACK, false)), "View/Back must not collide with the B/back action.")
	assert(not InputMap.action_has_event("world_map", _button_event(JOY_BUTTON_B, false)), "B must remain dodge/back rather than toggling the map.")
	assert(InputMap.action_has_event("mount", _axis_event(JOY_AXIS_TRIGGER_LEFT, 1.0)), "LT must toggle a nearby mount.")
	assert(InputMap.action_has_event("ui_accept", _button_event(JOY_BUTTON_A, false)), "A must accept focused UI.")
	assert(InputMap.action_has_event("ui_cancel", _button_event(JOY_BUTTON_B, false)), "B must back out of focused UI.")
	assert(InputMap.action_has_event("ui_down", _button_event(JOY_BUTTON_DPAD_DOWN, false)), "D-pad must navigate focused UI.")
	assert(InputMap.action_has_event("cycle_spell", _button_event(JOY_BUTTON_DPAD_RIGHT, false)), "D-pad right must cycle arts.")
	assert(InputMap.action_has_event("cycle_weapon", _button_event(JOY_BUTTON_DPAD_LEFT, false)), "D-pad left must cycle weapons.")
	assert(InputMap.action_has_event("use_health_potion", _button_event(JOY_BUTTON_DPAD_UP, false)), "D-pad up must use a health potion.")
	assert(InputMap.action_has_event("use_mana_potion", _button_event(JOY_BUTTON_DPAD_DOWN, false)), "D-pad down must use a mana vial.")
	var keyboard_move_present := false
	for event in InputMap.action_get_events("move_forward"):
		if event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_W:
			keyboard_move_present = true
	assert(keyboard_move_present, "W movement must remain mapped alongside the left stick.")
	assert(_has_key("interact", KEY_E), "E must remain mapped to interaction.")
	assert(_has_key("mount", KEY_H), "H must remain mapped to mount.")
	assert(_has_key("world_map", KEY_M), "M must remain mapped to the regional chart.")
	var mouse_attack_present := false
	for event in InputMap.action_get_events("attack"):
		if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			mouse_attack_present = true
	assert(mouse_attack_present, "Mouse attack must remain mapped alongside RB.")
	Input.parse_input_event(_button_event(JOY_BUTTON_A, true, 0))
	await process_frame
	assert(Input.is_action_pressed("ui_accept"), "A should activate the shared ui_accept action.")
	Input.parse_input_event(_button_event(JOY_BUTTON_A, false, 0))

	Input.parse_input_event(_axis_event(JOY_AXIS_LEFT_Y, -0.72, 0))
	await process_frame
	var movement := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	assert(movement.y < -0.5, "Left-stick forward should produce analog forward movement, got " + str(movement))
	Input.parse_input_event(_axis_event(JOY_AXIS_LEFT_Y, 0.0, 0))
	player.set("locked_target", null)
	var old_yaw := float(player.get("yaw"))
	var old_pitch := float(player.get("pitch"))
	Input.parse_input_event(_axis_event(JOY_AXIS_RIGHT_X, 0.72, 0))
	Input.parse_input_event(_axis_event(JOY_AXIS_RIGHT_Y, -0.55, 0))
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	await process_frame
	player.set("locked_target", null)
	player.call("_process", 0.016)
	assert(not is_equal_approx(float(player.get("yaw")), old_yaw), "Right-stick X should turn the camera.")
	assert(not is_equal_approx(float(player.get("pitch")), old_pitch), "Right-stick Y should tilt the camera.")
	Input.parse_input_event(_axis_event(JOY_AXIS_RIGHT_X, 0.0, 0))
	Input.parse_input_event(_axis_event(JOY_AXIS_RIGHT_Y, 0.0, 0))

	# Verify the UI back action resumes a paused menu through RetroUI's actual
	# input handler. Focus movement and accept are checked on the real pause UI.
	retro_ui.call("toggle_pause")
	assert(paused, "Opening the pause menu should pause the game.")
	var focus_before := get_root().gui_get_focus_owner()
	Input.parse_input_event(_button_event(JOY_BUTTON_DPAD_DOWN, true, 0))
	await process_frame
	var focus_after := get_root().gui_get_focus_owner()
	assert(focus_after != null and focus_after != focus_before, "D-pad down should move focus between pause-menu actions.")
	Input.parse_input_event(_button_event(JOY_BUTTON_DPAD_DOWN, false, 0))
	Input.parse_input_event(_button_event(JOY_BUTTON_B, true, 0))
	await process_frame
	assert(not paused and not bool(retro_ui.get("is_open")), "B should close the pause menu through ui_cancel.")
	Input.parse_input_event(_button_event(JOY_BUTTON_B, false, 0))

	# Enter a real authored interior, walk to its marked exit and use the same
	# semantic interact action (X/E) to return outside.
	var expansion := world.get_node("V40OpenWorldExpansion")
	var inn_door := world.find_child("Door_ValdrisInn", true, false) as Area3D
	assert(inn_door != null, "Valdris Inn entrance must exist for the exit-input check.")
	player.global_position = inn_door.global_position
	player.velocity = Vector3.ZERO
	for _frame in range(4):
		await physics_frame
	assert(str(expansion.get("current_interior")) == "Valdris Inn", "Walking into the inn trigger should enter its interior.")
	for _step in range(24):
		if player.test_move(player.global_transform, Vector3(0.0, 0.0, 0.25)):
			break
		player.global_position += Vector3(0.0, 0.0, 0.25)
		await physics_frame
	for _frame in range(3):
		await physics_frame
	assert(bool(expansion.get("interior_exit_nearby")), "Walking to the marked interior exit should enable the prompt.")
	Input.parse_input_event(_button_event(JOY_BUTTON_X, true, 0))
	await process_frame
	await process_frame
	assert(str(expansion.get("current_interior")) == "", "X should leave the room through the shared interact action.")
	Input.parse_input_event(_button_event(JOY_BUTTON_X, false, 0))
	var loading_shade := retro_ui.get_node("LoadingShade") as Control
	for _frame in range(40):
		if not loading_shade.visible:
			break
		await process_frame

	# View/M opens the authoritative field chart. Discovery and sealed-route
	# details are inspectable, and the hidden legacy expansion map stays unused.
	var field_map := world.get_node("WorldMap")
	var legacy_map: CanvasLayer = expansion.get("map_layer")
	var flags: Array = world.get("world_flags").duplicate()
	flags.append("region_scouted_crownscar")
	world.set("world_flags", flags)
	field_map.call("_refresh_region_rows")
	field_map.set("selected_region", "crownscar")
	field_map.call("_refresh_selection")
	assert(str(field_map.get("detail_state").text).contains("FOUR REGIONAL TESTIMONIES"), "The field chart should show why Crownscar remains sealed.")
	assert(str(field_map.get("detail_body").text).contains("Four regional testimonies"), "The region detail should preserve its authored gate context.")
	var view_press := _button_event(JOY_BUTTON_BACK, true, 0)
	Input.parse_input_event(view_press)
	await process_frame
	await process_frame
	assert(bool(field_map.get("is_open")) and (field_map.get("overlay") as Control).visible and paused, "View should open the authoritative field chart and pause play.")
	assert(not legacy_map.visible, "The legacy expansion chart must remain hidden.")
	Input.parse_input_event(_button_event(JOY_BUTTON_BACK, false, 0))
	Input.parse_input_event(_button_event(JOY_BUTTON_B, true, 0))
	await process_frame
	await process_frame
	assert(not bool(field_map.get("is_open")) and not paused and not legacy_map.visible, "B should close the field chart and restore gameplay.")
	Input.parse_input_event(_button_event(JOY_BUTTON_B, false, 0))
	Input.parse_input_event(_button_event(JOY_BUTTON_BACK, true, 0))
	await process_frame
	await process_frame
	assert(bool(field_map.get("is_open")) and paused, "View should reopen the field chart.")
	Input.parse_input_event(_button_event(JOY_BUTTON_BACK, false, 0))
	Input.parse_input_event(_button_event(JOY_BUTTON_BACK, true, 0))
	await process_frame
	await process_frame
	assert(not bool(field_map.get("is_open")) and not paused, "View should close the field chart and restore the prior unpaused state.")
	Input.parse_input_event(_button_event(JOY_BUTTON_BACK, false, 0))
	retro_ui.call("toggle_pause")
	assert(paused, "Pause menu should be open before chart pause restoration check.")
	Input.parse_input_event(_button_event(JOY_BUTTON_BACK, true, 0))
	await process_frame
	await process_frame
	assert(bool(field_map.get("is_open")) and paused, "View should open the chart over the pause menu.")
	Input.parse_input_event(_button_event(JOY_BUTTON_BACK, false, 0))
	Input.parse_input_event(_button_event(JOY_BUTTON_B, true, 0))
	await process_frame
	await process_frame
	assert(not bool(field_map.get("is_open")) and paused and bool(retro_ui.get("is_open")), "Closing the chart should restore the pre-existing pause menu state.")
	Input.parse_input_event(_button_event(JOY_BUTTON_B, false, 0))
	Input.parse_input_event(_button_event(JOY_BUTTON_B, true, 0))
	await process_frame
	assert(not paused and not bool(retro_ui.get("is_open")), "B should then close the restored pause menu.")
	Input.parse_input_event(_button_event(JOY_BUTTON_B, false, 0))
	var map_key := InputEventKey.new()
	map_key.physical_keycode = KEY_M
	map_key.pressed = true
	Input.parse_input_event(map_key)
	await process_frame
	await process_frame
	assert(bool(field_map.get("is_open")) and paused, "M must still open the authoritative field chart.")
	var escape_key := InputEventKey.new()
	escape_key.keycode = KEY_ESCAPE
	escape_key.pressed = true
	Input.parse_input_event(escape_key)
	await process_frame
	await process_frame
	assert(not bool(field_map.get("is_open")) and not paused, "Escape should close the chart and restore gameplay.")
	map_key.pressed = false
	escape_key.pressed = false

	# LT is blocked within 12 m of hostiles, then toggles the same nearby mount
	# after the test moves it to a safe, isolated yard.
	var horse: Node3D = expansion.get("mount_node")
	assert(horse != null, "The road horse must exist for the mount-input check.")
	player.global_position = horse.global_position + Vector3(2.0, 0.0, 0.0)
	player.velocity = Vector3.ZERO
	expansion.set("mount_cooldown", 0.0)
	Input.parse_input_event(_axis_event(JOY_AXIS_TRIGGER_LEFT, 1.0, 0))
	await process_frame
	await process_frame
	var near_hostile := INF
	for enemy in get_nodes_in_group("hostiles"):
		if is_instance_valid(enemy): near_hostile = minf(near_hostile, enemy.global_position.distance_to(player.global_position))
	assert(near_hostile < 12.0 and not bool(expansion.get("mounted")), "LT should not mount near a hostile.")
	Input.parse_input_event(_axis_event(JOY_AXIS_TRIGGER_LEFT, 0.0, 0))
	await process_frame
	horse.global_position = Vector3(-1000.0, 100.0, -1000.0)
	player.global_position = horse.global_position + Vector3(2.0, 0.0, 0.0)
	expansion.set("mount_cooldown", 0.0)
	Input.parse_input_event(_axis_event(JOY_AXIS_TRIGGER_LEFT, 1.0, 0))
	await process_frame
	await process_frame
	assert(bool(expansion.get("mounted")), "LT should mount a nearby horse when no hostile is near.")
	Input.parse_input_event(_axis_event(JOY_AXIS_TRIGGER_LEFT, 0.0, 0))
	await process_frame
	expansion.set("mount_cooldown", 0.0)
	Input.parse_input_event(_axis_event(JOY_AXIS_TRIGGER_LEFT, 1.0, 0))
	await process_frame
	await process_frame
	assert(not bool(expansion.get("mounted")), "LT should dismount the current ride.")
	Input.parse_input_event(_axis_event(JOY_AXIS_TRIGGER_LEFT, 0.0, 0))

	print("GAMEPAD_CONTROLS_V142_PASS map=authoritative_WorldMap View/M+B/Escape pause_restore=yes legacy_map_hidden=yes discovery+gate_detail=yes analog_move=left_stick analog_look=right_stick actions=jump/interact/attack/heavy/guard/dodge/sprint/lock/spell/mount/pause UI=A-confirm/B-back/D-pad+left-stick-nav interior=X-exit")
	world.queue_free()
	await process_frame
	_remove_test_file(QA_SAVE_PATH)
	_remove_test_file(QA_RECOVERY_PATH)
	quit(0)

func _remove_test_file(path: String) -> void:
	var absolute := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(absolute)
