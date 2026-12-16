extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	assert(packed != null, "main scene should load")
	var world := packed.instantiate()
	root.add_child(world)
	await process_frame
	var qa_save := "user://ashen_crown_vaelor_v140_probe.cfg"
	world.set("save_path", qa_save)
	world.set("quest_stage", 4)
	world.set("world_flags", ["regional_testimony_shared_highcrown_starless_vault"])
	var player := world.get("player") as CharacterBody3D
	assert(is_instance_valid(player), "world should build player")
	player.global_position = Vector3(12.0, 1.0, -315.0)
	world.call("_ensure_vaelor_pre_final_encounter")
	var actor := world.get_node_or_null("Frostspine Vaelor") as Area3D
	assert(is_instance_valid(actor), "eligible player near High Crown should spawn Vaelor")
	assert(str(actor.get_meta("npc_name", "")) == "Prince Vaelor", "actor should use normal talk flow")
	assert(bool(actor.get_meta("pre_finale_encounter", false)), "actor should be non-hostile pre-finale encounter")
	assert(actor.get_node_or_null("CharacterModel/AuthoredBossModel") != null, "authored Vaelor model should be attached")
	var before_count: int = (world.get("quest_history") as Array).size()
	world.call("_ensure_vaelor_pre_final_encounter")
	assert(world.get_node_or_null("Frostspine Vaelor") == actor, "encounter should not duplicate")
	assert(world.get("quest_history").size() == before_count, "repeat scene ensure should not duplicate Chronicle event")
	var line := str(world.call("advance_quest", "Prince Vaelor"))
	assert(bool(world.get("dialogue_choice_active")), "first conversation should open the choice")
	assert(line.contains("I gave Aldric a reason"), "Vaelor's admission should preserve Aldric's authorship")
	world.call("_resolve_dialogue_choice", "vaelor_frostspine_readings")
	var flags: Array = world.get("world_flags")
	assert(flags.has("vaelor_frostspine_choice_made") and flags.has("vaelor_frostspine_readings"), "choice should persist its world-state flags")
	assert(world.get("codex_entries").any(func(entry): return str(entry).begins_with("THE WINTER READINGS")), "readings choice should add the codex entry")
	var config := ConfigFile.new()
	assert(config.load(qa_save) == OK, "choice resolution should write a save")
	var saved_flags: Array = config.get_value("world", "world_flags", [])
	assert(saved_flags.has("vaelor_frostspine_readings"), "save should contain selected outcome")
	var repeat_line := str(world.call("advance_quest", "Prince Vaelor"))
	assert(not bool(world.get("dialogue_choice_active")), "resolved encounter should not reopen a choice")
	assert(repeat_line.contains("They explain my fear"), "repeat talk should acknowledge selected outcome")
	world.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(qa_save))
	print("VAELOR_FROSTSPINE_V140_PASS: encounter gate, authored model, Chronicle idempotence, dialogue, persistent choice, and resolved repeat interaction")
	quit(0)
