extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("TAVIN_NAME_IN_HAND_V158_FAIL: " + message)
	quit(1)
	return false

func _spawn_world(packed: PackedScene, save_path: String) -> Node:
	var world := packed.instantiate()
	root.add_child(world)
	current_scene = world
	world.set("recovery_save_path", save_path)
	return world

func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if not _expect(packed != null, "main scene should load"): return
	var save_paths := [
		"user://ashen_crown_tavin_name_hand_v158_gate.cfg",
		"user://ashen_crown_tavin_name_hand_v158_family.cfg",
		"user://ashen_crown_tavin_name_hand_v158_harbor.cfg",
		"user://ashen_crown_tavin_name_hand_v158_routes.cfg"
	]
	var gate_world := _spawn_world(packed, save_paths[0])
	await process_frame
	gate_world.set("quest_stage", 4)
	gate_world.set("world_flags", ["tavin_arc_complete", "tavin_watermark_read", "tavin_ferry_resolved"])
	gate_world.set("crownscar_unlocked", false)
	var gate_expansion := gate_world.get_node("V40OpenWorldExpansion")
	gate_expansion.call("_resolve_tavin_name_hand_choice", "tavin_name_hand_family")
	if not _expect(not (gate_world.get("world_flags") as Array).has("tavin_name_hand_resolved"), "the resolver must reject a choice before the finale is unlocked"): return
	gate_expansion.call("handle_npc_interaction", "Tavin")
	if not _expect(not (gate_world.get("world_flags") as Array).has("tavin_name_hand_started"), "the finale must not start before the Warm Room chapter resolves"): return
	gate_world.set("world_flags", ["tavin_arc_complete", "tavin_watermark_read", "tavin_ferry_resolved", "tavin_warm_resolved"])
	gate_expansion.call("handle_npc_interaction", "Tavin")
	if not _expect(not (gate_world.get("world_flags") as Array).has("tavin_name_hand_started"), "the finale must remain behind the Crownscar gate even after the Warm Room"): return
	gate_world.set("crownscar_unlocked", true)
	gate_world.set("world_flags", ["crownscar_unlocked", "tavin_arc_complete", "tavin_watermark_read", "tavin_warm_resolved"])
	var objective_before := str(gate_world.get("objective"))
	var line := str(gate_expansion.call("handle_npc_interaction", "Tavin"))
	var gate_flags: Array = gate_world.get("world_flags")
	if not _expect(gate_flags.has("tavin_name_hand_started") and line.contains("Evidence: 2/3"), "the gated finale should start but require the Greyfen, ferry and Warm Room accounts"): return
	if not _expect(not bool(gate_world.get("dialogue_choice_active")), "the custody decision must stay closed until all three accounts are present"): return
	gate_world.call("_set_inventory_page", "JOURNAL")
	var gate_journal := str((gate_world.get("inventory_details") as Label).text)
	if not _expect(gate_journal.contains("The Name in His Hand") and gate_journal.contains("Compare the Greyfen docket"), "the Field Journal should explain the finale evidence gate"): return
	gate_flags.append("tavin_ferry_resolved")
	gate_world.call("advance_quest", "Tavin")
	var gate_buttons := (gate_world.get("dialogue_choice_layer") as CanvasLayer).get_node("ChoiceShade/ChoicePanel/ChoiceStack/ChoiceScroll/ChoiceButtons") as VBoxContainer
	if not _expect(bool(gate_world.get("dialogue_choice_active")) and gate_buttons.get_child_count() == 3, "the final account should offer the three documented custody outcomes"): return
	var harbor_label := (gate_buttons.get_child(1) as Button).text
	if not _expect(harbor_label.contains("in person") and harbor_label.contains("Refusal keeps it private"), "the harbor option must make individual consent and refusal explicit"): return
	var keeper_line := str(gate_expansion.call("handle_npc_interaction", "Archive Keeper Linnet"))
	if not _expect(keeper_line.contains("explicit no") and not keeper_line.contains("name roster"), "the archive keeper must preserve refusal without inventing a name roster"): return
	if not _expect(str(gate_world.get("objective")) == objective_before, "the optional finale must not replace the main objective"): return
	gate_world.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_paths[0]))

	var outcome_flags := [
		"tavin_name_hand_family",
		"tavin_name_hand_harbor",
		"tavin_name_hand_routes"
	]
	var expected_phrases := ["each family keeps its own names and copies", "Survivors may appear in person and choose", "each family holding its own page"]
	var privacy_phrases := ["without identifying survivors", "An explicit refusal keeps the name private", "Names remain private unless their own survivor chooses otherwise"]
	for index in range(outcome_flags.size()):
		var save_path: String = str(save_paths[index + 1])
		var world := _spawn_world(packed, save_path)
		await process_frame
		world.set("quest_stage", 4)
		world.set("crownscar_unlocked", true)
		world.set("world_flags", ["crownscar_unlocked", "tavin_arc_complete", "tavin_watermark_read", "tavin_ferry_resolved", "tavin_warm_resolved"])
		var expansion := world.get_node("V40OpenWorldExpansion")
		var main_objective := str(world.get("objective"))
		expansion.call("handle_npc_interaction", "Tavin")
		var choice_layer := world.get("dialogue_choice_layer") as CanvasLayer
		var choice_buttons := choice_layer.get_node("ChoiceShade/ChoicePanel/ChoiceStack/ChoiceScroll/ChoiceButtons") as VBoxContainer
		if not _expect(choice_buttons.get_child_count() == 3, "each outcome should be selected from the real dialogue choice"): return
		(choice_buttons.get_child(index) as Button).pressed.emit()
		await process_frame
		await process_frame
		var flags: Array = world.get("world_flags")
		var expansion_currency := int(expansion.get("currency"))
		var player := world.get("player") as Node
		var experience := int(player.get("experience"))
		if not _expect(flags.has("tavin_name_hand_resolved") and flags.has(outcome_flags[index]), "the selected custody outcome should persist"): return
		if not _expect(flags.count("tavin_name_hand_resolved") == 1, "the finale should resolve only once"): return
		var chronicle := str(world.get("codex_entries")) + "\n" + str(world.get("quest_history"))
		if not _expect(chronicle.contains(expected_phrases[index]) and chronicle.contains(privacy_phrases[index]) and chronicle.contains("explicit refusals remain private"), "the Journal-visible account should state the outcome and privacy rule"): return
		world.call("_set_inventory_page", "JOURNAL")
		var journal_text := str((world.get("inventory_details") as Label).text)
		var expected_journal := ["Complete — families keep their own copies", "Complete — harbor method; survivors choose names in person", "Complete — method distributed along family-held routes"]
		if not _expect(journal_text.contains(expected_journal[index]) and journal_text.contains("Explicit refusal stays private"), "the Field Journal should restore the selected custody policy and consent rule"): return
		if not _expect(not chronicle.contains("Family 1") and not chronicle.contains("Survivor A"), "the chapter must not invent or publish survivor names"): return
		if not _expect(str(expansion.call("handle_npc_interaction", "Mira")).contains("I still want to ask") or str(expansion.call("handle_npc_interaction", "Mira")).contains("Rook"), "Mira should receive post-choice aftercare"): return
		expansion.call("handle_npc_interaction", "Tavin")
		expansion.call("handle_npc_interaction", "Magistrate Ysabet Rook")
		expansion.call("_resolve_tavin_name_hand_choice", outcome_flags[index])
		if not _expect(int(expansion.get("currency")) == expansion_currency and int(player.get("experience")) == experience, "repeating a resolved choice must not duplicate coin or experience rewards"): return
		if not _expect(flags.count(outcome_flags[index]) == 1, "repeated aftercare interactions must not duplicate the saved outcome"): return
		if not _expect(str(world.get("objective")) == main_objective, "resolving the optional chapter must leave the main objective unchanged"): return
		world.call("save_progress_silent")
		if index == 1:
			world.queue_free()
			await process_frame
			var reloaded := _spawn_world(packed, save_path)
			await process_frame
			reloaded.call("load_recovery")
			await process_frame
			var restored_flags: Array = reloaded.get("world_flags")
			var restored_expansion := reloaded.get_node("V40OpenWorldExpansion")
			if not _expect(restored_flags.has("tavin_name_hand_harbor") and restored_flags.has("tavin_name_hand_resolved"), "Continue should restore the selected harbor custody outcome"): return
			var restored_rook_line := str(restored_expansion.call("handle_npc_interaction", "Magistrate Ysabet Rook"))
			if not _expect(restored_rook_line.contains("Survivors choose in person"), "restored harbor aftercare should retain the consent-based outcome"): return
			reloaded.queue_free()
			await process_frame
		else:
			world.queue_free()
			await process_frame
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	print("TAVIN_NAME_IN_HAND_V158_PASS: gate checks, three evidence beats, all custody outcomes, private names, refusal, aftercare, idempotent rewards, main objective, and Continue")
	quit(0)
