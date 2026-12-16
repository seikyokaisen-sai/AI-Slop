extends SceneTree

const RetroUI := preload("res://scripts/retro_ui.gd")
const SETTINGS_PATH := "user://qa_retro_ui_skin_v154.cfg"


class FakeGame extends Node:
	var player: Node
	var message := Label.new()
	var subtitle_font_size := 18

	func _init() -> void:
		var hud := CanvasLayer.new()
		hud.name = "HUD"
		add_child(hud)

		var primary_plate := PanelContainer.new()
		primary_plate.name = "PrimaryStatusPlate"
		hud.add_child(primary_plate)
		var location_plate := PanelContainer.new()
		location_plate.name = "LocationPlate"
		hud.add_child(location_plate)
		var interaction_plate := PanelContainer.new()
		interaction_plate.name = "InteractionPrompt"
		hud.add_child(interaction_plate)
		var objective_plate := PanelContainer.new()
		objective_plate.name = "ObjectiveNavigationPlate"
		hud.add_child(objective_plate)
		var journal_panel := PanelContainer.new()
		journal_panel.name = "InventoryPanel"
		var journal_style := StyleBoxFlat.new()
		journal_style.border_color = Color(0.2, 0.8, 0.5)
		journal_panel.add_theme_stylebox_override("panel", journal_style)
		hud.add_child(journal_panel)
		var journal_action := Button.new()
		journal_action.name = "JournalAction"
		hud.add_child(journal_action)
		var bar := ProgressBar.new()
		bar.name = "Vitality"
		hud.add_child(bar)
		add_child(message)

	func set_audio_mix(_music: float, _effects: float, _ambience: float) -> void:
		pass

	func set_survival_pressure(_pressure: String) -> void:
		pass


func _initialize() -> void:
	var settings_file := ProjectSettings.globalize_path(SETTINGS_PATH)
	if FileAccess.file_exists(settings_file):
		DirAccess.remove_absolute(settings_file)
	call_deferred("_verify")


func _verify() -> void:
	var game := FakeGame.new()
	root.add_child(game)
	var ui := RetroUI.new()
	ui.set("settings_path", SETTINGS_PATH)
	root.add_child(ui)
	ui.initialize(game)

	var theme: Theme = ui.get("shared_theme")
	var normal := theme.get_stylebox("normal", "Button") as StyleBoxFlat
	var hover := theme.get_stylebox("hover", "Button") as StyleBoxFlat
	var pressed := theme.get_stylebox("pressed", "Button") as StyleBoxFlat
	var focus := theme.get_stylebox("focus", "Button") as StyleBoxFlat
	var disabled := theme.get_stylebox("disabled", "Button") as StyleBoxFlat
	assert(normal.bg_color != hover.bg_color, "Hover should visibly lift the button from its resting state.")
	assert(pressed.bg_color != hover.bg_color, "Pressed should read as a distinct, warm action state.")
	assert(focus.border_width_left > hover.border_width_left, "Keyboard focus should have a stronger edge than hover.")
	assert(disabled.bg_color != normal.bg_color, "Disabled actions should not look available.")
	assert(disabled.border_color != normal.border_color, "Disabled actions should have their own quiet frame.")
	var checkbox_normal := theme.get_stylebox("normal", "CheckButton") as StyleBoxFlat
	var checkbox_hover := theme.get_stylebox("hover", "CheckButton") as StyleBoxFlat
	assert(checkbox_normal != null and checkbox_hover != null and checkbox_normal.bg_color != checkbox_hover.bg_color, "Settings toggles should have shared hover feedback.")

	var panel_style := ui.call("_panel_style") as StyleBoxFlat
	assert(panel_style.bg_color == Color(0.042, 0.052, 0.063, 0.985), "Menu panels should use the cool iron-charcoal surface.")
	assert(panel_style.border_width_bottom > panel_style.border_width_top, "Menu panels should have a visibly weighted lower edge.")
	assert(panel_style.content_margin_left >= 20 and panel_style.content_margin_top >= 16, "Menu panels should retain consistent readable spacing.")
	assert(panel_style.get_corner_radius(CORNER_TOP_LEFT) == 0, "Frames should use the shared squared, engraved edge language.")
	assert(theme.get_stylebox("grabber", "HSlider") != null, "Settings sliders should have a visible brass thumb.")
	var horizontal_separator := theme.get_stylebox("separator", "HSeparator") as StyleBoxLine
	var vertical_separator := theme.get_stylebox("separator", "VSeparator") as StyleBoxLine
	assert(horizontal_separator != null and not horizontal_separator.vertical, "Horizontal separators must use a horizontal line style.")
	assert(vertical_separator != null and vertical_separator.vertical, "Vertical separators must use a vertical line style.")
	assert(horizontal_separator != vertical_separator, "Horizontal and vertical separators must have independent style instances.")
	var panel_bounds := [
		[Vector2(940, 530), Vector2(20, 14)],
		[Vector2(760, 560), Vector2(20, 16)],
		[Vector2(920, 480), Vector2(20, 14)],
		[Vector2(960, 620), Vector2(16, 12)],
		[Vector2(800, 590), Vector2(16, 14)],
		[Vector2(560, 208), Vector2(20, 16)],
		[Vector2(520, 310), Vector2(20, 16)],
	]
	for viewport_size in [Vector2(640, 480), Vector2(800, 600), Vector2(960, 540), Vector2(1280, 720)]:
		for bounds in panel_bounds:
			var maximum: Vector2 = bounds[0]
			var margins: Vector2 = bounds[1]
			var fitted: Vector2 = ui.call("_centered_panel_size", maximum, margins, viewport_size)
			assert(fitted.x >= 0.0 and fitted.y >= 0.0, "Centered overlays must not receive negative sizes.")
			assert(fitted.x + margins.x * 2.0 <= viewport_size.x and fitted.y + margins.y * 2.0 <= viewport_size.y, "Title, pause, settings, help, archive, and loading panels must remain in all share-build windows.")

	var hud: CanvasLayer = game.get_node("HUD")
	var primary_plate := hud.get_node("PrimaryStatusPlate") as PanelContainer
	var location_plate := hud.get_node("LocationPlate") as PanelContainer
	var interaction_plate := hud.get_node("InteractionPrompt") as PanelContainer
	var objective_plate := hud.get_node("ObjectiveNavigationPlate") as PanelContainer
	var journal_panel := hud.get_node("InventoryPanel") as PanelContainer
	var journal_action := hud.get_node("JournalAction") as Button
	var bar := hud.get_node("Vitality") as ProgressBar
	var primary_style := primary_plate.get_theme_stylebox("panel") as StyleBoxFlat
	var location_style := location_plate.get_theme_stylebox("panel") as StyleBoxFlat
	var interaction_style := interaction_plate.get_theme_stylebox("panel") as StyleBoxFlat
	var objective_style := objective_plate.get_theme_stylebox("panel") as StyleBoxFlat
	assert(primary_style != null and primary_style.get_class() == "StyleBoxFlat", "The primary HUD plate should receive a shared iron frame.")
	assert(primary_style.border_width_left > location_style.border_width_left, "The primary status plate should read as the strongest HUD tier.")
	assert(location_style.border_color != interaction_style.border_color, "Location and interaction plates should use distinct accents.")
	assert(objective_style.border_color != location_style.border_color, "Objective navigation should remain distinct from location context.")
	assert(primary_style.content_margin_left <= 10, "HUD plates should keep compact-safe inner margins.")
	assert((journal_panel.get_theme_stylebox("panel") as StyleBoxFlat).border_color == Color(0.2, 0.8, 0.5), "The shared HUD skin should preserve Journal-specific panel surfaces.")
	assert(location_plate.get_theme_stylebox("panel").get_class() == "StyleBoxFlat", "The location plate should receive the navigation frame.")
	assert(interaction_plate.get_theme_stylebox("panel").get_class() == "StyleBoxFlat", "The interaction prompt should share the HUD frame language.")
	assert(bar.get_theme_stylebox("background") != null and bar.get_theme_stylebox("fill") != null, "HUD meters should retain framed, readable fills.")
	assert(bar.custom_minimum_size.y >= 18.0, "HUD meters should keep enough height for legible values.")
	assert(journal_action.focus_mode == Control.FOCUS_ALL, "Existing Journal, shop, and dialogue actions should enter keyboard focus navigation.")
	assert(ui.get("title_shade") != null and ui.get("settings_shade") != null and ui.get("help_shade") != null, "The title, settings, and help screens should remain present.")
	assert(ui.settings_shade.find_child("KeyBindingAction", true, false) != null, "Calibration should expose persistent keyboard remapping.")
	assert(ui.settings_shade.find_child("RelaxedFieldNeeds", true, false) != null, "Accessibility and field-need options should remain available.")
	assert(ui.settings_shade.find_child("SubtitleHighContrast", true, false) != null, "Subtitle contrast should remain available.")
	var remappable_actions: Array = ui.call("_remappable_actions")
	assert(remappable_actions.has(&"inventory") and remappable_actions.has(&"world_map") and remappable_actions.has(&"interact"), "Remapping should cover Journal, chart, and core interaction actions.")
	var original_interact_key := int(ui.call("_action_keycode", &"interact"))
	assert(original_interact_key > 0 and not bool(ui.call("_binding_key_conflicts", &"interact", KEY_F12)), "The interaction action should have a remappable keyboard binding.")
	ui.set("key_remap_action", "interact")
	ui.call("_finish_key_remap", KEY_F12)
	assert(int(ui.call("_action_keycode", &"interact")) == KEY_F12, "A captured key should update its InputMap action.")
	var settings_config: ConfigFile = ui.get("settings_config")
	assert(int(settings_config.get_value("bindings", "interact", 0)) == KEY_F12, "Remapped keys should persist independently of gameplay settings.")
	ui.call("_replace_action_key", &"interact", original_interact_key)
	settings_config.erase_section_key("bindings", "interact")
	var loading_panel := ui.loading_shade.find_child("PanelContainer", true, false) as PanelContainer
	assert(loading_panel != null and loading_panel.get_theme_stylebox("panel").get_class() == "StyleBoxFlat", "Loading should use the shared iron frame.")

	ui.free()
	game.free()
	await process_frame
	var settings_file := ProjectSettings.globalize_path(SETTINGS_PATH)
	if FileAccess.file_exists(settings_file):
		DirAccess.remove_absolute(settings_file)
	print("RETRO_UI_SKIN_V154_PASS: shared states, compact frames, focus navigation, remapping, subtitles, and HUD")
	quit(0)
