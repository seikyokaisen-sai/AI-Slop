extends SceneTree

const MAIN_SCENE := preload("res://scenes/main.tscn")
const MANUAL_PATHS := ["user://qa_tomas_public_v143.cfg", "user://qa_tomas_private_v143.cfg", "user://qa_tomas_main_only_v143.cfg"]
const RECOVERY_PATHS := ["user://qa_tomas_public_recovery_v143.cfg", "user://qa_tomas_private_recovery_v143.cfg", "user://qa_tomas_main_only_recovery_v143.cfg"]

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("TOMAS CALLER QA: " + message)

func _remove_file(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _scene_for_outcome(outcome: String, index: int) -> Node:
	var world := MAIN_SCENE.instantiate()
	root.add_child(world)
	current_scene = world
	for _frame in range(2):
		await process_frame
	world.set("save_path", MANUAL_PATHS[index])
	world.set("recovery_save_path", RECOVERY_PATHS[index])
	world.set("active_save_slot", 0)
	world.set("autosave_suspended", false)
	world.set("quest_stage", 2)
	return world

func _play_outcome(outcome: String, index: int) -> void:
	_remove_file(MANUAL_PATHS[index])
	_remove_file(RECOVERY_PATHS[index])
	var world: Node = await _scene_for_outcome(outcome, index)
	var player := world.get("player") as Node
	_expect(is_instance_valid(player), outcome + ": player is active")
	if not is_instance_valid(player):
		world.queue_free()
		await process_frame
		return

	var main_objective_before: String = str(world.get("objective"))
	var start_line: String = world.call("advance_quest", "Tomas")
	_expect(world.get("world_flags").has("tomas_memory_started"), outcome + ": Tomas begins the optional mill story")
	_expect(start_line.contains("two notes") or start_line.contains("two-note"), outcome + ": the hook recalls the caller's sound")
	_expect(str(world.get("objective")) == main_objective_before, outcome + ": optional story start preserves the primary objective")
	var clue_names := ["Mill Shift Sliver", "Caller’s Clapper Shim", "Two-Note Cup"]
	for clue_name in clue_names:
		var clue := world.get_node_or_null(NodePath(clue_name)) as Area3D
		_expect(clue != null, outcome + ": authored trace exists: " + clue_name)
		if clue != null:
			var reply: String = world.call("interact_with", clue)
			_expect(reply.contains("Recorded in the Chronicle"), outcome + ": clue records once: " + clue_name)
			var duplicate: String = world.call("interact_with", clue)
			_expect(duplicate.contains("already in the Chronicle"), outcome + ": repeated clue is idempotent: " + clue_name)
	_expect(int(world.call("_tomas_memory_clue_count")) == 3, outcome + ": all three distinct evidence traces are recorded")
	_expect(str(world.get("objective")) == main_objective_before, outcome + ": optional evidence preserves the primary objective")
	var bram_first: String = world.call("advance_quest", "Bram")
	_expect(world.get("world_flags").has("tomas_bram_witness"), outcome + ": Bram adds his imperfect witness")
	_expect(bram_first.contains("I.V.") and bram_first.contains("millwright"), outcome + ": Bram complicates rather than proves the name")
	_expect(str(world.get("objective")) == main_objective_before, outcome + ": Bram's optional testimony preserves the primary objective")
	var return_line: String = world.call("advance_quest", "Tomas")
	_expect(bool(world.get("dialogue_choice_active")), outcome + ": the consequential choice opens after evidence and Bram")
	_expect(return_line.contains("two-note") or return_line.contains("wheel"), outcome + ": return beat is contextual")
	var choice_id := "tomas_caller_public" if outcome == "public" else "tomas_caller_private"
	var initial_rations := int((player.get("item_stacks") as Dictionary).get("waybread_ration", 0))
	world.call("_resolve_dialogue_choice", choice_id)
	var flags: Array = world.get("world_flags")
	_expect(flags.has("tomas_memory_resolved"), outcome + ": choice is marked resolved")
	_expect(flags.has("tomas_memory_public") == (outcome == "public"), outcome + ": public branch flag matches outcome")
	_expect(flags.has("tomas_memory_private") == (outcome == "private"), outcome + ": private branch flag matches outcome")
	var marker := world.get_node_or_null("Mill Caller Stone") as Area3D
	var inscription := marker.get_node_or_null("TomasMemoryInscription") as Label3D if marker != null else null
	_expect(inscription != null and inscription.visible, outcome + ": physical mill marker updates")
	_expect(inscription != null and inscription.text.contains("IVEN?") == (outcome == "public"), outcome + ": inscription preserves the selected public/private consequence")
	var marker_reply: String = world.call("interact_with", marker) if marker != null else ""
	_expect(marker_reply.contains("stone reads IVEN?") == (outcome == "public"), outcome + ": marker interaction describes the chosen aftermath")
	if outcome == "private":
		_expect(not marker_reply.to_lower().contains("chest") and marker_reply.contains("mill workers"), "private marker text names the evidence custodians without inventing an absent chest")
	else:
		_expect(marker_reply.contains("possible name") or marker_reply.contains("without claiming certainty"), "public aftermath keeps the proposed name uncertain")
	var recorded_codex: String = "\n".join(PackedStringArray(world.get("codex_entries")))
	if outcome == "private":
		_expect(recorded_codex.contains("mill workers") and not recorded_codex.to_lower().contains("mill chest"), "private Chronicle record names the evidence custodians without inventing an absent chest")
	else:
		_expect(recorded_codex.contains("explicitly uncertain") and recorded_codex.contains("IVEN?"), "public Chronicle record keeps the proposed name uncertain")
	var supplies_before := int((player.get("item_stacks") as Dictionary).get("waybread_ration", 0))
	_expect(supplies_before == initial_rations + 2, outcome + ": two fitting travel supplies are awarded exactly once")
	_expect(str(player.get("equipped_weapon_id")) == "worn_sword", outcome + ": story reward does not auto-equip gear")
	_expect(int(world.get("quest_stage")) == 2, outcome + ": optional quest does not alter or gate the main chapter stage")
	_expect(str(world.get("objective")) == main_objective_before, outcome + ": resolving the optional story preserves the primary objective")
	world.set("inventory_page", "JOURNAL")
	var journal_text: String = world.call("_inventory_page_text")
	_expect(journal_text.contains("The Mill's Caller — Complete") or journal_text.contains("The Mill's Caller — Return"), outcome + ": optional story status appears in the Field Journal")
	var replay_line: String = world.call("advance_quest", "Tomas")
	_expect(replay_line.contains("question mark") == (outcome == "public"), outcome + ": Tomas remembers the chosen outcome")
	if outcome == "public":
		_expect(replay_line.contains("Maybe Iven") and not replay_line.contains("Iven is"), "public callback treats Iven as a hypothesis, not recovered fact")
	else:
		_expect(not replay_line.to_lower().contains("mill chest"), "private callback does not claim an unbuilt storage prop")
	_expect(int((player.get("item_stacks") as Dictionary).get("waybread_ration", 0)) == supplies_before, outcome + ": revisiting does not duplicate the reward")

	var manual_saved: bool = world.call("save_game")
	var recovery_saved: bool = world.call("save_progress_silent")
	_expect(manual_saved and recovery_saved, outcome + ": manual and recovery saves both succeed")
	world.call("load_game")
	await process_frame
	flags = world.get("world_flags")
	var outcome_flag := "tomas_memory_public" if outcome == "public" else "tomas_memory_private"
	_expect(flags.has("tomas_memory_resolved") and flags.has(outcome_flag), outcome + ": selected branch persists through manual load")
	_expect(str(world.get("objective")) == main_objective_before, outcome + ": manual reload preserves the main objective")
	world.set("inventory_page", "JOURNAL")
	journal_text = world.call("_inventory_page_text")
	_expect(journal_text.contains("The Mill's Caller — Complete"), outcome + ": completed side story remains visible after reload")
	_expect(inscription != null and inscription.visible and inscription.text.contains("IVEN?") == (outcome == "public"), outcome + ": physical inscription reconstructs after load")
	var restored_line: String = world.call("advance_quest", "Tomas")
	_expect(restored_line.contains("question mark") == (outcome == "public"), outcome + ": character aftermath reconstructs after load")
	var unchanged_stage := int(world.get("quest_stage"))
	world.set("quest_stage", 4)
	world.call("advance_quest", "Sir Aldric")
	_expect(world.get("world_flags").has("crown_witness_started"), outcome + ": main-story testimony opens independently of the side-story outcome")
	_expect(unchanged_stage == 2, outcome + ": loading the side-story choice did not change Chapter I stage")

	world.queue_free()
	await process_frame
	_remove_file(MANUAL_PATHS[index])
	_remove_file(RECOVERY_PATHS[index])

func _check_main_path_without_tomas() -> void:
	_remove_file(MANUAL_PATHS[2])
	_remove_file(RECOVERY_PATHS[2])
	var world := MAIN_SCENE.instantiate()
	root.add_child(world)
	current_scene = world
	await process_frame
	world.set("save_path", MANUAL_PATHS[2])
	world.set("recovery_save_path", RECOVERY_PATHS[2])
	world.set("active_save_slot", 0)
	world.set("autosave_suspended", false)
	world.set("quest_stage", 4)
	var reply: String = world.call("advance_quest", "Sir Aldric")
	_expect(not world.get("world_flags").has("tomas_memory_started"), "fresh main-route control has no Tomas side-story flags")
	_expect(world.get("world_flags").has("crown_witness_started"), "Aldric's main route advances without accepting Tomas's optional quest")
	_expect(reply.contains("carried the order"), "main-route control receives the core testimony independently")
	world.queue_free()
	await process_frame
	_remove_file(MANUAL_PATHS[2])
	_remove_file(RECOVERY_PATHS[2])

func _run() -> void:
	await _play_outcome("public", 0)
	await _play_outcome("private", 1)
	await _check_main_path_without_tomas()
	if failures.is_empty():
		print("TOMAS_CALLER_STORY_V143_PASS public/private choice, evidence and Bram witness, physical aftermath, reward, idempotence, manual/recovery reload, main-story independence")
		quit(0)
	else:
		quit(1)
