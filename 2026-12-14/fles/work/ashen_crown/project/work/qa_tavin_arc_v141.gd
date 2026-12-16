extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	assert(packed != null, "main scene should load")
	var world := packed.instantiate()
	root.add_child(world)
	current_scene = world
	await process_frame
	var qa_save := "user://ashen_crown_tavin_v141_probe.cfg"
	world.set("recovery_save_path", qa_save)
	world.set("quest_stage", 4)
	world.set("world_flags", [])
	var flags: Array = world.get("world_flags")
	var line := str(world.call("advance_quest", "Mira"))
	assert(flags.has("tavin_arc_started"), "Mira should start the optional story after Chapter I")
	assert(line.contains("Ask Bram"), "Mira should direct the first investigation")
	world.call("advance_quest", "Bram")
	assert(flags.has("tavin_bram_repair"), "Bram should verify the case was repaired from inside")
	world.call("advance_quest", "Nessa")
	assert(flags.has("tavin_nessa_bell"), "Nessa should report the second tone")
	world.call("advance_quest", "Mira")
	assert(flags.has("tavin_valdris_resolved") and flags.has("tavin_left_by_choice"), "Valdris evidence should establish a deliberate departure without claiming he is safe")
	await process_frame
	assert(world.get_node_or_null("Porter Jory") != null, "Westreach route witness should appear after the first arc beat")
	line = str(world.call("advance_quest", "Porter Jory"))
	assert(flags.has("tavin_route_confirmed") and line.contains("not looking for a boy"), "Jory should reveal pursuit of the docket rather than Tavin")
	line = str(world.call("advance_quest", "Lysa"))
	assert(flags.has("tavin_watermark_read") and line.contains("folded through a Greyfen press"), "Lysa should identify the mixed archive marks")
	var tavin := world.get_node_or_null("Tavin") as Area3D
	assert(is_instance_valid(tavin), "Tavin should appear in Greyfen after the archive clue")
	var tavin_rig := tavin.get_node_or_null("CharacterModel") as Node3D
	assert(tavin_rig != null and tavin_rig.visible, "Tavin should use the visible authored story-character hierarchy")
	assert(tavin_rig.get_node_or_null("AuthoredStoryModel") != null, "Tavin should use the authored route-runner model")
	assert(tavin_rig.find_child("RigAnimationPlayer", true, false) is AnimationPlayer, "the route-runner should retain its shared animation controller")
	line = str(world.call("advance_quest", "Tavin"))
	assert(flags.has("tavin_arc_complete") and flags.has("tavin_route_docket_mixed"), "Tavin should complete this arc segment with the names kept with their owners")
	assert(line.contains("I did leave"), "Tavin should affirm his voluntary departure")
	line = str(world.call("advance_quest", "Mira"))
	assert(flags.has("tavin_mira_reported") and line.contains("left by choice"), "Mira's follow-up should acknowledge his agency")
	var config := ConfigFile.new()
	assert(config.load(qa_save) == OK, "the story progress should save")
	var saved_flags: Array = config.get_value("world", "world_flags", [])
	assert(saved_flags.has("tavin_arc_complete") and saved_flags.has("tavin_mira_reported"), "Continue should retain the resolved story state")
	world.queue_free()
	await process_frame
	var reloaded := packed.instantiate()
	root.add_child(reloaded)
	current_scene = reloaded
	await process_frame
	reloaded.set("recovery_save_path", qa_save)
	reloaded.call("load_recovery")
	await process_frame
	var reloaded_flags: Array = reloaded.get("world_flags")
	assert(reloaded_flags.has("tavin_arc_complete") and reloaded_flags.has("tavin_mira_reported"), "a second game instance should restore both story outcomes")
	var restored_tavin := reloaded.get_node_or_null("Tavin") as Area3D
	assert(is_instance_valid(restored_tavin), "Continue should reconstruct the earned Tavin meeting")
	var restored_rig := restored_tavin.get_node_or_null("CharacterModel") as Node3D
	assert(restored_rig != null and restored_rig.visible and restored_rig.get_node_or_null("AuthoredStoryModel") != null, "Continue should restore Tavin's authored model hierarchy")
	reloaded.queue_free()
	await process_frame
	var crown_world := packed.instantiate()
	root.add_child(crown_world)
	current_scene = crown_world
	await process_frame
	crown_world.set("recovery_save_path", qa_save)
	crown_world.set("quest_stage", 4)
	crown_world.set("crownscar_unlocked", false)
	crown_world.set("world_flags", ["tavin_arc_complete", "tavin_watermark_read"])
	var expansion := crown_world.get_node("V40OpenWorldExpansion")
	line = str(expansion.call("handle_npc_interaction", "Tavin"))
	assert(not line.contains("A Room with Two Keys") and not (crown_world.get("world_flags") as Array).has("tavin_warm_started"), "Crownscar story must stay gated before the causeway opens")
	crown_world.set("crownscar_unlocked", true)
	(crown_world.get("world_flags") as Array).append("crownscar_unlocked")
	await process_frame
	var crown_tavin := crown_world.get_node_or_null("Tavin") as Area3D
	assert(is_instance_valid(crown_tavin) and crown_tavin.position.distance_to(Vector3(462.0, crown_tavin.position.y, -34.0)) < 1.0, "Tavin should relocate to the Crownscar Warm Room after the gate opens")
	line = str(expansion.call("handle_npc_interaction", "Tavin"))
	assert(line.contains("I brought the method, not the names") and (crown_world.get("world_flags") as Array).has("tavin_warm_started"), "the Warm Room chapter should begin without publishing names")
	var crown_flags: Array = crown_world.get("world_flags")
	crown_flags.append_array(["warm_clue_hearth", "warm_clue_window", "warm_clue_door"])
	for witness in ["Marden Vale", "Aster Vey", "Brother Halden"]:
		var witness_line := str(expansion.call("handle_npc_interaction", witness))
		assert(not witness_line.is_empty(), "each Warm Room witness should have a distinct playable account")
	line = str(expansion.call("handle_npc_interaction", "Tavin"))
	assert(line.contains("Three details, three accounts") and bool(crown_world.get("dialogue_choice_active")), "the difficult record-custody choice should open after evidence and testimony")
	var choice_layer := crown_world.get("dialogue_choice_layer") as CanvasLayer
	var choice_buttons := choice_layer.get_node("ChoiceShade/ChoicePanel/ChoiceStack/ChoiceScroll/ChoiceButtons") as VBoxContainer
	assert(choice_buttons.get_child_count() == 3, "the scene should offer three distinct record-custody risks")	
	(choice_buttons.get_child(1) as Button).pressed.emit()
	await process_frame
	await process_frame
	assert(crown_flags.has("tavin_warm_resolved") and crown_flags.has("tavin_warm_key_rota"), "selected choice should write a unique persistent outcome")
	assert(crown_flags.has("warm_room_resolved") and crown_flags.has("achievement_marden_heard"), "the new branch should preserve the existing Warm Room completion and achievement")
	assert((crown_world.get("player") as Node).call("get_available_classes").has("Rune Knight"), "the Warm Room's established discipline unlock should remain available")
	assert(crown_world.get("codex_entries").any(func(entry): return str(entry).begins_with("TAVIN — THE WARM ROOM'S SHARED KEY")), "the chosen consequence should enter the codex")
	var crown_config := ConfigFile.new()
	assert(crown_config.load(qa_save) == OK, "the Crownscar choice should save")
	var crown_saved_flags: Array = crown_config.get_value("world", "world_flags", [])
	assert(crown_saved_flags.has("tavin_warm_key_rota") and crown_saved_flags.has("warm_room_resolved"), "the chosen custody policy and Warm Room completion should be written to disk")	
	crown_world.queue_free()
	await process_frame
	var crown_reload := packed.instantiate()
	root.add_child(crown_reload)
	current_scene = crown_reload
	await process_frame
	crown_reload.set("recovery_save_path", qa_save)
	crown_reload.call("load_recovery")
	await process_frame
	var restored_flags: Array = crown_reload.get("world_flags")
	assert(restored_flags.has("tavin_warm_key_rota") and restored_flags.has("tavin_warm_resolved"), "Continue should restore the selected Warm Room outcome")
	var restored_expansion := crown_reload.get_node("V40OpenWorldExpansion")
	assert(str(restored_expansion.call("handle_npc_interaction", "Marden Vale")).contains("key rota"), "Marden's reaction should reflect the saved outcome")	
	crown_reload.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(qa_save))
	print("TAVIN_V141_PASS: Valdris/Westreach/Greyfen arc and gated Crownscar Warm Room, three risk choices, Chronicle/disk save, Continue and Marden aftercare")
	quit(0)
