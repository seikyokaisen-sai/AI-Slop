extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const RECOVERY := "user://qa_v153_gullwatch_signal_story.cfg"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game := MainScene.instantiate()
	game.set("recovery_save_path", RECOVERY)
	root.add_child(game)
	current_scene = game
	for _frame in range(6):
		await process_frame
	paused = false
	game.get_node("RetroUI").call("hide_title_screen")
	game.set("opening_cinematic_running", false)
	for _frame in range(6):
		await process_frame

	var register := game.get_node_or_null("Nine-Lantern Shutter Register") as Area3D
	assert(is_instance_valid(register), "The existing Nine-Lantern register must start the optional story.")
	assert(str(register.get_meta("interactable")) == "gullwatch_signal_register")
	var objective_before := str(game.get("objective"))
	var flags: Array = game.get("world_flags")
	var service_slate := game.get_node("Signal Crown Service Slate") as Area3D
	var service_marker := service_slate.get_node("SignalEvidenceMarker") as Label3D
	assert(not service_marker.visible, "Evidence markers should not reveal the optional story before it starts.")
	var early_evidence := str(game.call("interact_with", service_slate))
	assert(early_evidence.contains("Read the Shutter Register"), "Evidence must not be collected before the story starts.")
	assert(not flags.has("gullwatch_signal_evidence_drum"))

	var opening := str(game.call("interact_with", register))
	assert(opening.contains("Compare the service slate"), "The register should explain the next steps.")
	assert(flags.has("gullwatch_signal_started"))
	assert(str(game.get("objective")) == objective_before, "The side story must not overwrite the main objective.")
	assert(service_marker.visible, "Starting the story should make unrecorded traces easier to spot.")
	game.set("inventory_page", "JOURNAL")
	var started_journal := str(game.call("_inventory_page_text"))
	assert(started_journal.contains("○ service slate") and started_journal.contains("○ western tide gauge") and started_journal.contains("○ ferry dispatch"))

	var clue_names := [
		"Signal Crown Service Slate",
		"Western Tide Gauge",
		"Unfiled Ferry Dispatch"
	]
	for clue_name in clue_names:
		var clue := game.get_node(clue_name) as Area3D
		assert((clue.get_node("SignalEvidenceMarker") as Label3D).visible)
		var clue_result := str(game.call("interact_with", clue))
		assert(clue_result.contains("Recorded in the Chronicle"))
		assert(not (clue.get_node("SignalEvidenceMarker") as Label3D).visible, "Recorded traces should stop drawing attention.")
	var evidence_flags := [
		"gullwatch_signal_evidence_drum",
		"gullwatch_signal_evidence_tide",
		"gullwatch_signal_evidence_stub"
	]
	for evidence_flag in evidence_flags:
		assert(flags.has(evidence_flag), "A distinct trace should persist: " + evidence_flag)
	var repeat_result := str(game.call("interact_with", service_slate))
	assert(repeat_result.contains("already preserved"))
	assert(_count_prefix(flags, "gullwatch_signal_evidence_") == 3)

	assert(game.call("save_progress_silent") == true, "The active evidence should save to the configured recovery Chronicle.")
	var saved := ConfigFile.new()
	assert(saved.load(RECOVERY) == OK)
	var saved_flags: Array = saved.get_value("world", "world_flags", [])
	assert(saved_flags.has("gullwatch_signal_started") and saved_flags.has("gullwatch_signal_evidence_stub"))
	flags.clear()
	game.call("load_game", -2)
	flags = game.get("world_flags")
	assert(flags.has("gullwatch_signal_started"))
	assert(_count_prefix(flags, "gullwatch_signal_evidence_") == 3, "All evidence should survive save/load.")

	var choice_prompt := str(game.call("interact_with", register))
	assert(choice_prompt.contains("Three independent traces agree"))
	assert(bool(game.get("dialogue_choice_active")), "The consequential choice should use the existing choice UI.")
	var expansion := game.get_node("V40OpenWorldExpansion")
	var player := game.get("player") as CharacterBody3D
	var currency_before := int(expansion.get("currency"))
	var experience_before := int(player.get("experience"))
	game.call("_resolve_dialogue_choice", "gullwatch_signal_public")
	assert(flags.has("gullwatch_signal_resolved"))
	assert(flags.has("gullwatch_signal_public"))
	assert(flags.has("gullwatch_signal_reward_granted"))
	assert(int(expansion.get("currency")) == currency_before + 45, "Completion should grant its one-time coin reward.")
	assert(int(player.get("experience")) > experience_before, "Completion should grant its one-time experience reward.")
	var aftermath := str(game.call("interact_with", register))
	assert(aftermath.contains("corrected crossing in public ink"), "The station should report the public aftermath.")
	_assert_journal_outcome(game, "Complete — public crossing")

	var rewarded_currency := int(expansion.get("currency"))
	var rewarded_experience := int(player.get("experience"))
	game.call("begin_dialogue_choice", "QA retry of the completed signal choice", [
		{"id":"gullwatch_signal_public", "label":"Retry the already resolved choice."}
	])
	game.call("_resolve_dialogue_choice", "gullwatch_signal_public")
	assert(int(expansion.get("currency")) == rewarded_currency, "Calling the same resolver again must not grant coins.")
	assert(int(player.get("experience")) == rewarded_experience, "Calling the same resolver again must not grant experience.")

	assert(game.call("save_progress_silent") == true, "The completed public outcome should save.")
	var completed_save := ConfigFile.new()
	assert(completed_save.load(RECOVERY) == OK)
	var completed_flags: Array = completed_save.get_value("world", "world_flags", [])
	assert(completed_flags.has("gullwatch_signal_resolved"))
	assert(completed_flags.has("gullwatch_signal_public"))
	assert(completed_flags.has("gullwatch_signal_reward_granted"))
	flags.clear()
	game.call("load_game", -2)
	flags = game.get("world_flags")
	assert(flags.has("gullwatch_signal_public") and flags.has("gullwatch_signal_reward_granted"))
	assert(int(expansion.get("currency")) == rewarded_currency)
	assert(int(player.get("experience")) == rewarded_experience)
	var loaded_aftermath := str(game.call("interact_with", register))
	assert(loaded_aftermath.contains("corrected crossing in public ink"))
	_assert_journal_outcome(game, "Complete — public crossing")

	game.set("loot_spawned", true)
	game.set("loot_position", Vector3(12.0, 0.15, 34.0))
	game.set("loot_type", "mana_vial")
	game.call("_restore_world_pickups")
	assert(game.get_node_or_null("Hollowborn_Loot") != null, "The previous journey should have its spawned reward before reset.")
	game.call("start_new_journey")
	flags = game.get("world_flags")
	assert(not flags.has("gullwatch_signal_started"))
	assert(not flags.has("gullwatch_signal_evidence_drum"))
	assert(not flags.has("gullwatch_signal_resolved"))
	assert(not flags.has("gullwatch_signal_reward_granted"))
	assert(not bool(game.get("loot_spawned")), "New Journey must not respawn the prior journey's reward.")
	assert(game.get("loot_position") == Vector3.ZERO and str(game.get("loot_type")) == "health_potion", "New Journey should restore the canonical empty-loot state.")
	assert(game.get_node_or_null("Hollowborn_Loot") == null, "New Journey should remove the previous journey's spawned reward pickup.")
	await process_frame
	game.set("opening_cinematic_running", false)

	flags.clear()
	flags.append("gullwatch_signal_evidence_drum")
	assert(bool(game.call("_repair_gullwatch_signal_save")), "Legacy evidence should recover the missing started marker.")
	assert(flags.has("gullwatch_signal_started"))
	assert(int(game.call("_gullwatch_signal_evidence_count")) == 1)
	flags.clear()
	flags.append("gullwatch_signal_started")
	for invalid_index in range(3):
		flags.append("gullwatch_signal_evidence_unknown_%d" % invalid_index)
	var invalid_progress := str(game.call("interact_with", register))
	assert(invalid_progress.contains("Recorded: 0/3"), "Unknown legacy flags must not satisfy the three distinct trace requirement.")
	assert(not bool(game.get("dialogue_choice_active")))
	flags.clear()
	game.call("_refresh_gullwatch_signal_markers")

	var second_objective := str(game.get("objective"))
	var second_start := str(game.call("interact_with", register))
	assert(second_start.contains("Compare the service slate"))
	assert(str(game.get("objective")) == second_objective)
	for clue_name in clue_names:
		game.call("interact_with", game.get_node(clue_name))
	assert(_count_prefix(flags, "gullwatch_signal_evidence_") == 3)
	var second_choice := str(game.call("interact_with", register))
	assert(second_choice.contains("Three independent traces agree"))
	currency_before = int(expansion.get("currency"))
	experience_before = int(player.get("experience"))
	game.call("_resolve_dialogue_choice", "gullwatch_signal_sheltered")
	assert(flags.has("gullwatch_signal_sheltered"))
	assert(int(expansion.get("currency")) == currency_before + 45)
	assert(int(player.get("experience")) > experience_before)
	var sheltered_aftermath := str(game.call("interact_with", register))
	assert(sheltered_aftermath.contains("sealed with the ferry guild"))
	_assert_journal_outcome(game, "Complete — crossing held in trust")

	var second_reward_currency := int(expansion.get("currency"))
	var second_reward_experience := int(player.get("experience"))
	game.call("begin_dialogue_choice", "QA retry of the sheltered signal choice", [
		{"id":"gullwatch_signal_sheltered", "label":"Retry the already resolved choice."}
	])
	game.call("_resolve_dialogue_choice", "gullwatch_signal_sheltered")
	assert(int(expansion.get("currency")) == second_reward_currency)
	assert(int(player.get("experience")) == second_reward_experience)

	print("GULLWATCH_SIGNAL_STORY_V153_PASS: station start, three persistent evidence beats, public and sheltered choices, register/Journal aftermath, once-only coins and XP, completed-outcome save/load, and New Journey reset")
	game.queue_free()
	await process_frame
	var recovery_path := ProjectSettings.globalize_path(RECOVERY)
	if FileAccess.file_exists(recovery_path):
		DirAccess.remove_absolute(recovery_path)
	quit(0)


func _count_prefix(flags: Array, prefix: String) -> int:
	var count := 0
	for flag in flags:
		if str(flag).begins_with(prefix):
			count += 1
	return count


func _assert_journal_outcome(game: Node, expected_status: String) -> void:
	game.set("inventory_page", "JOURNAL")
	var journal := str(game.call("_inventory_page_text"))
	assert(journal.contains("Gullwatch's Last Signal — " + expected_status), "The Journal should show: " + expected_status)
	if expected_status == "Complete — public crossing":
		assert(journal.contains("Rook corrected the public tally; passenger names remain blank."))
	elif expected_status == "Complete — crossing held in trust":
		assert(journal.contains("Ferry guild holds the duplicate; route and passengers remain private."))
