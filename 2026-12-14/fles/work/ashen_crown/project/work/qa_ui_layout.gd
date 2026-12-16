extends SceneTree

const TEST_SETTINGS_PATH := "user://qa_v142_ui_settings.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	await process_frame
	var requested_size := Vector2i(
		int(OS.get_environment("ASHEN_UI_WIDTH")),
		int(OS.get_environment("ASHEN_UI_HEIGHT"))
	)
	if requested_size.x <= 0 or requested_size.y <= 0:
		requested_size = Vector2i(1280, 720)
	root.size = requested_size
	var main_scene := load("res://scenes/main.tscn") as PackedScene
	var main := main_scene.instantiate()
	root.add_child(main)
	for _frame in range(4):
		await process_frame
	var actual_size: Vector2i = root.get_visible_rect().size
	print("UI_VIEWPORT ", actual_size)
	var ui := main.get_node("RetroUI")
	var hud := main.get_node("HUD")
	var supply_line := main.get("inventory_label") as Label
	var equipment_line := main.get("equipment_label") as Label
	var objective_line := main.get("objective_label") as Label
	assert(supply_line != null and not supply_line.visible, "Persistent supply counts should stay in the Journal.")
	assert(equipment_line != null and not equipment_line.text.contains("\n"), "Persistent loadout should remain one line.")
	assert(objective_line != null and objective_line.text.begins_with("CURRENT THREAD"), "HUD should show one clearly labeled main objective.")
	print("HUD_HIERARCHY_OK  supplies_hidden=", not supply_line.visible, " loadout_lines=", equipment_line.text.count("\n") + 1)
	var player := main.get("player") as CharacterBody3D
	player.set("provisions", 62.0)
	player.set("exposure", 44.0)
	main.call("_update_hud")
	var provisions_bar := main.get("provisions_bar") as ProgressBar
	var exposure_bar := main.get("exposure_bar") as ProgressBar
	assert(provisions_bar.get_parent().visible and exposure_bar.get_parent().visible, "Low field meters should appear on the HUD.")
	var relaxed_setting := ui.find_child("RelaxedFieldNeeds", true, false) as CheckButton
	assert(relaxed_setting != null, "Settings should expose a relaxed survival option.")
	ui.set("settings_path", TEST_SETTINGS_PATH)
	if FileAccess.file_exists(TEST_SETTINGS_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS_PATH))
	ui.set("settings_config", ConfigFile.new())
	ui.call("_set_setting", true, "relaxed_survival")
	assert(str(main.get("survival_pressure_mode")) == "relaxed", "The settings value should reach the live world rules.")
	ui.call("_set_setting", false, "relaxed_survival")
	main.call("_set_inventory_page", "SUPPLIES")
	var supply_actions := main.get("field_supply_actions") as HBoxContainer
	assert(supply_actions.visible and supply_actions.get_child_count() == 4, "Journal supplies page should expose the four usable field supplies.")
	main.call("_set_inventory_page", "EQUIPMENT")
	print("FIELD_NEEDS_UI_OK  warning meters, four supply actions, relaxed setting")
	_check_rect(hud.get_node("LocationPlate") as Control, actual_size)
	_check_rect(ui.get_node("TitleShade/TitlePanel") as Control, actual_size)
	var left_hud := hud.get_child(0) as Control
	var location := hud.get_node("LocationPlate") as Control
	print("HUD_LEFT_RECT ", left_hud.get_global_rect(), " visible=", left_hud.visible)
	print("HUD_X_OVERLAP ", left_hud.get_global_rect().intersects(location.get_global_rect()))
	assert(_is_rect_inside(left_hud, actual_size), "Expanded low-meter HUD must remain inside the viewport.")
	assert(not left_hud.get_global_rect().intersects(location.get_global_rect()), "Left and right HUD groups must not overlap.")
	var tutorial_panel := main.get("tutorial_panel") as Control
	assert(tutorial_panel != null, "Story tutorial card must exist for every playable viewport.")
	tutorial_panel.visible = true
	await process_frame
	_check_rect(tutorial_panel, actual_size)
	assert(not tutorial_panel.get_global_rect().intersects(left_hud.get_global_rect()), "Story tutorial card must not cover the persistent HUD.")
	assert(not tutorial_panel.get_global_rect().intersects(location.get_global_rect()), "Story tutorial card must not cover the location plate.")
	var interaction_prompt := hud.get_node("InteractionPrompt") as Control
	var navigation := main.get("navigation_label") as Control
	var subtitle := main.get("message") as Control
	interaction_prompt.get_child(0).text = "E  SPEAK WITH MIRA"
	interaction_prompt.visible = true
	navigation.text = "◆  OBJECTIVE  ·  12m  ·  N"
	navigation.visible = true
	main.call("_refresh_tutorial_competitors")
	assert(not interaction_prompt.visible and not navigation.visible, "An active lesson should clear transient interaction and navigation labels until dismissed.")
	subtitle.text = "The first road opens."
	subtitle.visible = true
	assert(not tutorial_panel.get_global_rect().intersects(subtitle.get_global_rect()), "The opening lesson must leave the subtitle lane clear.")
	var toast := hud.get_node("AchievementToast") as Control
	assert(not tutorial_panel.get_global_rect().intersects(toast.get_global_rect()), "The lesson card must not cover the achievement toast.")
	subtitle.visible = false
	tutorial_panel.visible = false
	main.call("_refresh_tutorial_competitors")
	var pause_shade := ui.get_node("PauseShade") as Control
	var title_shade := ui.get_node("TitleShade") as Control
	title_shade.visible = false
	pause_shade.visible = true
	await process_frame
	_check_rect(ui.get_node("PauseShade/PauseMenu") as Control, actual_size)
	var pause_actions := ui.find_child("PauseActionScroll", true, false)
	if pause_actions == null:
		print("PAUSE_SCROLL_MISSING")
	else:
		print("PAUSE_SCROLL_RECT ", (pause_actions as Control).get_global_rect())
	pause_shade.visible = false
	var settings_shade := ui.get_node("SettingsShade") as Control
	settings_shade.visible = true
	await process_frame
	_check_rect(ui.get_node("SettingsShade/SettingsPanel") as Control, actual_size)
	var settings_scroll := ui.find_child("SettingsControlsScroll", true, false)
	if settings_scroll == null:
		print("SETTINGS_SCROLL_MISSING")
	else:
		print("SETTINGS_SCROLL_RECT ", (settings_scroll as Control).get_global_rect())
	var text_scale_button := ui.get("text_scale_button") as Button
	var text_scale_before := text_scale_button.get_theme_font_size("font_size")
	ui.call("_toggle_text_scale")
	var text_scale_large := text_scale_button.get_theme_font_size("font_size")
	ui.call("_toggle_text_scale")
	var text_scale_restored := text_scale_button.get_theme_font_size("font_size")
	print("TEXT_SCALE ", text_scale_before, " -> ", text_scale_large, " -> ", text_scale_restored)
	settings_shade.visible = false
	var help_shade := ui.get_node("HelpShade") as Control
	help_shade.visible = true
	await process_frame
	var help_panel := ui.get_node("HelpShade/HelpPanel") as Control
	_check_rect(help_panel, actual_size)
	assert(_is_rect_inside(help_panel, actual_size), "Help panel must fit the viewport without topic-row overflow.")
	help_shade.visible = false
	var journal := hud.get_node("InventoryPanel") as Control
	journal.visible = true
	await process_frame
	_check_rect(journal, actual_size)
	if FileAccess.file_exists(TEST_SETTINGS_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS_PATH))
	print("UI_LAYOUT_CHECK_COMPLETE")
	quit()

func _check_rect(control: Control, viewport_size: Vector2i) -> void:
	var rect := control.get_global_rect()
	var inside := _is_rect_inside(control, viewport_size)
	print("PANEL ", control.name, " ", rect, " INSIDE=", inside)
	assert(inside, control.name + " must fit inside the viewport.")

func _is_rect_inside(control: Control, viewport_size: Vector2i) -> bool:
	var rect := control.get_global_rect()
	return rect.position.x >= -1.0 and rect.position.y >= -1.0 and rect.end.x <= float(viewport_size.x) + 1.0 and rect.end.y <= float(viewport_size.y) + 1.0
