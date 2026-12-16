extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("TAVIN_NO_PASSENGER_LIST_V157_FAIL: " + message)
	quit(1)
	return false

func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if not _expect(packed != null, "main scene should load"): return
	var world := packed.instantiate()
	root.add_child(world)
	current_scene = world
	await process_frame
	var qa_save := "user://ashen_crown_tavin_ferry_v157_probe.cfg"
	world.set("recovery_save_path", qa_save)
	world.set("quest_stage", 4)
	world.set("crownscar_unlocked", false)
	world.set("world_flags", [])
	var flags: Array = world.get("world_flags")
	var expansion := world.get_node("V40OpenWorldExpansion")
	var main_objective := str(world.get("objective"))
	expansion.call("handle_npc_interaction", "Captain Edrik")
	if not _expect(not flags.has("tavin_ferry_started"), "the ferry chapter must stay gated until Tavin's prior chapter is complete"): return
	expansion.call("_resolve_tavin_ferry_choice", "tavin_ferry_sealed")
	if not _expect(not flags.has("tavin_ferry_resolved"), "the outcome resolver must reject a choice before the evidence is ready"): return

	world.set("world_flags", ["tavin_arc_complete"])
	flags = world.get("world_flags")
	var line := str(world.call("advance_quest", "Captain Edrik"))
	if not _expect(flags.has("tavin_ferry_started") and line.contains("two families"), "Edrik should start the optional crossing inquiry without naming passengers"): return
	world.call("_set_inventory_page", "JOURNAL")
	var journal_text := str((world.get("inventory_details") as Label).text)
	if not _expect(journal_text.contains("Tavin — No Passenger List") and journal_text.contains("○ manifest"), "the Field Journal should list the optional investigation and its evidence"): return
	var manifest := world.get_node("Gullwatch Ferry Manifest") as Area3D
	var ferry_label := world.get_node("V40OpenWorldExpansion/GullwatchCityDistrict/TavinFerryOutcomeSign/OutcomeLabel") as Label3D
	if not _expect(is_instance_valid(ferry_label) and not ferry_label.visible, "the ferry outcome sign should remain hidden before a choice"): return
	line = str(world.call("interact_with", manifest))
	if not _expect(flags.has("tavin_ferry_manifest_read") and line.contains("passenger column"), "the existing harbor manifest should become physical evidence"): return
	var recorded_count := flags.size()
	world.call("interact_with", manifest)
	if not _expect(flags.size() == recorded_count, "re-reading the manifest must not duplicate evidence"): return
	line = str(world.call("advance_quest", "Ferryman Corin"))
	if not _expect(flags.has("tavin_ferry_heard_corin") and line.contains("families came aboard"), "Corin should confirm the crew's independent account"): return
	line = str(world.call("advance_quest", "Harbor Clerk Maraen"))
	if not _expect(flags.has("tavin_ferry_heard_maraen") and line.contains("passenger"), "Maraen should explain the altered record without identifying passengers"): return
	line = str(world.call("advance_quest", "Captain Edrik"))
	if not _expect(line.contains("Which risk") and bool(world.get("dialogue_choice_active")), "Edrik should offer the outcome only after all three evidence beats"): return

	var choice_layer := world.get("dialogue_choice_layer") as CanvasLayer
	var choice_buttons := choice_layer.get_node("ChoiceShade/ChoicePanel/ChoiceStack/ChoiceScroll/ChoiceButtons") as VBoxContainer
	if not _expect(choice_buttons.get_child_count() == 3, "the story should offer all three documented custody outcomes"): return
	(choice_buttons.get_child(0) as Button).pressed.emit()
	await process_frame
	await process_frame
	if not _expect(flags.has("tavin_ferry_resolved") and flags.has("tavin_ferry_sealed"), "the sealed duplicate choice should persist as its own outcome"): return
	if not _expect(ferry_label.visible and ferry_label.text == "SEALED MANIFEST", "the sealed outcome should appear on the ferry's harbor dressing"): return
	if not _expect(str(world.call("interact_with", manifest)).contains("sealed with Rook"), "the harbor board should reflect sealed-manifest aftermath"): return
	var sealed_codex_count := (world.get("codex_entries") as Array).size()
	expansion.call("_resolve_tavin_ferry_choice", "tavin_ferry_sealed")
	if not _expect((world.get("world_flags") as Array).count("tavin_ferry_resolved") == 1, "replaying a resolved choice must not create another resolution"): return
	if not _expect((world.get("codex_entries") as Array).size() == sealed_codex_count, "replaying a resolved choice must not duplicate its Chronicle entry"): return

	var evidence_flags := ["tavin_arc_complete", "tavin_ferry_started", "tavin_ferry_manifest_read", "tavin_ferry_heard_corin", "tavin_ferry_heard_maraen"]
	world.set("world_flags", evidence_flags.duplicate())
	expansion.call("_resolve_tavin_ferry_choice", "tavin_ferry_false_tally")
	await process_frame
	flags = world.get("world_flags")
	if not _expect(flags.has("tavin_ferry_false_tally"), "the false cargo tally outcome should persist"): return
	if not _expect(ferry_label.visible and ferry_label.text == "FALSE TALLY", "the false tally outcome should change harbor dressing"): return
	if not _expect(str(world.call("interact_with", manifest)).contains("license is under review"), "the false tally should visibly put the crew's license at risk"): return
	if not _expect(str(world.call("advance_quest", "Ferryman Corin")).contains("license is under review"), "Corin's follow-up should reflect the saved crew consequence"): return

	world.set("world_flags", evidence_flags.duplicate())
	expansion.call("_resolve_tavin_ferry_choice", "tavin_ferry_public_challenge")
	await process_frame
	flags = world.get("world_flags")
	if not _expect(flags.has("tavin_ferry_public_challenge"), "the public challenge outcome should persist"): return
	if not _expect(ferry_label.visible and ferry_label.text == "PUBLIC CHALLENGE", "the public challenge should change harbor dressing"): return
	if not _expect(not bool(expansion.get_node("GullwatchCityDistrict").call("set_tavin_ferry_outcome", "invalid_outcome")), "an invalid dressing outcome should fail explicitly"): return
	if not _expect(ferry_label.visible and ferry_label.text == "PUBLIC CHALLENGE", "an invalid dressing update should not erase a valid outcome"): return
	world.call("_set_inventory_page", "JOURNAL")
	journal_text = str((world.get("inventory_details") as Label).text)
	if not _expect(journal_text.contains("Complete — altered manifest challenged publicly") and journal_text.contains("Passenger column remains blank"), "the Field Journal should retain the outcome and privacy consequence"): return
	if not _expect(str(world.call("interact_with", manifest)).contains("draws scrutiny"), "the public challenge should visibly change the harbor record"): return
	if not _expect(str(world.call("advance_quest", "Harbor Clerk Maraen")).contains("draws scrutiny"), "Maraen's follow-up should reflect the public outcome"): return
	var ferry_chronicle := str(world.get("codex_entries"))
	if not _expect(ferry_chronicle.contains("without publishing passenger names") and ferry_chronicle.contains("Passenger names remain private"), "the Chronicle should document that passenger identities remain private"): return
	if not _expect(str(world.get("objective")) == main_objective, "the optional chapter must not replace the main objective"): return
	if not _expect(not flags.has("crownscar_unlocked") and not bool(world.get("crownscar_unlocked")), "the optional chapter must not bypass the Crownscar story gate"): return

	var config := ConfigFile.new()
	if not _expect(config.load(qa_save) == OK, "the chosen ferry outcome should save to the recovery checkpoint"): return
	var saved_flags: Array = config.get_value("world", "world_flags", [])
	if not _expect(saved_flags.has("tavin_ferry_public_challenge") and saved_flags.has("tavin_ferry_resolved"), "the public outcome should be stored for Continue"): return
	world.queue_free()
	await process_frame

	var reloaded := packed.instantiate()
	root.add_child(reloaded)
	current_scene = reloaded
	await process_frame
	reloaded.set("recovery_save_path", qa_save)
	reloaded.call("load_recovery")
	await process_frame
	var restored_flags: Array = reloaded.get("world_flags")
	if not _expect(restored_flags.has("tavin_ferry_public_challenge") and restored_flags.has("tavin_ferry_resolved"), "Continue should restore the selected harbor consequence"): return
	var restored_manifest := reloaded.get_node("Gullwatch Ferry Manifest") as Area3D
	if not _expect(str(reloaded.call("interact_with", restored_manifest)).contains("draws scrutiny"), "the manifest should reconstruct the saved harbor aftermath"): return
	var restored_ferry_label := reloaded.get_node("V40OpenWorldExpansion/GullwatchCityDistrict/TavinFerryOutcomeSign/OutcomeLabel") as Label3D
	if not _expect(restored_ferry_label.visible and restored_ferry_label.text == "PUBLIC CHALLENGE", "Continue should restore visible ferry dressing"): return
	reloaded.set("world_flags", [])
	await process_frame
	if not _expect(not restored_ferry_label.visible, "resetting the journey's story flags should clear the ferry aftermath"): return
	reloaded.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(qa_save))
	print("TAVIN_NO_PASSENGER_LIST_V157_PASS: optional gating, three independent evidence beats, all custody outcomes, privacy, idempotency, and Continue")
	quit(0)
