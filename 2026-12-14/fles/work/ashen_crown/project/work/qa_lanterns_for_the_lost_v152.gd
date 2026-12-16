extends SceneTree

const TestWorldScene := preload("res://scenes/main.tscn")
const PUBLIC_RECOVERY_PATH := "user://qa_lanterns_public_v152.cfg"
const PRIVATE_RECOVERY_PATH := "user://qa_lanterns_private_v152.cfg"
const LEGACY_SAVE_PATH := "user://qa_lanterns_legacy_v152.cfg"
const LANTERN_NAMES := ["West Lantern", "Road Lantern", "Mill Lantern"]
const LANTERN_FLAGS := ["lit_west_lantern", "lit_road_lantern", "lit_mill_lantern"]

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("LANTERNS QA: " + message)


func _spawn_world(recovery_path: String) -> Node:
	var world := TestWorldScene.instantiate()
	root.add_child(world)
	current_scene = world
	for _frame in range(5):
		await process_frame
	world.set("recovery_save_path", recovery_path)
	world.set("autosave_suspended", false)
	return world


func _collect_all_evidence(world: Node, objective: String) -> void:
	for index in range(LANTERN_NAMES.size()):
		var response := str(world.call("interact_with", world.get_node(LANTERN_NAMES[index])))
		var flags: Array = world.get("world_flags")
		_check(flags.has(LANTERN_FLAGS[index]), "%s is recorded as visited evidence" % LANTERN_NAMES[index])
		_check(response.contains("Evidence considered") and (response.contains("cannot") or response.contains("deliberately") or response.contains("smudge")), "%s interaction presents an uncertain physical clue" % LANTERN_NAMES[index])
		_check(str(world.get("objective")) == objective, "%s does not change the main objective" % LANTERN_NAMES[index])


func _light_is_on(world: Node, index: int) -> bool:
	var lights: Array = world.get("lantern_lights")
	var flames: Array = world.get("lantern_flames")
	return index < lights.size() and index < flames.size() and float(lights[index].light_energy) > 0.0 and bool(flames[index].visible)


func _remove_test_saves() -> void:
	for path in [PUBLIC_RECOVERY_PATH, PRIVATE_RECOVERY_PATH, LEGACY_SAVE_PATH]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _exercise_outcome(choice_id: String, recovery_path: String) -> Node:
	var world := await _spawn_world(recovery_path)
	var objective := str(world.get("objective"))
	var player := world.get("player") as Node
	var expansion := world.get_node_or_null("V40OpenWorldExpansion")
	var coins_before := int(expansion.get("currency")) if expansion != null else -1

	world.call("advance_quest", "Nessa")
	_check(int(world.get("lantern_quest_state")) == 1, "Nessa starts the existing lantern quest state")
	_check(str(world.get("objective")) == objective, "starting the side quest preserves the main objective")
	_collect_all_evidence(world, objective)
	var evidence_history: Array = world.get("quest_history")
	var evidence_events := 0
	for entry in evidence_history:
		if str(entry).begins_with("Lanterns for the Lost evidence"):
			evidence_events += 1
	_check(evidence_events == 3, "the three lantern clues are recorded once each in the Chronicle")

	var repeats_before := str(world.call("interact_with", world.get_node("West Lantern")))
	_check(repeats_before.contains("burns steadily"), "revisiting a lit clue does not repeat its evidence interaction")
	world.call("advance_quest", "Nessa")
	_check(bool(world.get("dialogue_choice_active")), "Nessa presents a consequential choice after all three clues")
	_check(int(world.get("lantern_quest_state")) == 1, "the quest is not completed before the player chooses")
	_check(not (world.get("world_flags") as Array).has("lantern_reward_granted"), "the reward is withheld until the choice")
	world.call("_resolve_dialogue_choice", choice_id)

	var flags: Array = world.get("world_flags")
	_check(int(world.get("lantern_quest_state")) == 2, "the chosen interpretation completes the side quest")
	_check(flags.has("lantern_choice_made") and flags.has(choice_id), "the selected outcome is stored in existing save flags")
	_check(flags.has("lanterns_restored") and flags.has("lantern_reward_granted"), "legacy completion and one-time reward flags remain present")
	_check(str(world.get("objective")) == objective, "resolving the side story preserves the main objective")
	var outcome_events := 0
	for entry in world.get("quest_history"):
		if str(entry).contains("Lanterns for the Lost: Kael"):
			outcome_events += 1
	_check(outcome_events == 1, "the chosen consequence is recorded once in the Chronicle")
	if expansion != null:
		_check(int(expansion.get("currency")) == coins_before + 20, "the Bellkeeper's coin reward is granted exactly once")

	var lights: Array = world.get("lantern_lights")
	var flames: Array = world.get("lantern_flames")
	if choice_id == "lanterns_public_way":
		_check(_light_is_on(world, 0) and _light_is_on(world, 1) and _light_is_on(world, 2), "public outcome keeps all three lights visible")
	else:
		_check(_light_is_on(world, 0) and not _light_is_on(world, 1) and not _light_is_on(world, 2), "sheltered outcome keeps only the west light visible")
		var road_response := str(world.call("interact_with", world.get_node("Road Lantern")))
		_check(road_response.contains("keeps this wick banked"), "the sheltered road lamp cannot be relit by repeated interaction")

	var coins_after_choice := int(expansion.get("currency")) if expansion != null else -1
	world.call("begin_dialogue_choice", "Repeat the same outcome", [{"id":choice_id, "label":"Repeat"}])
	world.call("_resolve_dialogue_choice", choice_id)
	_check(int(world.get("lantern_quest_state")) == 2, "repeated choice resolution leaves completion unchanged")
	_check((world.get("world_flags") as Array).count("lantern_reward_granted") == 1, "repeated choice cannot duplicate the reward flag")
	if expansion != null:
		_check(int(expansion.get("currency")) == coins_after_choice, "repeated choice cannot grant coins twice")

	_check(bool(world.call("save_progress_silent")), "completed side-quest state saves to recovery")
	var saved := ConfigFile.new()
	_check(saved.load(recovery_path) == OK, "completed recovery save is readable")
	_check(int(saved.get_value("world", "lantern_quest_state", 0)) == 2, "recovery stores the existing quest-state key")
	var saved_flags: Array = saved.get_value("world", "world_flags", [])
	_check(saved_flags.has(choice_id) and saved_flags.has("lantern_choice_made"), "recovery stores the selected consequence")
	world.set("lantern_quest_state", 0)
	world.set("world_flags", [])
	world.set("save_path", recovery_path)
	world.call("load_game")
	await process_frame
	flags = world.get("world_flags")
	_check(int(world.get("lantern_quest_state")) == 2 and flags.has(choice_id), "reloading restores the chosen outcome")
	_check(str(world.get("objective")) == objective, "reloading preserves the independent main objective")
	if choice_id == "lanterns_public_way":
		_check(_light_is_on(world, 0) and _light_is_on(world, 1) and _light_is_on(world, 2), "public lantern visibility survives reload")
	else:
		var light_summary: Array = []
		for index in range(3):
			light_summary.append([float(world.get("lantern_lights")[index].light_energy), bool(world.get("lantern_flames")[index].visible)])
		_check(_light_is_on(world, 0) and not _light_is_on(world, 1) and not _light_is_on(world, 2), "sheltered lantern visibility survives reload; flags=%s lights=%s" % [str(flags), str(light_summary)])
	return world


func _check_legacy_completed_save() -> void:
	var world := await _spawn_world(LEGACY_SAVE_PATH)
	var objective := str(world.get("objective"))
	var flags := PackedStringArray(["lit_west_lantern", "lit_road_lantern", "lit_mill_lantern", "lanterns_restored"])
	var legacy := ConfigFile.new()
	legacy.set_value("meta", "save_version", 19)
	legacy.set_value("progress", "quest_stage", int(world.get("quest_stage")))
	legacy.set_value("progress", "objective", objective)
	legacy.set_value("world", "lantern_quest_state", 2)
	legacy.set_value("world", "world_flags", flags)
	_check(legacy.save(LEGACY_SAVE_PATH) == OK, "legacy completed-save fixture is written")
	world.set("save_path", LEGACY_SAVE_PATH)
	world.call("load_game")
	await process_frame
	_check(int(world.get("lantern_quest_state")) == 2, "old completed save remains complete")
	_check(not bool(world.get("dialogue_choice_active")), "old completed save does not reopen the new choice")
	var expansion := world.get_node_or_null("V40OpenWorldExpansion")
	var coins_before := int(expansion.get("currency")) if expansion != null else -1
	var legacy_reply := str(world.call("advance_quest", "Nessa"))
	_check(legacy_reply.contains("never settled what their marks meant"), "old completed save is not given a choice it never made")
	_check(not (world.get("world_flags") as Array).has("lantern_choice_made"), "legacy completion does not invent an outcome flag")
	if expansion != null:
		_check(int(expansion.get("currency")) == coins_before, "legacy completed save does not grant the one-time reward again")
	_check(str(world.get("objective")) == objective, "legacy restore keeps the main objective")
	_check(_light_is_on(world, 0) and _light_is_on(world, 1) and _light_is_on(world, 2), "old completed save restores its three lit lanterns")
	world.queue_free()
	await process_frame


func _run() -> void:
	_remove_test_saves()
	var public_world := await _exercise_outcome("lanterns_public_way", PUBLIC_RECOVERY_PATH)
	public_world.queue_free()
	await process_frame
	var private_world := await _exercise_outcome("lanterns_sheltered_way", PRIVATE_RECOVERY_PATH)
	private_world.queue_free()
	await process_frame
	await _check_legacy_completed_save()
	_remove_test_saves()
	if failures.is_empty():
		print("LANTERNS_FOR_THE_LOST_V152_PASS both_outcomes=evidence_choice_idempotent=recovery_legacy=independent_objective")
		quit(0)
	else:
		push_error("LANTERNS_FOR_THE_LOST_V152_FAIL count=%d" % failures.size())
		quit(1)
