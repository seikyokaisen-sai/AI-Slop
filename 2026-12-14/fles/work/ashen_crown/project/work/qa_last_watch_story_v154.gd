extends SceneTree

const MAIN_SCENE := preload("res://scenes/main.tscn")
const SAVE_PATH := "user://qa_last_watch_v154.cfg"
const RECOVERY_PATH := "user://qa_last_watch_v154_recovery.cfg"
const LEGACY_PATH := "user://qa_last_watch_v154_legacy.cfg"

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("LAST WATCH QA: " + message)


func _remove_saves() -> void:
	for path in [SAVE_PATH, RECOVERY_PATH, LEGACY_PATH]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _complete_watch_story(world: Node, choice_id: String) -> void:
	world.set("save_path", SAVE_PATH)
	world.set("recovery_save_path", RECOVERY_PATH)
	world.set("active_save_slot", 0)
	world.set("autosave_suspended", false)
	var start_line := str(world.call("advance_quest", "Brother Cael"))
	_check(start_line.contains("Bring back their sigils"), "Cael starts the evidence-led watch inquiry")
	_check(int(world.get("watch_quest_state")) == 1, "The watch story enters its saved active state")

	for evidence in [
		["Watch Sigil — Fallen Post", "watch_sigil_post"],
		["Watch Sigil — Root Hollow", "watch_sigil_roots"],
		["Watch Sigil — Bell Tree", "watch_sigil_bell"]
	]:
		var sigil := world.get_node_or_null(NodePath(str(evidence[0]))) as Area3D
		_check(sigil != null, "The authored sigil exists: " + str(evidence[0]))
		if sigil != null:
			world.call("interact_with", sigil)
			_check((world.get("world_flags") as Array).has(str(evidence[1])), "The sigil's stable evidence flag is recorded")

	var splice := world.get_node_or_null("Upper Signal Splice") as Area3D
	var ledger := world.get_node_or_null("Blackpine Watch Ledger") as Area3D
	_check(splice != null and ledger != null, "The physical splice and ledger evidence are present")
	if splice != null:
		var splice_reply := str(world.call("interact_with", splice))
		_check(splice_reply.contains("sealing ribbon"), "The splice reveals evidence against the Crown's false all-clear")
	if ledger != null:
		var ledger_reply := str(world.call("interact_with", ledger))
		_check(ledger_reply.contains("I gave them the order"), "Cael's own ledger complicates the sentries' account")
	var sable_line := str(world.call("advance_quest", "Sable the Tracker"))
	_check(sable_line.contains("Maybe he ran") and sable_line.contains("Maybe he drew them off"), "Sable is an honest, uncertain witness")
	world.set("inventory_page", "JOURNAL")
	var journal := str(world.call("_inventory_page_text"))
	_check(journal.contains("fallen-post sigil") and journal.contains("bell-tree sigil") and journal.contains("crossed-out ledger") and journal.contains("Sable's track account"), "The Field Journal names the distinct sigil, document, and witness evidence")
	var choice_line := str(world.call("advance_quest", "Brother Cael"))
	_check(bool(world.get("dialogue_choice_active")) and choice_line.contains("people who live here should decide"), "Cael leaves the signal's risk to the people who live there")

	var expansion := world.get_node_or_null("V40OpenWorldExpansion")
	if expansion != null:
		expansion.set("currency", 200)
	var currency_before := int(expansion.get("currency")) if expansion != null else -1
	world.call("_resolve_dialogue_choice", choice_id)
	var flags: Array = world.get("world_flags")
	var outcome_flag := "blackpine_watch_rung" if choice_id == "watch_signal_ring" else "blackpine_watch_silent"
	_check(flags.has("blackpine_watch_resolved") and flags.has(outcome_flag), "The chosen physical signal outcome is stored")
	_check(flags.has("blackpine_watch_reward_granted"), "The outcome records its one-time reward transaction")
	_check(int(world.get("watch_quest_state")) == 2, "The selected outcome completes the regional arc")
	var currency_after_outcome := int(expansion.get("currency")) if expansion != null else -1
	if expansion != null:
		_check(currency_after_outcome >= currency_before + 35, "The outcome grants its 35-coin reward alongside any earned milestone rewards")
	var beacon_light := world.get_node_or_null("Watchpost Signal Rope/WatchBeaconLight") as OmniLight3D
	var beacon_lens := world.get_node_or_null("Watchpost Signal Rope/WatchBeaconLens") as MeshInstance3D
	_check(beacon_light != null, "The signal beacon has a visible physical state")
	_check(beacon_lens != null, "The signal beacon has a visible lens")
	if beacon_light != null:
		_check((float(beacon_light.light_energy) > 0.0) == (choice_id == "watch_signal_ring"), "The chosen outcome visibly changes the beacon")
	if beacon_lens != null and beacon_lens.material_override is StandardMaterial3D:
		var lens_material := beacon_lens.material_override as StandardMaterial3D
		_check((float(lens_material.emission_energy_multiplier) > 0.0) == (choice_id == "watch_signal_ring"), "The chosen outcome changes the visible beacon lens")
	world.set("inventory_page", "JOURNAL")
	journal = str(world.call("_inventory_page_text"))
	var outcome_status := "Complete — warning carried to the valley" if choice_id == "watch_signal_ring" else "Complete — names kept with families"
	_check(journal.contains("The Last Watch — " + outcome_status), "The Journal names the selected aftermath")
	var callback := str(world.call("advance_quest", "Sable the Tracker"))
	_check(callback.contains("open road") == (choice_id == "watch_signal_ring"), "Sable's return line reflects the choice")

	world.call("begin_dialogue_choice", "QA retry", [{"id":choice_id, "label":"Retry"}])
	world.call("_resolve_dialogue_choice", choice_id)
	_check((world.get("world_flags") as Array).count("blackpine_watch_reward_granted") == 1, "Repeating the choice preserves one reward marker")
	if expansion != null:
		_check(int(expansion.get("currency")) == currency_after_outcome, "Repeating the choice cannot duplicate story or milestone coins")

	_check(bool(world.call("save_progress_silent")), "The chosen signal and reward save to recovery")
	world.set("save_path", RECOVERY_PATH)
	world.call("load_game", -2)
	await process_frame
	flags = world.get("world_flags")
	_check(flags.has(outcome_flag) and flags.has("blackpine_watch_reward_granted"), "Recovery load restores the outcome and reward marker")
	_check(int(world.get("watch_quest_state")) == 2, "Recovery load restores completed Journal state")
	world.set("inventory_page", "JOURNAL")
	journal = str(world.call("_inventory_page_text"))
	_check(journal.contains("The Last Watch — " + outcome_status), "The chosen Journal aftermath survives recovery load")
	beacon_light = world.get_node_or_null("Watchpost Signal Rope/WatchBeaconLight") as OmniLight3D
	if beacon_light != null:
		_check((float(beacon_light.light_energy) > 0.0) == (choice_id == "watch_signal_ring"), "Recovery load reapplies the saved physical signal")
	beacon_lens = world.get_node_or_null("Watchpost Signal Rope/WatchBeaconLens") as MeshInstance3D
	if beacon_lens != null and beacon_lens.material_override is StandardMaterial3D:
		var restored_lens_material := beacon_lens.material_override as StandardMaterial3D
		_check((float(restored_lens_material.emission_energy_multiplier) > 0.0) == (choice_id == "watch_signal_ring"), "Recovery load restores the saved beacon lens state")


func _run() -> void:
	_remove_saves()
	var world := MAIN_SCENE.instantiate()
	root.add_child(world)
	current_scene = world
	for _frame in range(4):
		await process_frame
	world.get_node("RetroUI").call("hide_title_screen")
	world.set("opening_cinematic_running", false)
	await _complete_watch_story(world, "watch_signal_ring")

	world.call("start_new_journey")
	await process_frame
	world.set("opening_cinematic_running", false)
	var flags: Array = world.get("world_flags")
	_check(int(world.get("watch_quest_state")) == 0 and int(world.get("watch_relics")) == 0, "New Journey clears the watch counters")
	_check(not flags.has("blackpine_watch_resolved") and not flags.has("blackpine_watch_reward_granted"), "New Journey clears the old outcome and reward")
	var beacon_light := world.get_node_or_null("Watchpost Signal Rope/WatchBeaconLight") as OmniLight3D
	_check(beacon_light != null and is_zero_approx(float(beacon_light.light_energy)), "New Journey restores the beacon's unlit physical state")
	var beacon_lens := world.get_node_or_null("Watchpost Signal Rope/WatchBeaconLens") as MeshInstance3D
	_check(beacon_lens != null and beacon_lens.material_override is StandardMaterial3D and is_equal_approx(float((beacon_lens.material_override as StandardMaterial3D).emission_energy_multiplier), 0.18), "New Journey restores the beacon lens")

	await _complete_watch_story(world, "watch_signal_shelter")
	var legacy := ConfigFile.new()
	legacy.set_value("meta", "save_version", 19)
	legacy.set_value("progress", "quest_stage", int(world.get("quest_stage")))
	legacy.set_value("progress", "objective", str(world.get("objective")))
	legacy.set_value("world", "watch_quest_state", 2)
	legacy.set_value("world", "watch_relics", 3)
	legacy.set_value("world", "world_flags", PackedStringArray(["blackpine_watch_restored"]))
	var expansion := world.get_node_or_null("V40OpenWorldExpansion")
	if expansion != null:
		expansion.call("save_to_config", legacy)
	_check(legacy.save(LEGACY_PATH) == OK, "The old completed-watch save fixture is written")
	var legacy_currency := int(expansion.get("currency")) if expansion != null else -1
	world.set("save_path", LEGACY_PATH)
	world.set("active_save_slot", 0)
	world.call("load_game")
	await process_frame
	flags = world.get("world_flags")
	_check(flags.has("blackpine_watch_resolved") and flags.has("blackpine_watch_rung"), "Legacy completed saves recover their historic lit outcome")
	_check(not flags.has("blackpine_watch_reward_granted"), "Legacy completion does not invent a modern reward transaction")
	if expansion != null:
		_check(int(expansion.get("currency")) == legacy_currency, "Legacy completion does not pay the reward again")
	world.queue_free()
	await process_frame
	_remove_saves()
	if failures.is_empty():
		print("LAST_WATCH_STORY_V154_PASS evidence=witness=choice=journal=reward_once=save_load=new_journey")
		quit(0)
	else:
		push_error("LAST_WATCH_STORY_V154_FAIL count=%d" % failures.size())
		quit(1)
