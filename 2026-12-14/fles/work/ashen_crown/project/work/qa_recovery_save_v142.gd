extends SceneTree

const TestWorld = preload("res://work/recovery_test_world.gd")
const MANUAL_PREFIX := "user://qa_v142_manual_"
const MANUAL_STATE := "user://qa_v142_slot_state.cfg"
const RECOVERY_PATH := "user://qa_v142_recovery.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world = TestWorld.new()
	root.add_child(world)
	world.save_slot_prefix = MANUAL_PREFIX
	world.save_slot_state_path = MANUAL_STATE
	world.recovery_save_path = RECOVERY_PATH
	world.active_save_slot = 1
	world.save_path = world._save_slot_path(1)
	world.quest_stage = 1
	world.objective = "MANUAL CHRONICLE BASELINE"
	if not world.save_game():
		_fail("Could not write the isolated manual Chronicle.")
		return
	var manual_path: String = world._save_slot_path(1)
	var before := ConfigFile.new()
	if before.load(manual_path) != OK:
		_fail("Could not read back the isolated manual Chronicle.")
		return
	var before_objective := str(before.get_value("progress", "objective", ""))
	var before_position: Vector3 = before.get_value("progress", "player_position", Vector3.ZERO)

	world.quest_stage = 3
	world.objective = "RECOVERY CHECKPOINT MUST NOT REPLACE MANUAL"
	world.world_flags.append("qa_recovery_flag")
	if not world.save_progress_silent():
		_fail("Progress checkpoint did not save to its separate path.")
		return
	if world.save_path != manual_path or int(world.active_save_slot) != 1:
		_fail("Automatic checkpoint changed the selected manual save target.")
		return
	if not world.has_recovery_save():
		_fail("Recovery save API did not detect the checkpoint.")
		return
	if not world.has_any_save():
		_fail("Title-screen save detection ignored the recovery checkpoint.")
		return
	var preview: Dictionary = world.get_recovery_preview()
	if not bool(preview.get("loadable", false)):
		_fail("Recovery preview did not mark the valid checkpoint loadable.")
		return
	if str(preview.get("objective", "")) != "RECOVERY CHECKPOINT MUST NOT REPLACE MANUAL":
		_fail("Recovery preview did not report the newest objective.")
		return

	var after := ConfigFile.new()
	if after.load(manual_path) != OK:
		_fail("Manual Chronicle became unreadable after autosave.")
		return
	if str(after.get_value("progress", "objective", "")) != before_objective:
		_fail("Automatic checkpoint overwrote the manual objective.")
		return
	if after.get_value("progress", "player_position", Vector3.ZERO) != before_position:
		_fail("Automatic checkpoint overwrote the manual position.")
		return
	if not world.save_recovery_checkpoint():
		_fail("Explicit recovery checkpoint action failed.")
		return
	world.load_recovery()
	if int(world.requested_load_slot) != world.RECOVERY_LOAD_SENTINEL:
		_fail("Recovery action did not route through the dedicated recovery load path.")
		return
	if world.save_path != manual_path or int(world.active_save_slot) != 1:
		_fail("Recovery action changed the selected manual Chronicle.")
		return

	var corrupt := ConfigFile.new()
	corrupt.set_value("meta", "save_version", 999)
	if corrupt.save(RECOVERY_PATH) != OK:
		_fail("Could not create the isolated newer-version fixture.")
		return
	var newer_preview: Dictionary = world.get_recovery_preview()
	if bool(newer_preview.get("loadable", true)):
		_fail("Newer-version recovery file was incorrectly marked loadable.")
		return
	var still_manual := ConfigFile.new()
	if still_manual.load(manual_path) != OK or str(still_manual.get_value("progress", "objective", "")) != before_objective:
		_fail("Unreadable/newer recovery preview altered the manual Chronicle.")
		return

	_cleanup()
	world.queue_free()
	print("RECOVERY_SAVE_V142_PASS: separate checkpoint write/preview/load routing preserves manual Chronicle content and selected slot.")
	quit(0)

func _fail(reason: String) -> void:
	_cleanup()
	printerr("RECOVERY_SAVE_V142_FAIL: " + reason)
	quit(1)

func _cleanup() -> void:
	for path in [MANUAL_PREFIX + "1.cfg", MANUAL_STATE, RECOVERY_PATH]:
		var absolute_path := ProjectSettings.globalize_path(path)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(absolute_path)
