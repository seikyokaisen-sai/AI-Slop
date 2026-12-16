extends SceneTree

const MAIN_SCENE := preload("res://scenes/main.tscn")
const SAVE_PATH := "user://qa_thatchmere_world_integration_v143.cfg"
const RECOVERY_PATH := "user://qa_thatchmere_world_integration_v143.recovery.cfg"

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("THATCHMERE WORLD INTEGRATION: " + message)

func _run() -> void:
	_remove_file(SAVE_PATH)
	_remove_file(RECOVERY_PATH)
	var world := MAIN_SCENE.instantiate()
	world.set("save_path", SAVE_PATH)
	world.set("recovery_save_path", RECOVERY_PATH)
	root.add_child(world)
	current_scene = world
	for _frame in range(8): await process_frame
	world.get_node("RetroUI").call("hide_title_screen")
	var corridor := world.get_node_or_null("ThatchmereCorridor")
	_expect(corridor != null, "main world installs the Thatchmere corridor after the terrain streamer")
	if corridor == null:
		await _finish(world)
		return
	var areas: Dictionary = corridor.get("areas")
	var actors: Dictionary = corridor.get("actors")
	print("THATCHMERE_INTEGRATION_CONTENT areas=%d actors=%s" % [areas.size(), str(actors.keys())])
	_expect(areas.size() >= 6 and actors.has("Ada Venn") and actors.has("Sella Morn") and actors.has("Reed Marshal"), "settlement registers its local investigation markers and cast")
	var start_position: Vector3 = world.get("player").global_position
	var ada: Node = actors["Ada Venn"]
	var first_response: Variant = world.call("interact_with", ada)
	_expect(first_response == null, "corridor handles its own subtitle without a duplicate/blank world message")
	_expect(world.get("world_flags").has("thatchmere_parish_started"), "speaking to Ada accepts the optional regional story")
	var map: Node = world.get_node_or_null("WorldMap")
	_expect(map != null and map.call("_rumored_ids").has("briar_march"), "Ada's route account reveals Briar as a map rumor without teleporting")
	_expect(world.get("player").global_position.is_equal_approx(start_position), "regional rumor and quest dispatch leave the player in place")
	world.set("inventory_page", "JOURNAL")
	_expect(str(world.call("_inventory_page_text")).contains("The Parish Road"), "started corridor story appears in the Field Journal")

	world.call("interact_with", areas["parish_ferry_manifest"])
	_expect(not world.get("world_flags").has("thatchmere_testimony_sella"), "Sella withholds testimony until both conflicting physical accounts are found")
	world.call("interact_with", areas["parish_toll_ledger"])
	world.call("interact_with", areas["parish_lintel_tally"])
	world.call("interact_with", areas["parish_ferry_manifest"])
	_expect(world.get("world_flags").has("thatchmere_testimony_sella"), "paper, stone and consent-based testimony form three distinct evidence beats")
	world.call("interact_with", areas["parish_bell_signal"])
	_expect(world.get("world_flags").has("thatchmere_route_signal_set"), "resolved evidence releases the route signal without a mandatory fight")
	world.call("interact_with", areas["parish_noticeboard"])
	_expect(bool(world.get("dialogue_choice_active")), "restored route opens the consequential record choice")
	world.call("_resolve_dialogue_choice", "thatchmere_record_community")
	_expect(not bool(world.get("dialogue_choice_active")), "choice closes through the ordinary dialogue interface")
	_expect(world.get("world_flags").has("thatchmere_parish_choice=community"), "community record choice persists in the legacy save flags")
	var ledger_aftermath := corridor.get("ledger_aftermath_label") as Label3D
	_expect(is_instance_valid(ledger_aftermath) and ledger_aftermath.visible and corridor.get_node("TollHouse").is_ancestor_of(ledger_aftermath), "the source ledger displays its outcome inside the tollhouse")
	var ledger_outcomes := {
		"public": "ROSTER RELEASED\nDATE CORRECTED",
		"anonymous": "NAMES SEALED\nROUTE COPY POSTED",
		"community": "CROWN COPY SEALED\nHOUSEHOLDS HOLD ORIGINAL"
	}
	for outcome in ledger_outcomes:
		var outcome_flags: Array = world.get("world_flags").duplicate()
		outcome_flags.erase("thatchmere_parish_choice=community")
		outcome_flags.erase("thatchmere_parish_choice=public")
		outcome_flags.erase("thatchmere_parish_choice=anonymous")
		outcome_flags.append("thatchmere_parish_choice=" + str(outcome))
		world.set("world_flags", outcome_flags)
		corridor.call("_update_aftermath")
		_expect(is_instance_valid(ledger_aftermath) and ledger_aftermath.text == str(ledger_outcomes[outcome]), "tollhouse ledger records the %s choice consequence" % outcome)
	var community_flags: Array = world.get("world_flags").duplicate()
	community_flags.erase("thatchmere_parish_choice=public")
	community_flags.erase("thatchmere_parish_choice=anonymous")
	community_flags.erase("thatchmere_parish_choice=community")
	community_flags.append("thatchmere_parish_choice=community")
	world.set("world_flags", community_flags)
	corridor.call("_update_aftermath")
	_expect(world.get("world_flags").has("achievement_thatchmere_parish"), "resolving the story awards its named achievement")
	var player: Node = world.get("player") as Node
	var owned_relics: Array = player.call("get_owned_relic_ids")
	_expect(owned_relics.has("briar_reed_knot"), "the Reed-Knot Charm exists in the player relic catalog and is granted")
	var experience_after_reward := int(player.get("experience"))
	corridor.call("resolve_choice", "thatchmere_record_community")
	_expect(int(player.get("experience")) == experience_after_reward, "replaying the selected choice does not repeat XP")
	var flags_after_reward: Array = world.get("world_flags").duplicate()
	flags_after_reward.erase("thatchmere_parish_reward_granted")
	world.set("world_flags", flags_after_reward)
	corridor.set("reward_given", false)
	corridor.call("_grant_reward")
	_expect(int(player.get("experience")) == experience_after_reward, "recovery regrant repairs a missing completion marker without repeating XP")
	_expect(world.get("world_flags").has("thatchmere_parish_reward_granted"), "recovery regrant restores the reward transaction completion marker")
	world.set("inventory_page", "JOURNAL")
	_expect(str(world.call("_inventory_page_text")).contains("Complete — record held by the households"), "Field Journal shows the completed chosen aftermath")
	world.call("save_progress_silent")
	world.call("load_game")
	await process_frame
	_expect(world.get("world_flags").has("thatchmere_parish_choice=community"), "main save reload preserves the chosen record")
	_expect(str(corridor.get("ledger_aftermath_label").text) == "CROWN COPY SEALED\nHOUSEHOLDS HOLD ORIGINAL", "save reload restores the choice-specific tollhouse ledger")
	_expect(world.get("world_flags").has("achievement_thatchmere_parish") and world.get("player").call("get_owned_relic_ids").has("briar_reed_knot"), "main save reload preserves achievement and unique relic")
	_expect(not bool(corridor.get("reed_marshal").visible), "the route echo is absent after its signal is restored and state reloads")
	world.call("start_new_journey")
	var reset_actors: Dictionary = corridor.get("actors")
	var reset_areas: Dictionary = corridor.get("areas")
	_expect(not world.get("world_flags").has("thatchmere_parish_choice=community") and not world.get("world_flags").has("thatchmere_parish_reward_granted"), "New Journey clears corridor progress and rewards")
	_expect(bool(corridor.get("reed_marshal").visible) and str(corridor.get("board_label").text) == "NINE-BELL ROAD\nNO RECORD YET", "New Journey restores the route echo and default board")
	_expect(str(corridor.get("ledger_aftermath_label").text) == "NO COPY RELEASED\nRECORD UNSETTLED", "New Journey restores the source ledger's unset state")
	_expect((reset_actors["Ada Venn"] as Node3D).position.is_equal_approx(Vector3(-18, float(world.call("_streamed_terrain_height", -1118.0, -288.0)), 12)), "New Journey returns Ada to her authored starting place")
	_expect((reset_actors["Sella Morn"] as Node3D).position.is_equal_approx(Vector3(39, float(world.call("_streamed_terrain_height", -1061.0, -276.0)), 24)), "New Journey returns Sella to her authored starting place")
	var aftermath: Dictionary = corridor.get("aftermath_props")
	_expect(not bool(aftermath["community"].visible) and reset_areas.has("parish_noticeboard"), "New Journey removes the old outcome prop")
	# Exploration order is free: finding physical evidence before Ada must still
	# start the arc, reveal its map rumor, and record exactly one Chronicle entry.
	var start_record := "The Parish Road: Ada Venn asks Kael to investigate a disputed evacuation record and restore Thatchmere's crossing."
	world.call("interact_with", reset_areas["parish_toll_ledger"])
	map = world.get_node_or_null("WorldMap")
	_expect(world.get("world_flags").has("thatchmere_parish_started"), "evidence-first exploration starts the Parish Road arc")
	_expect(map != null and map.call("_rumored_ids").has("briar_march"), "evidence-first exploration reveals the Briar rumor")
	_expect((world.get("quest_history") as Array).count(start_record) == 1, "evidence-first exploration adds one start Chronicle record")
	world.set("inventory_page", "JOURNAL")
	_expect(str(world.call("_inventory_page_text")).contains("The Parish Road"), "evidence-first story state appears in the Field Journal")
	world.call("interact_with", reset_actors["Ada Venn"])
	_expect(str(world.get("message").text).contains("altered count"), "Ada acknowledges the clue already found instead of replaying the start beat")
	_expect((world.get("quest_history") as Array).count(start_record) == 1, "Ada conversation does not duplicate the Chronicle start record")
	# Emulate an old partial save that has evidence but predates the new started
	# flag and rumor; restoration should repair onboarding without losing evidence.
	var old_flags: Array = world.get("world_flags").duplicate()
	old_flags.erase("thatchmere_parish_started")
	old_flags.erase("region_rumored_briar_march")
	world.set("world_flags", old_flags)
	var old_history: Array = world.get("quest_history").duplicate()
	old_history.erase(start_record)
	world.set("quest_history", old_history)
	corridor.call("restore_saved_state")
	_expect(world.get("world_flags").has("thatchmere_parish_started") and map.call("_rumored_ids").has("briar_march"), "legacy evidence-only save restores start flag and map rumor")
	_expect((world.get("quest_history") as Array).count(start_record) == 1, "legacy evidence-only restore repairs one Chronicle entry")
	await _finish(world)

func _remove_file(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _finish(world: Node) -> void:
	if is_instance_valid(world): world.queue_free()
	await process_frame
	_remove_file(SAVE_PATH)
	_remove_file(RECOVERY_PATH)
	if failures.is_empty():
		print("THATCHMERE_WORLD_INTEGRATION_V143_PASS dispatch, evidence-first onboarding, legacy repair, rumor, journal, investigation, choice, reward, achievement, save/reload")
		quit(0)
	else:
		push_error("THATCHMERE_WORLD_INTEGRATION_V143_FAIL count=%d" % failures.size())
		quit(1)
