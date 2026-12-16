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

	var panel_style := ui.call("_panel_style") as StyleBoxFlat
	assert(panel_style.bg_color == Color(0.052, 0.055, 0.057, 0.985), "Menu panels should use the iron-charcoal surface.")
	assert(panel_style.border_width_bottom > panel_style.border_width_top, "Menu panels should have a visibly weighted lower edge.")
	assert(panel_style.content_margin_left >= 20, "Menu panels should retain generous readable spacing.")
	assert(theme.get_stylebox("grabber", "HSlider") != null, "Settings sliders should have a visible brass thumb.")
	var horizontal_separator := theme.get_stylebox("separator", "HSeparator") as StyleBoxLine
	var vertical_separator := theme.get_stylebox("separator", "VSeparator") as StyleBoxLine
	assert(horizontal_separator != null and not horizontal_separator.vertical, "Horizontal separators must use a horizontal line style.")
	assert(vertical_separator != null and vertical_separator.vertical, "Vertical separators must use a vertical line style.")
	assert(horizontal_separator != vertical_separator, "Horizontal and vertical separators must have independent style instances.")

	var hud: CanvasLayer = game.get_node("HUD")
	var primary_plate := hud.get_node("PrimaryStatusPlate") as PanelContainer
	var location_plate := hud.get_node("LocationPlate") as PanelContainer
	var interaction_plate := hud.get_node("InteractionPrompt") as PanelContainer
	var bar := hud.get_node("Vitality") as ProgressBar
	assert(primary_plate.get_theme_stylebox("panel").get_class() == "StyleBoxFlat", "The primary HUD plate should receive a shared iron frame.")
	assert(location_plate.get_theme_stylebox("panel").get_class() == "StyleBoxFlat", "The location plate should receive the navigation frame.")
	assert(interaction_plate.get_theme_stylebox("panel").get_class() == "StyleBoxFlat", "The interaction prompt should share the HUD frame language.")
	assert(bar.get_theme_stylebox("background") != null and bar.get_theme_stylebox("fill") != null, "HUD meters should retain framed, readable fills.")
	assert(ui.get("title_shade") != null and ui.get("settings_shade") != null and ui.get("help_shade") != null, "The title, settings, and help screens should remain present.")
	assert(ui.settings_shade.find_child("RelaxedFieldNeeds", true, false) != null, "Accessibility and field-need options should remain available.")
	assert(ui.settings_shade.find_child("SubtitleHighContrast", true, false) != null, "Subtitle contrast should remain available.")

	ui.free()
	game.free()
	await process_frame
	var settings_file := ProjectSettings.globalize_path(SETTINGS_PATH)
	if FileAccess.file_exists(settings_file):
		DirAccess.remove_absolute(settings_file)
	print("RETRO_UI_SKIN_V154_PASS: menu states, iron panels, HUD frames, and settings controls")
	quit(0)
