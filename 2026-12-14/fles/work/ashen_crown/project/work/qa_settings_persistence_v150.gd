extends SceneTree

const RetroUIScript := preload("res://scripts/retro_ui.gd")
const MISSING_PATH := "user://settings_missing_v150.cfg"
const MALFORMED_PATH := "user://settings_malformed_v150.cfg"
const BLOCKER_PATH := "user://settings_blocker_v150"
const VALID_PATH := "user://settings_persistence_v150.cfg"
const MALFORMED_CONTENT := "[settings\nsubtitle_size = broken"

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_cleanup_test_files()
	var ui = RetroUIScript.new()
	root.add_child(ui)

	ui.set("settings_path", MISSING_PATH)
	var missing_error: int = ui.call("_load_settings_file")
	_expect(missing_error == ERR_FILE_NOT_FOUND, "a missing settings file should remain a normal first-launch state")
	_expect(str(ui.get("settings_load_notice")).is_empty(), "a missing settings file should not warn the player")

	var malformed_file := FileAccess.open(MALFORMED_PATH, FileAccess.WRITE)
	_expect(malformed_file != null, "failed to create malformed settings input")
	if malformed_file != null:
		malformed_file.store_string(MALFORMED_CONTENT)
		malformed_file.close()
	ui.set("settings_path", MALFORMED_PATH)
	var load_error: int = ui.call("_load_settings_file")
	_expect(load_error != OK and load_error != ERR_FILE_NOT_FOUND, "malformed settings should report a load error")
	_expect(not str(ui.get("settings_load_notice")).is_empty(), "malformed settings should create a user-facing recovery notice")
	var config: ConfigFile = ui.get("settings_config")
	_expect(int(config.get_value("settings", "subtitle_size", 18)) == 18, "malformed settings should be discarded in favor of safe defaults")
	ui.call("_apply_global_theme")
	ui.call("_build_settings_screen")
	ui.call("_load_settings")
	var notice: Label = ui.get("settings_notice")
	_expect(notice != null and notice.visible, "the settings screen should show a notice after a malformed settings load")
	_expect(notice != null and notice.text.contains("DEFAULTS"), "the load notice should explain that defaults are active")
	var preserved_file := FileAccess.open(MALFORMED_PATH, FileAccess.READ)
	_expect(preserved_file != null and preserved_file.get_as_text() == MALFORMED_CONTENT, "loading defaults should not silently overwrite malformed settings")
	if preserved_file != null:
		preserved_file.close()

	var blocker := FileAccess.open(BLOCKER_PATH, FileAccess.WRITE)
	_expect(blocker != null, "failed to create the settings-path blocker")
	if blocker == null:
		_cleanup_test_files()
		ui.queue_free()
		await process_frame
		_finish()
		return
	blocker.store_string("block")
	blocker.close()

	ui.set("settings_path", BLOCKER_PATH.path_join("settings.cfg"))
	ui.call("_set_setting", 23, "subtitle_size")
	_expect(notice != null and notice.visible, "a failed settings write should show a visible warning")
	_expect(notice != null and notice.text.contains("ONLY UNTIL YOU EXIT"), "the warning should explain that changes are temporary")

	ui.set("settings_path", VALID_PATH)
	ui.call("_set_setting", 24, "subtitle_size")
	_expect(notice != null and not notice.visible, "a successful write should clear the warning")
	var saved_config := ConfigFile.new()
	var persisted_load_error := saved_config.load(VALID_PATH)
	_expect(persisted_load_error == OK, "a later successful settings write should persist to disk")
	_expect(int(saved_config.get_value("settings", "subtitle_size", 0)) == 24, "the persisted settings value should match the latest change")

	_cleanup_test_files()
	ui.queue_free()
	await process_frame
	_finish()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)


func _cleanup_test_files() -> void:
	for path in [MISSING_PATH, MALFORMED_PATH, BLOCKER_PATH, VALID_PATH]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _finish() -> void:
	if failures.is_empty():
		print("SETTINGS_PERSISTENCE_V150_PASS failure_notice=visible recovery=clears value=persisted")
		quit(0)
	else:
		push_error("SETTINGS_PERSISTENCE_V150_FAIL count=%d" % failures.size())
		quit(1)
