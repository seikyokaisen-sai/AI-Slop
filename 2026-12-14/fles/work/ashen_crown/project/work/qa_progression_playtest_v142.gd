extends SceneTree

const TestWorldScene := preload("res://scenes/main.tscn")
const RECOVERY_PATH := "user://qa_v142_progression_recovery.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := TestWorldScene.instantiate()
	root.add_child(world)
	current_scene = world
	for _frame in range(5):
		await process_frame
	world.set("recovery_save_path", RECOVERY_PATH)
	var player := world.get("player") as Node
	var flags: Array = world.get("world_flags")
	assert(int(world.get("quest_stage")) == 0, "A fresh world should begin at the village introduction.")
	assert(str(world.get("objective")) == "Speak with Mira at the village well.", "Fresh opening objective should direct the player to Mira.")
	assert((player.call("get_available_classes") as Array).size() == 1, "New Journey should begin with the Vanguard discipline.")
	print("PLAYTEST 1/6  Valdris opening: Mira objective, Vanguard baseline")

	var line := str(world.call("advance_quest", "Mira"))
	assert(int(world.get("quest_stage")) == 1 and str(world.get("objective")).contains("old mill"), "Mira should open the road investigation.")
	assert(bool(world.get("dialogue_choice_active")), "Mira's trust choice should pause gameplay and ask the player.")
	world.call("_resolve_dialogue_choice", "mira_trust")
	assert(flags.has("choice_mira_trust"), "The player's trust decision should persist in world flags.")
	assert(not line.is_empty(), "Mira's first scene should return dialogue.")
	var aldric_before := str(world.call("advance_quest", "Sir Aldric"))
	assert(aldric_before.contains("Finish what began at the mill"), "Aldric's regional chapter must stay gated before Chapter I completes.")
	assert(not flags.has("crown_witness_started"), "Aldric gate should not unlock regional progress early.")
	print("PLAYTEST 2/6  Mira choice and Aldric chapter gate")

	world.call("on_hostile_defeated", "Hollowborn", "material_00")
	assert(int(world.get("quest_stage")) == 2, "Defeating the story Hollowborn should reveal the mill objective.")
	assert(str(world.get("objective")).contains("memory seal"), "The next objective should point into the mill.")
	assert(world.get("defeated_enemies").has("Hollowborn"), "The Hollowborn defeat should be recorded for restore.")
	line = str(world.call("advance_quest", "Memory Seal"))
	assert(int(world.get("quest_stage")) == 3 and str(world.get("objective")).contains("Return to Mira"), "Inspecting the seal should reveal the purge and send Kael back to Mira.")
	assert(line.contains("thousand names burning away"), "The seal interaction should reveal the opening purge memory.")
	print("PLAYTEST 3/6  Hollowborn defeat, mill seal, truth choice")

	line = str(world.call("advance_quest", "Mira"))
	assert(int(world.get("quest_stage")) == 4, "Returning to Mira should complete Chapter I.")
	assert(line.contains("fed the Heartfire"), "Mira's response should confirm the central revelation.")
	assert(bool(world.get("dialogue_choice_active")), "Chapter completion should present the next truth-handling decision.")
	world.call("_resolve_dialogue_choice", "truth_exposed")
	assert(flags.has("choice_truth_exposed"), "The truth decision should be recorded after the return scene.")
	assert(int(world.call("_completed_testimony_count")) == 0, "Chapter completion should not falsely mark regional testimonies complete.")
	assert(not str(world.call("advance_quest", "Sir Aldric")).contains("Finish what began at the mill"), "Aldric's training chapter should now be reachable.")
	assert(flags.has("crown_witness_started"), "Aldric should start the regional witness chapter after the gate opens.")
	var unlocked := player.call("get_available_classes") as Array
	assert(unlocked.has("Spellweaver") and unlocked.has("Wayfarer"), "Starting Aldric's chapter should open its documented disciplines.")
	print("PLAYTEST 4/6  Return scene, truth choice, Chapter I completion and regional chapter unlock")

	assert(bool(world.call("save_progress_silent")), "Progression should write to a recovery checkpoint.")
	assert(str(world.get("save_path")) != RECOVERY_PATH, "Recovery save should remain separate from the manual Chronicle target.")
	var saved := ConfigFile.new()
	assert(saved.load(RECOVERY_PATH) == OK, "Progression checkpoint should be readable from disk.")
	assert(int(saved.get_value("progress", "quest_stage", -1)) == 4, "Checkpoint should preserve chapter progress.")
	var saved_flags: Array = saved.get_value("world", "world_flags", [])
	assert(saved_flags.has("choice_mira_trust") and saved_flags.has("choice_truth_exposed"), "Checkpoint should preserve all chosen story outcomes.")
	world.queue_free()
	await process_frame
	var restored := TestWorldScene.instantiate()
	root.add_child(restored)
	current_scene = restored
	for _frame in range(5):
		await process_frame
	restored.set("recovery_save_path", RECOVERY_PATH)
	restored.call("load_game", restored.get("RECOVERY_LOAD_SENTINEL"))
	await process_frame
	var restored_flags: Array = restored.get("world_flags")
	var restored_player := restored.get("player") as Node
	assert(int(restored.get("quest_stage")) == 4, "Recovery load should restore Chapter I completion.")
	assert(restored_flags.has("crown_witness_started"), "Recovery load should restore the unlocked regional chapter.")
	assert(restored_flags.has("choice_truth_exposed"), "Recovery load should retain the truth decision.")
	assert((restored_player.call("get_available_classes") as Array).has("Wayfarer"), "Recovery load should restore class unlocks earned in progression.")
	assert(str(restored.get("objective")).contains("Preserve four regional testimonies"), "Recovery load should show the next chapter objective.")
	print("PLAYTEST 5/6  Recovery reload restores chapter, decisions, class and objective")

	var recovery_preview: Dictionary = restored.call("get_recovery_preview")
	assert(bool(recovery_preview.get("loadable", false)), "The recovered checkpoint should remain loadable after restore.")
	assert(str(recovery_preview.get("objective", "")).contains("Preserve four regional testimonies"), "Save picker preview should describe the restored progression.")
	for path in [RECOVERY_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	world = null
	restored.queue_free()
	await process_frame
	print("PROGRESSION_PLAYTEST_V142_PASS: opening through Chapter I and separate recovery reload")
	quit(0)
