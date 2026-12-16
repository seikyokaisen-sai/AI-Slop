extends SceneTree

const RetroUIScript := preload("res://scripts/retro_ui.gd")

class FailingSaveGame:
	extends Node

	func get_save_slots() -> Array:
		return [{"slot": 1, "exists": false, "chapter": "EMPTY"}]

	func save_to_slot(_slot: int, _overwrite: bool) -> bool:
		return false

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game := FailingSaveGame.new()
	root.add_child(game)
	var ui = RetroUIScript.new()
	root.add_child(ui)
	ui.set("game", game)
	ui.call("_apply_global_theme")
	ui.call("_build_save_slots_screen")
	ui.set("save_slots_mode", "save")
	var shade: Control = ui.get("save_slots_shade")
	shade.visible = true

	ui.call("_commit_save_slot", 1, false)
	var notice: Label = ui.get("save_slots_notice")
	_expect(notice != null and notice.visible, "a failed save should display an in-archive warning")
	_expect(notice != null and notice.text.contains("COULD NOT BE RECORDED"), "the notice should state that recording failed")
	_expect(shade.visible, "a failed save should keep the archive open for recovery")
	var slots: VBoxContainer = ui.get("save_slots_list")
	_expect(slots.get_child_count() == 1, "the failed save should refresh the slot list for another attempt")

	ui.queue_free()
	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("SAVE_ERROR_FEEDBACK_V150_PASS notice=visible archive=open slot_list=refreshed")
		quit(0)
	else:
		push_error("SAVE_ERROR_FEEDBACK_V150_FAIL count=%d" % failures.size())
		quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)
