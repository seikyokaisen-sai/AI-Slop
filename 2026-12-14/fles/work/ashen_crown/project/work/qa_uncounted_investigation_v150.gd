extends SceneTree

const SAVE_PATH := "user://uncounted_v150_manual.cfg"
const RECOVERY_PATH := "user://uncounted_v150_recovery.cfg"
const LEGACY_PATH := "user://uncounted_v150_legacy.cfg"

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("UNCOUNTED QA: " + message)


func _spawn_world() -> Node:
	var packed := load("res://scenes/main.tscn") as PackedScene
	_check(packed != null, "main scene loads")
	if packed == null:
		return null
	var world := packed.instantiate()
	root.add_child(world)
	current_scene = world
	await process_frame
	await process_frame
	world.set("save_path", SAVE_PATH)
	world.set("recovery_save_path", RECOVERY_PATH)
	world.set("active_save_slot", 0)
	world.set("autosave_suspended", false)
	return world


func _make_legacy_save(world: Node, quest_state: int, evidence_count: int, flags: PackedStringArray) -> void:
	var config := ConfigFile.new()
	config.set_value("meta", "save_version", 19)
	config.set_value("world", "side_quest_state", quest_state)
	config.set_value("world", "memory_fragments", evidence_count)
	config.set_value("world", "world_flags", flags)
	config.set_value("progress", "quest_stage", int(world.get("quest_stage")))
	config.set_value("progress", "objective", str(world.get("objective")))
	_check(config.save(LEGACY_PATH) == OK, "legacy-format fixture saves")


func _collect_three_accounts(world: Node) -> void:
	var before_memorial := int(world.get("memory_fragments"))
	world.call("interact_with", world.get_node("Ashen Memorial"))
	var after_memorial := int(world.get("memory_fragments"))
	world.call("interact_with", world.get_node("Ashen Memorial"))
	var evidence_flags: Array = world.get("world_flags")
	_check(after_memorial == maxi(before_memorial, 1) and int(world.get("memory_fragments")) == after_memorial and evidence_flags.count("uncounted_evidence_memorial") == 1, "re-reading memorial evidence is idempotent")
	world.call("interact_with", world.get_node("Mourner's Grave"))
	_check(int(world.get("memory_fragments")) == 2, "nameless grave adds a distinct account")
	world.call("interact_with", world.get_node("Broken Cart"))
	_check(int(world.get("memory_fragments")) == 3, "broken cart adds the third distinct account")


func _resolve_outcome(world: Node, choice_id: String) -> void:
	var reply: String = world.call("advance_quest", "Elowen")
	_check(bool(world.get("dialogue_choice_active")), "Elowen presents the choice after the evidence is compared")
	_check(reply.contains("decide"), "Elowen dialogue frames a player decision")
	world.call("_resolve_dialogue_choice", choice_id)


func _cleanup() -> void:
	for path in [SAVE_PATH, RECOVERY_PATH, LEGACY_PATH]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _run() -> void:
	_cleanup()
	var world := await _spawn_world()
	if world == null:
		quit(1)
		return
	var player := world.get("player") as Node
	_check(is_instance_valid(player), "player is active")
	var main_objective := str(world.get("objective"))
	_check(int(world.get("side_quest_state")) == 0 and int(world.get("memory_fragments")) == 0, "fresh journey starts with no Uncounted progress")

	var board := world.get_node("Village Noticeboard")
	var notice: String = world.call("interact_with", board)
	_check(notice.contains("memorial") and notice.contains("nameless grave") and notice.contains("broken cart"), "notice describes three distinct local investigations")
	_check(int(world.get("side_quest_state")) == 1, "notice starts the side story")
	_check(str(world.get("objective")) == main_objective, "starting side story leaves the main objective unchanged")

	world.call("interact_with", world.get_node("Ashen Memorial"))
	_check(int(world.get("memory_fragments")) == 1, "fresh in-progress evidence persists through the existing counter")
	_check(str(world.get("objective")) == main_objective, "evidence gathering leaves the main objective unchanged")
	_check(bool(world.call("save_progress_silent")), "in-progress recovery save succeeds")
	var saved_in_progress := ConfigFile.new()
	_check(saved_in_progress.load(RECOVERY_PATH) == OK, "in-progress recovery save is readable")
	_check(int(saved_in_progress.get_value("world", "side_quest_state", 0)) == 1, "in-progress save retains the existing quest-state key")
	_check(int(saved_in_progress.get_value("world", "memory_fragments", 0)) == 1, "in-progress save retains the existing evidence-count key")
	world.set("side_quest_state", 0)
	world.set("memory_fragments", 0)
	world.set("world_flags", [])
	world.set("save_path", RECOVERY_PATH)
	world.call("load_game")
	await process_frame
	_check(int(world.get("side_quest_state")) == 1 and int(world.get("memory_fragments")) == 1, "in-progress save restores quest state and evidence")
	_check((world.get("world_flags") as Array).has("uncounted_evidence_memorial"), "in-progress save restores the evidence identity")
	_check(str(world.get("objective")) == main_objective, "loading side-story progress preserves the main objective")

	_make_legacy_save(world, 1, 2, PackedStringArray())
	world.set("save_path", LEGACY_PATH)
	world.call("load_game")
	await process_frame
	_check(int(world.get("side_quest_state")) == 1 and int(world.get("memory_fragments")) == 2, "legacy active save retains its partial count")
	_check(str(world.get("objective")) == main_objective, "legacy load preserves the main objective")
	_collect_three_accounts(world)
	_check(int(world.get("memory_fragments")) == 3, "legacy partial progress can finish through distinct evidence interactions")
	var codex_entries: Array = world.get("codex_entries")
	_check(codex_entries.any(func(entry: String) -> bool: return entry.contains("does not identify") or entry.contains("no name")), "evidence record preserves name ambiguity")

	var expansion := world.get_node_or_null("V40OpenWorldExpansion")
	var coins_before := int(expansion.get("currency")) if expansion != null else -1
	_resolve_outcome(world, "uncounted_public_record")
	_check(int(world.get("side_quest_state")) == 2, "public record outcome completes the quest")
	var outcome_flags: Array = world.get("world_flags")
	_check(outcome_flags.has("uncounted_public_record") and outcome_flags.has("uncounted_reward_granted"), "public outcome and one-time reward are recorded")
	_check(str(world.get("objective")) == main_objective, "public outcome leaves the main objective unchanged")
	var coins_after := int(expansion.get("currency")) if expansion != null else -1
	var defense_after := int(player.get("armor_defense"))
	var history: Array = world.get("quest_history")
	var uncounted_events := 0
	for entry in history:
		if str(entry).contains("The Uncounted: Kael chose a public correction"):
			uncounted_events += 1
	_check(uncounted_events == 1, "public resolution is recorded once in the Chronicle")
	var public_board: String = world.call("interact_with", world.get_node("Village Noticeboard"))
	var public_memorial: String = world.call("interact_with", world.get_node("Ashen Memorial"))
	_check(public_board.contains("THEY WERE PEOPLE") and public_memorial.contains("No uncertain name"), "public choice changes local interactions without claiming a name")
	world.call("begin_dialogue_choice", "repeat", [{"id":"uncounted_public_record", "label":"Repeat"}])
	world.call("_resolve_dialogue_choice", "uncounted_public_record")
	_check((world.get("world_flags") as Array).count("uncounted_reward_granted") == 1, "repeated resolution cannot award twice")
	_check(int(player.get("armor_defense")) == defense_after, "repeated resolution cannot add the ward twice")
	if coins_before >= 0:
		_check(coins_after == coins_before + 25 and int(expansion.get("currency")) == coins_after, "coin reward is granted exactly once")

	_check(bool(world.call("save_progress_silent")), "completed recovery save succeeds")
	world.set("side_quest_state", 1)
	world.set("world_flags", [])
	world.set("save_path", RECOVERY_PATH)
	world.call("load_game")
	await process_frame
	_check(int(world.get("side_quest_state")) == 2, "completed save restores completion")
	_check((world.get("world_flags") as Array).has("uncounted_public_record"), "completed save restores the selected outcome")
	_check(str(world.get("objective")) == main_objective, "completed save keeps the main objective independent")

	_make_legacy_save(world, 2, 3, PackedStringArray(["elowen_blessing"]))
	world.set("save_path", LEGACY_PATH)
	world.call("load_game")
	await process_frame
	var legacy_reward_before := int(expansion.get("currency")) if expansion != null else -1
	_check(int(world.get("side_quest_state")) == 2, "legacy completed save remains complete")
	world.call("advance_quest", "Elowen")
	_check(not bool(world.get("dialogue_choice_active")), "legacy completed save does not reopen the choice")
	if expansion != null:
		_check(int(expansion.get("currency")) == legacy_reward_before, "legacy completed save does not pay the old reward again")
	_check(str(world.get("objective")) == main_objective, "legacy completion remains independent of the main objective")

	world.queue_free()
	await process_frame
	world = await _spawn_world()
	if world == null:
		_cleanup()
		quit(1)
		return
	main_objective = str(world.get("objective"))
	world.call("interact_with", world.get_node("Village Noticeboard"))
	_collect_three_accounts(world)
	_resolve_outcome(world, "uncounted_private_record")
	var private_flags: Array = world.get("world_flags")
	_check(int(world.get("side_quest_state")) == 2, "private account outcome completes the quest")
	_check(private_flags.has("uncounted_private_record") and not private_flags.has("uncounted_public_record"), "private outcome remains distinct from public outcome")
	_check(str(world.get("objective")) == main_objective, "private outcome leaves the main objective unchanged")
	var board_after_choice: String = world.call("interact_with", world.get_node("Village Noticeboard"))
	_check(board_after_choice.contains("Elowen's care") and not board_after_choice.contains("publicly"), "private outcome is visible in the local noticeboard interaction")
	world.queue_free()
	await process_frame
	_cleanup()
	if failures.is_empty():
		print("UNCOUNTED_INVESTIGATION_V150_PASS fresh=in_progress=completed=legacy both_outcomes=idempotent objective_independent")
		quit(0)
	else:
		push_error("UNCOUNTED_INVESTIGATION_V150_FAIL count=%d" % failures.size())
		quit(1)
