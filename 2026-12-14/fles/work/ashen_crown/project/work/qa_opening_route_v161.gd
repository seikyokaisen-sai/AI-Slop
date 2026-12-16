extends SceneTree

const TestWorldScene := preload("res://scenes/main.tscn")
const SAVE_PREFIX := "user://qa_v161_opening_slot_"
const SAVE_STATE := "user://qa_v161_opening_slot_state.cfg"
const RECOVERY_PATH := "user://qa_v161_opening_recovery.cfg"
const WALK_FRAME_LIMIT := 6000

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_cleanup()
	var world := await _spawn_world()
	var player := world.get("player") as CharacterBody3D
	var expansion := world.get_node("V40OpenWorldExpansion")
	world.get_node("RetroUI").call("hide_title_screen")
	world.set("opening_cinematic_running", false)
	var road := world.get_node_or_null("ValdrisMillRoad/PathSurface") as MeshInstance3D
	if not _expect(road != null and road.mesh != null, "Valdris has a continuous, authored mill road surface"):
		return
	var road_bounds := road.mesh.get_aabb()
	if not _expect(road_bounds.size.z > 40.0 and road_bounds.size.x < 5.0, "the mill road forms a readable route rather than a wide terrain apron"):
		return
	if not _expect(world.get_node_or_null("ValdrisMillRoadMarkerText") != null, "a roadside marker identifies the old mill route"):
		return
	var camera := player.find_child("Camera3D", true, false) as Camera3D
	if not _expect(camera != null, "the opening route needs the real gameplay camera"):
		return
	camera.make_current()

	player.set_physics_process(false)
	player.global_position = Vector3(0.0, float(world.call("_terrain_height", 0.0, 15.0)) + 0.08, 15.0)
	player.global_rotation = Vector3.ZERO
	player.set("yaw", 0.0)
	player.velocity = Vector3.ZERO
	player.set_physics_process(true)
	var spawn_settle := await _settle_player(player, 8)
	if not _expect(spawn_settle, "the documented Valdris spawn has walkable ground"):
		return

	var to_mira := await _walk_to(player, Vector2(3.0,-5.0), expansion, 1.35)
	if not _expect(bool(to_mira["reached"]) and float(to_mira["distance"]) >= 15.0 and _grounded_enough(to_mira), "real, grounded movement reaches Mira from the Valdris spawn"):
		return
	player.set_physics_process(false)
	player.call("_interact")
	if not _expect(int(world.get("quest_stage")) == 1 and bool(world.get("dialogue_choice_active")), "Mira's real interaction starts the opening"):
		return
	world.call("_resolve_dialogue_choice", "mira_trust")
	var saved_mira_position := player.global_position
	if not _expect(bool(world.call("save_recovery_checkpoint")), "the opening checkpoint saves at Mira"):
		return
	player.global_position += Vector3(12.0,0.0,12.0)
	world.set("quest_stage", 0)
	world.call("load_recovery")
	if not _expect(int(world.get("quest_stage")) == 1 and player.global_position.distance_to(saved_mira_position) < 0.2, "recovery restores Mira's objective and route position"):
		return
	player.set_physics_process(true)

	var to_encounter := await _walk_to(player, Vector2(4.0,26.5), expansion, 1.9)
	if not _expect(bool(to_encounter["reached"]) and _grounded_enough(to_encounter), "real, grounded movement follows the Valdris road to the mill encounter"):
		return
	var hollowborn := world.get_node_or_null("Hollowborn") as Area3D
	if not _expect(hollowborn != null and not bool(hollowborn.get_meta("defeated", false)), "the Hollowborn waits on the physical mill approach"):
		return
	player.set_physics_process(true)
	player.velocity = Vector3.ZERO
	player.set("locked_target", hollowborn)
	var strikes := 0
	while not (world.get("defeated_enemies") as Array).has("Hollowborn") and strikes < 8:
		await physics_frame
		player.call("_attack", false)
		strikes += 1
		await create_timer(0.48).timeout
	await create_timer(1.1).timeout
	player.set("locked_target", null)
	player.set_physics_process(false)
	if not _expect((world.get("defeated_enemies") as Array).has("Hollowborn") and int(world.get("quest_stage")) == 2, "the real combat encounter opens the mill"):
		return
	player.set_physics_process(true)
	var to_door := await _walk_to(player, Vector2(0.0,31.0), expansion, 0.5, true)
	if not _expect(bool(to_door["entered_mill"]) and _grounded_enough(to_door), "walking through the opened doorway enters the mill from the continuous route"):
		return
	for _frame in range(24):
		await physics_frame
	if not _expect(str(expansion.get("current_interior")) == "Valdris Mill", "the mill interior finishes loading"):
		return
	player.set_physics_process(false)
	player.global_rotation.y = PI
	player.set("yaw", PI)
	await physics_frame
	var seal_target := player.call("_interaction_target_for_camera", camera) as Area3D
	if not _expect(seal_target != null and str(seal_target.get_meta("npc_name", "")) == "Memory Seal", "the in-room Memory Seal is targetable through the normal player interaction"):
		return
	player.call("_interact")
	if not _expect(int(world.get("quest_stage")) == 3, "the in-room seal advances the opening"):
		return

	player.set_physics_process(true)
	var to_exit := await _walk_to(player, Vector2(0.0,-2.3), expansion, 1.0)
	if not _expect(bool(to_exit["reached"]) and bool(expansion.get("interior_exit_nearby")) and _grounded_enough(to_exit), "a continuous, grounded walk reaches the mill's marked exit"):
		return
	var safe_return: Vector3 = expansion.get("return_position")
	await expansion.call("_leave_interior")
	if not _expect(str(expansion.get("current_interior")).is_empty() and player.global_position.distance_to(safe_return) < 0.2, "the mill exit returns to its safe outdoor position"):
		return
	if not _expect(bool(world.call("save_game_to_slot", 1)), "a manual Chronicle can be written from the mill interior"):
		return
	var manual_save := ConfigFile.new()
	if not _expect(manual_save.load(SAVE_PREFIX + "1.cfg") == OK, "the manual Chronicle remains readable"):
		return
	var manual_position: Vector3 = manual_save.get_value("progress", "player_position", Vector3.ZERO)
	if not _expect(int(manual_save.get_value("progress", "quest_stage", 0)) == 3 and manual_position.distance_to(safe_return) < 0.2, "the manual save records the objective and a safe exterior position"):
		return
	if not _expect(bool(world.call("save_recovery_checkpoint")), "the post-seal recovery checkpoint saves"):
		return
	if not _expect(bool(world.call("get_recovery_preview").get("loadable", false)), "the post-seal recovery checkpoint is loadable"):
		return

	world.queue_free()
	await process_frame
	world = await _spawn_world()
	world.get_node("RetroUI").call("hide_title_screen")
	world.set("opening_cinematic_running", false)
	world.call("load_game_from_slot", 1)
	for _frame in range(12):
		await physics_frame
	player = world.get("player") as CharacterBody3D
	expansion = world.get_node("V40OpenWorldExpansion")
	if not _expect(int(world.get("quest_stage")) == 3 and str(expansion.get("current_interior")).is_empty(), "manual Continue restores the post-seal objective outside, not in a vanished room"):
		return
	if not _expect(player.global_position.distance_to(safe_return) < 0.2, "manual Continue restores the safe exterior return position"):
		return
	player.global_position += Vector3(12.0,0.0,12.0)
	world.set("quest_stage", 0)
	world.call("load_recovery")
	for _frame in range(12):
		await physics_frame
	if not _expect(int(world.get("quest_stage")) == 3 and str(expansion.get("current_interior")).is_empty(), "recovery Continue independently restores the post-seal objective"):
		return
	if not _expect(player.global_position.distance_to(safe_return) < 0.2, "Continue restores the safe exterior return position"):
		return
	camera = player.find_child("Camera3D", true, false) as Camera3D
	camera.make_current()
	player.set_physics_process(true)
	var back_to_mira := await _walk_to(player, Vector2(3.0,-5.0), expansion, 1.35)
	if not _expect(bool(back_to_mira["reached"]) and _grounded_enough(back_to_mira), "the recovered route physically returns to Mira"):
		return
	player.set_physics_process(false)
	var mira_target := player.call("_interaction_target_for_camera", camera) as Area3D
	if not _expect(mira_target != null and str(mira_target.get_meta("npc_name", "")) == "Mira", "Mira is targetable after the recovered physical return"):
		return
	player.call("_interact")
	if not _expect(int(world.get("quest_stage")) == 4 and bool(world.get("dialogue_choice_active")), "Mira receives the returned witness after Continue"):
		return
	world.call("_resolve_dialogue_choice", "truth_exposed")

	world.call("start_new_journey")
	var cinematic_started := false
	for _frame in range(120):
		await process_frame
		if bool(world.get("opening_cinematic_running")):
			cinematic_started = true
			break
	if not _expect(cinematic_started, "New Journey restarts the authored opening"):
		return
	world.set("opening_skip_requested", true)
	var cinematic_finished := false
	for _frame in range(360):
		await process_frame
		if not bool(world.get("opening_cinematic_running")):
			cinematic_finished = true
			break
	if not _expect(cinematic_finished and int(world.get("quest_stage")) == 0, "New Journey clears opening progression and returns control"):
		return
	print("OPENING_ROUTE_V161_PASS: walked spawn-to-Mira-to-mill-to-Mira; recovery Continue and New Journey")
	world.queue_free()
	await process_frame
	_cleanup()
	quit(0)

func _walk_to(player: CharacterBody3D, destination: Vector2, expansion: Node, arrival_distance: float, stop_on_mill: bool = false) -> Dictionary:
	var previous_position := Vector2(player.global_position.x, player.global_position.z)
	var grounded_frames := 0
	var reached := false
	var entered_mill := false
	var frames := 0
	var distance_travelled := 0.0
	for frame in range(WALK_FRAME_LIMIT):
		if stop_on_mill and str(expansion.get("current_interior")) == "Valdris Mill":
			entered_mill = true
			reached = true
			break
		var current_position := Vector2(player.global_position.x, player.global_position.z)
		var offset := destination - current_position
		if offset.length() <= arrival_distance:
			reached = true
			break
		var direction := Vector3(offset.x,0.0,offset.y).normalized()
		var target_yaw := atan2(-direction.x,-direction.z)
		player.set("yaw", target_yaw)
		player.global_rotation.y = target_yaw
		player.set("stamina", 100.0)
		Input.action_press("move_forward")
		Input.action_press("sprint")
		await physics_frame
		frames = frame + 1
		if player.is_on_floor():
			grounded_frames += 1
		if player.global_position.y < -8.0 and str(expansion.get("current_interior")).is_empty():
			break
		if stop_on_mill and str(expansion.get("current_interior")) == "Valdris Mill":
			entered_mill = true
			reached = true
			break
		current_position = Vector2(player.global_position.x, player.global_position.z)
		distance_travelled += previous_position.distance_to(current_position)
		previous_position = current_position
	Input.action_release("move_forward")
	Input.action_release("sprint")
	for _frame in range(6):
		await physics_frame
	print("OPENING_ROUTE_LEG frames=%d distance=%.2f grounded=%d destination=%s" % [frames,distance_travelled,grounded_frames,str(destination)])
	return {
		"reached":reached,
		"entered_mill":entered_mill,
		"distance":distance_travelled,
		"grounded_frames":grounded_frames,
		"frames":frames
	}

func _settle_player(player: CharacterBody3D, frames: int) -> bool:
	for _frame in range(frames):
		await physics_frame
	return player.is_on_floor()

func _grounded_enough(leg: Dictionary) -> bool:
	var frames := int(leg.get("frames", 0))
	return frames > 0 and float(leg.get("grounded_frames", 0)) / float(frames) >= 0.95

func _spawn_world() -> Node:
	var world := TestWorldScene.instantiate()
	root.add_child(world)
	current_scene = world
	world.set("save_slot_prefix", SAVE_PREFIX)
	world.set("save_slot_state_path", SAVE_STATE)
	world.set("recovery_save_path", RECOVERY_PATH)
	for _frame in range(8):
		await process_frame
	return world

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	printerr("OPENING_ROUTE_V161_FAIL: " + message)
	_cleanup()
	quit(1)
	return false

func _cleanup() -> void:
	for path in [SAVE_PREFIX + "1.cfg", SAVE_PREFIX + "2.cfg", SAVE_STATE, RECOVERY_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
