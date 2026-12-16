extends SceneTree

const RetroUI := preload("res://scripts/retro_ui.gd")
const SETTINGS_PATH := "user://qa_subtitle_contrast_v153.cfg"


class FakeGame extends Node:
	var player: Node
	var message := Label.new()
	var subtitle_font_size := 18

	func _init() -> void:
		add_child(message)

	func set_audio_mix(_music: float, _effects: float, _ambience: float) -> void:
		pass

	func set_survival_pressure(_pressure: String) -> void:
		pass


func _initialize() -> void:
	call_deferred("_verify")


func _verify() -> void:
	var absolute_path := ProjectSettings.globalize_path(SETTINGS_PATH)
	if FileAccess.file_exists(absolute_path):
		DirAccess.remove_absolute(absolute_path)

	var game := FakeGame.new()
	root.add_child(game)
	var ui := RetroUI.new()
	ui.set("settings_path", SETTINGS_PATH)
	root.add_child(ui)
	ui.initialize(game)

	var contrast := ui.settings_shade.find_child("SubtitleHighContrast", true, false) as CheckButton
	assert(is_instance_valid(contrast), "The subtitle contrast option should be available beside subtitle sizing.")
	assert(not contrast.button_pressed, "High-contrast subtitles should default off.")
	assert(not game.message.has_theme_constant_override("outline_size"), "Default subtitle styling should not add an outline.")
	assert(game.message.get_theme_font_size("font_size") == 18, "Subtitle font size should retain its existing default.")

	contrast.set_pressed_no_signal(true)
	contrast.emit_signal("toggled", true)
	assert(game.message.has_theme_constant_override("outline_size"), "Enabling the option should immediately outline the message label.")
	assert(game.message.get_theme_constant("outline_size") == 3)
	assert(game.message.has_theme_color_override("font_shadow_color"), "Enabling should also add the readable shadow.")
	assert(game.message.get_theme_font_size("font_size") == 18, "Changing contrast must not change subtitle size.")

	ui.free()
	var restored_ui := RetroUI.new()
	restored_ui.set("settings_path", SETTINGS_PATH)
	root.add_child(restored_ui)
	restored_ui.initialize(game)
	var restored_option := restored_ui.settings_shade.find_child("SubtitleHighContrast", true, false) as CheckButton
	assert(restored_option.button_pressed, "The enabled option should restore from the settings file.")
	assert(game.message.has_theme_constant_override("outline_size"), "Restored settings should reapply the style.")
	assert(game.message.get_theme_font_size("font_size") == 18, "Reloading contrast must preserve subtitle size.")

	restored_option.set_pressed_no_signal(false)
	restored_option.emit_signal("toggled", false)
	assert(not game.message.has_theme_constant_override("outline_size"), "Disabling should immediately remove the outline.")
	assert(not game.message.has_theme_color_override("font_shadow_color"), "Disabling should remove the shadow.")

	print("SUBTITLE_CONTRAST_V153_PASS: default off, immediate toggle, persisted reload, style reset, and unchanged font size")
	restored_ui.free()
	game.free()
	await process_frame
	if FileAccess.file_exists(absolute_path):
		DirAccess.remove_absolute(absolute_path)
	quit(0)
