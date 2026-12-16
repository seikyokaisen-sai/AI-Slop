extends SceneTree

const MAIN := preload("res://scenes/main.tscn")
const TEST_SAVE := "user://qa_thatchmere_spare_seat_v144.cfg"
const TEST_RECOVERY := "user://qa_thatchmere_spare_seat_v144.recovery.cfg"
const START_RECORD := "The Spare Seat: Sella asks who should bear the cost of keeping Thatchmere's late crossing available."
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("SPARE SEAT QA: " + message)

func _run() -> void:
	_remove_file(TEST_SAVE)
	_remove_file(TEST_RECOVERY)
	var world := MAIN.instantiate()
	world.set("save_path", TEST_SAVE)
	world.set("recovery_save_path", TEST_RECOVERY)
	root.add_child(world)
	current_scene = world
	for _frame in range(12): await process_frame
	world.get_node("RetroUI").call("hide_title_screen")
	var corridor := world.get_node_or_null("ThatchmereCorridor")
	_expect(is_instance_valid(corridor), "main scene installs the Thatchmere corridor")
	if not is_instance_valid(corridor):
		await _finish(world)
		return
	var areas: Dictionary = corridor.get("areas")
	var actors: Dictionary = corridor.get("actors")
	var player: Node = world.get("player")
	_expect(areas.has("parish_spare_tide") and areas.has("parish_spare_oil") and areas.has("parish_spare_rope") and areas.has("parish_spare_schedule"), "follow-up evidence and decision points exist in the settlement")
	_expect(not bool(corridor.call("_spare_seat_unlocked")), "follow-up is locked until the first record decision")
	world.call("interact_with", areas["parish_spare_tide"])
	_expect(not world.get("world_flags").has("thatchmere_spare_seat_started"), "locked evidence cannot start the follow-up early")
	var flags: Array = world.get("world_flags").duplicate()
	flags.append("thatchmere_parish_choice=community")
	world.set("world_flags", flags)
	corridor.call("restore_saved_state")
	_expect(bool(corridor.call("_spare_seat_unlocked")), "existing Parish outcome unlocks Sella's follow-up")
	var xp_before := int(player.get("experience"))
	world.call("interact_with", areas["parish_spare_tide"])
	_expect(world.get("world_flags").has("thatchmere_spare_seat_started"), "evidence-first exploration starts the new episode")
	_expect((world.get("quest_history") as Array).count(START_RECORD) == 1, "evidence-first start records exactly one Chronicle entry")
	world.call("interact_with", areas["parish_spare_tide"])
	_expect((world.get("quest_history") as Array).count(START_RECORD) == 1, "repeated clue inspection does not duplicate the Chronicle start")
	world.call("interact_with", areas["parish_spare_oil"])
	world.call("interact_with", areas["parish_spare_rope"])
	world.call("interact_with", areas["parish_spare_schedule"])
	_expect(not bool(world.get("dialogue_choice_active")), "schedule choice stays gated until Sella responds to all three traces")
	world.call("interact_with", actors["Sella Morn"])
	_expect(world.get("world_flags").has("thatchmere_spare_seat_sella_testimony"), "Sella's lived account follows the three distinct physical traces")
	world.call("interact_with", areas["parish_spare_schedule"])
	_expect(bool(world.get("dialogue_choice_active")), "complete evidence opens the operational night-watch choice")
	world.call("_resolve_dialogue_choice", "thatchmere_ferry_watch_resident_call")
	_expect(world.get("world_flags").has("thatchmere_ferry_watch_choice=resident_call"), "resident-called crossing policy persists")
	_expect(world.get("world_flags").has("xp_award_thatchmere_spare_seat"), "one-time episode reward is recorded")
	_expect(int(player.get("experience")) > xp_before, "the episode awards experience")
	_expect(str(corridor.get("spare_seat_board").text) == "FERRY WATCH\nRING TO OPEN\nCALLER SHARES WATCH", "visible pier board reflects the selected watch policy")
	_expect(is_equal_approx(float(corridor.get("spare_seat_lamp").light_energy),0.46), "lantern state reflects the resident-call outcome")
	var xp_after := int(player.get("experience"))
	corridor.call("resolve_choice", "thatchmere_ferry_watch_resident_call")
	_expect(int(player.get("experience")) == xp_after, "replaying a settled choice cannot repeat its reward")
	world.call("save_progress_silent")
	world.call("load_game")
	await process_frame
	_expect(world.get("world_flags").has("thatchmere_ferry_watch_choice=resident_call"), "manual progress save and load preserve the chosen watch")
	_expect(str(corridor.get("spare_seat_board").text) == "FERRY WATCH\nRING TO OPEN\nCALLER SHARES WATCH", "load restore reapplies the physical board aftermath")
	world.call("start_new_journey")
	_expect(not world.get("world_flags").has("thatchmere_spare_seat_started") and not world.get("world_flags").has("thatchmere_ferry_watch_choice=resident_call"), "New Journey clears follow-up quest state")
	_expect(str(corridor.get("spare_seat_board").text) == "FERRY WATCH\nNO RULE SET" and is_equal_approx(float(corridor.get("spare_seat_lamp").light_energy),0.0), "New Journey restores default lantern and board")
	await _finish(world)

func _remove_file(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _finish(world: Node) -> void:
	if is_instance_valid(world): world.queue_free()
	await process_frame
	_remove_file(TEST_SAVE)
	_remove_file(TEST_RECOVERY)
	if failures.is_empty():
		print("THATCHMERE_SPARE_SEAT_V144_PASS evidence_first, three_traces, Sella_testimony, operational_choice, visible_aftermath, reward_once, save_reload, new_journey_reset")
		quit(0)
	else:
		push_error("THATCHMERE_SPARE_SEAT_V144_FAIL count=%d" % failures.size())
		quit(1)
