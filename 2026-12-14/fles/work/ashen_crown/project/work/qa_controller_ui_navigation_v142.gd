extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const SAVE_PATH := "user://qa_controller_ui_navigation_v142_save.cfg"
const RECOVERY_PATH := "user://qa_controller_ui_navigation_v142_recovery.cfg"
const SAVE_PREFIX := "user://qa_controller_ui_navigation_v142_slot_"
const SLOT_STATE_PATH := "user://qa_controller_ui_navigation_v142_state.cfg"
const SETTINGS_PATH := "user://qa_controller_ui_navigation_v142_settings.cfg"

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _button_event(button: int, pressed: bool, device: int = 0) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.device = device
	event.button_index = button
	event.pressed = pressed
	event.pressure = 1.0 if pressed else 0.0
	return event

func _tap(button: int) -> void:
	Input.parse_input_event(_button_event(button, true))
	await process_frame
	Input.parse_input_event(_button_event(button, false))
	await process_frame

func _focused() -> Control:
	return get_root().gui_get_focus_owner() as Control

func _remove_test_file(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _run() -> void:
	var resolutions := [Vector2i(640, 480), Vector2i(1280, 720)]
	for resolution in resolutions:
		_remove_test_file(SAVE_PATH)
		_remove_test_file(RECOVERY_PATH)
		_remove_test_file(SLOT_STATE_PATH)
		_remove_test_file(SETTINGS_PATH)
		for slot in range(1, 9):
			_remove_test_file("%s%d.cfg" % [SAVE_PREFIX, slot])
		root.size = resolution
		var world := MainScene.instantiate()
		world.set("save_path", SAVE_PATH)
		world.set("recovery_save_path", RECOVERY_PATH)
		world.set("save_slot_prefix", SAVE_PREFIX)
		world.set("save_slot_state_path", SLOT_STATE_PATH)
		root.add_child(world)
		current_scene = world
		for _frame in range(8):
			await process_frame
		var ui := world.get_node("RetroUI")
		ui.call("show_title_screen", false)
		for _frame in range(3):
			await process_frame
		_expect(_focused() == ui.get("title_begin"), "Title focus should skip disabled Continue at %s" % resolution)
		await _tap(JOY_BUTTON_DPAD_DOWN)
		_expect(_focused() is Button and (_focused() as Button).text == "FIELD MANUAL", "Title D-pad navigation should reach Field Manual at %s" % resolution)
		# Use the live button through A; opening Help should focus its first topic.
		await _tap(JOY_BUTTON_A)
		for _frame in range(3):
			await process_frame
		var help_first: Control = ui.get("help_topic_buttons")[0]
		_expect(bool(ui.get("help_shade").visible) and _focused() == help_first, "A should open Help and focus the first topic at %s" % resolution)
		await _tap(JOY_BUTTON_DPAD_RIGHT)
		_expect(_focused() == ui.get("help_topic_buttons")[1], "D-pad right should move between Help topics at %s" % resolution)
		await _tap(JOY_BUTTON_B)
		_expect(not bool(ui.get("help_shade").visible) and bool(ui.get("title_shade").visible), "B/Cancel should return from Help to title at %s" % resolution)
		# Open settings through its actual focused menu action and adjust the first calibration slider.
		var title_settings: Button = ui.get("title_shade").find_child("TitlePanel", true, false).find_child("Settings / Calibration", true, false) as Button
		if title_settings == null:
			var title_buttons: Array[Node] = ui.get("title_shade").find_children("*", "Button", true, false)
			for candidate in title_buttons:
				if (candidate as Button).text == "SETTINGS / CALIBRATION":
					title_settings = candidate as Button
		_expect(title_settings != null, "Title settings action should exist at %s" % resolution)
		if title_settings != null:
			title_settings.grab_focus()
			await _tap(JOY_BUTTON_A)
			for _frame in range(3):
				await process_frame
			var sensitivity := ui.find_child("Setting_sensitivity", true, false) as HSlider
			ui.set("settings_path", SETTINGS_PATH)
			ui.set("settings_config", ConfigFile.new())
			_expect(bool(ui.get("settings_shade").visible) and _focused() == sensitivity, "A should open Settings and focus sensitivity at %s" % resolution)
			if sensitivity != null:
				sensitivity.value = sensitivity.min_value
				var before := sensitivity.value
				await _tap(JOY_BUTTON_DPAD_RIGHT)
				_expect(sensitivity.value > before, "D-pad right should adjust the focused calibration slider at %s" % resolution)
			await _tap(JOY_BUTTON_B)
			_expect(not bool(ui.get("settings_shade").visible) and bool(ui.get("title_shade").visible), "Cancel should return from Settings to title at %s" % resolution)
		# Fill only isolated QA slots so the archive can exercise all eight focusable
		# records and its scroll behavior without touching the user's chronicles.
		for slot in range(1, 9):
			_expect(bool(world.call("save_game_to_slot", slot, false)), "QA Chronicle %d should save to its isolated path at %s" % [slot, resolution])
		# Save-slot focus should let the pad review and cancel an overwrite before committing.
		ui.call("open_save_slots", "save")
		for _frame in range(5):
			await process_frame
		_expect(_focused() is Button and (_focused() as Button).name == "SlotAction", "Save archive should focus the first Chronicle at %s" % resolution)
		await _tap(JOY_BUTTON_A)
		for _frame in range(3):
			await process_frame
		var confirm_shade := ui.find_child("OverwriteConfirmShade", true, false) as Control
		_expect(confirm_shade != null and confirm_shade.visible and _focused() == ui.get("save_slots_confirm_button"), "A should focus Replace in the overwrite confirmation at %s" % resolution)
		await _tap(JOY_BUTTON_B)
		_expect(confirm_shade != null and not confirm_shade.visible and bool(ui.get("save_slots_shade").visible), "B should cancel overwrite and return to the slot list at %s" % resolution)
		_expect(_focused() != null and _focused().name == "SlotAction", "Cancel should restore slot focus after overwrite confirmation at %s" % resolution)
		await _tap(JOY_BUTTON_B)
		_expect(not bool(ui.get("save_slots_shade").visible) and bool(ui.get("title_shade").visible), "B should close the save archive at %s" % resolution)
		# Use a fresh title instance for the load path so this harness checks it as
		# its own entry route, not as a rapid chained transition from overwrite.
		ui.call("hide_title_screen")
		world.queue_free()
		await process_frame
		world = MainScene.instantiate()
		world.set("save_path", SAVE_PATH)
		world.set("recovery_save_path", RECOVERY_PATH)
		world.set("save_slot_prefix", SAVE_PREFIX)
		world.set("save_slot_state_path", SLOT_STATE_PATH)
		root.add_child(world)
		current_scene = world
		for _frame in range(8):
			await process_frame
		ui = world.get_node("RetroUI")
		ui.call("show_title_screen", false)
		for _frame in range(3):
			await process_frame
		# Load flow traverses the complete eight-slot archive and keeps the focused row visible.
		ui.call("open_save_slots", "load")
		for _frame in range(8):
			await process_frame
		_expect(bool(ui.get("save_slots_shade").visible), "Load archive should open at %s" % resolution)
		_expect(_focused() is Button and (_focused() as Button).name == "SlotAction", "Load archive should focus the first valid Chronicle at %s" % resolution)
		for _slot in range(7):
			await _tap(JOY_BUTTON_DPAD_DOWN)
		var focused_slot := _focused()
		var scroll := ui.find_child("ChronicleSlotScroll", true, false) as ScrollContainer
		_expect(focused_slot is Button and focused_slot.get_parent().get_parent().name == "SaveSlot8", "D-pad should reach Chronicle 8 at %s" % resolution)
		_expect(scroll != null and focused_slot != null and scroll.get_global_rect().encloses(focused_slot.get_global_rect()), "Focused Chronicle should remain visible in the archive scroll at %s" % resolution)
		await _tap(JOY_BUTTON_B)
		_expect(not bool(ui.get("save_slots_shade").visible) and bool(ui.get("title_shade").visible), "Cancel should close load archive and restore title at %s" % resolution)
		ui.call("hide_title_screen")
		world.queue_free()
		await process_frame
		_remove_test_file(SAVE_PATH)
		_remove_test_file(RECOVERY_PATH)
		_remove_test_file(SLOT_STATE_PATH)
		_remove_test_file(SETTINGS_PATH)
		for slot in range(1, 9):
			_remove_test_file("%s%d.cfg" % [SAVE_PREFIX, slot])
	print("CONTROLLER_UI_NAVIGATION_V142 ", "PASS" if failures.is_empty() else "FAIL", " resolutions=", resolutions)
	for failure in failures:
		push_error(failure)
	if not failures.is_empty():
		quit(1)
		return
	quit(0)
