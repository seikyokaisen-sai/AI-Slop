extends SceneTree

const TestWorldScene := preload("res://scenes/main.tscn")
const TEST_RECOVERY_PATH := "user://qa_v142_opening_combat.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := TestWorldScene.instantiate()
	root.add_child(world)
	current_scene = world
	for _frame in range(5):
		await process_frame
	world.set("recovery_save_path", TEST_RECOVERY_PATH)
	var player := world.get("player") as CharacterBody3D
	world.get_node("RetroUI").call("hide_title_screen")
	world.set("opening_cinematic_running", false)
	player.set_physics_process(false)
	# Reach and speak to Mira through the same target and interaction path as play.
	player.global_position = Vector3(3.0, float(world.call("_terrain_height", 3.0, -5.0)) + 0.08, -5.0)
	player.global_rotation = Vector3.ZERO
	player.set("yaw", 0.0)
	var camera := player.find_child("Camera3D", true, false) as Camera3D
	assert(camera != null)
	camera.make_current()
	await process_frame
	player.call("_interact")
	assert(int(world.get("quest_stage")) == 1 and bool(world.get("dialogue_choice_active")), "Mira's real talk interaction should unlock the first investigation and choice.")
	world.call("_resolve_dialogue_choice", "mira_trust")
	var hollowborn := world.get_node_or_null("Hollowborn") as Area3D
	assert(hollowborn != null and _hostile_alive(hollowborn), "The story Hollowborn should be present and hostile after Mira's lead.")
	assert(int(hollowborn.get_meta("health", 0)) == 12, "The opening story threat should take several readable hits.")
	# Put Kael at sword range and face the enemy. The attack below uses the player's
	# real overlap query, damage routine, enemy defeat handling, and quest callback.
	player.global_position = Vector3(4.0, float(world.call("_terrain_height", 4.0, 24.0)) + 0.08, 24.0)
	player.global_rotation.y = PI
	player.set("yaw", PI)
	hollowborn.global_position = Vector3(4.0, float(world.call("_terrain_height", 4.0, 27.0)), 27.0)
	await physics_frame
	var health_before_attack := int(hollowborn.get_meta("health", 0))
	player.set_physics_process(true)
	Input.action_press("attack")
	await process_frame
	await physics_frame
	Input.action_release("attack")
	player.set_physics_process(false)
	assert(int(hollowborn.get_meta("health", 0)) < health_before_attack, "The bound attack action should reach the real melee combat path.")
	assert(not bool(hollowborn.get_meta("defeated", false)), "One opening light attack should not trivialize the story encounter.")
	var strikes := 1
	while not bool(hollowborn.get_meta("defeated", false)) and strikes < 8:
		await create_timer(0.48).timeout
		player.call("_attack", false)
		strikes += 1
	assert(bool(hollowborn.get_meta("defeated", false)), "Repeated melee attacks through the real combat query should defeat the Hollowborn.")
	await create_timer(1.1).timeout
	assert(int(world.get("quest_stage")) == 2, "Defeating the story enemy through combat should advance the mill investigation.")
	assert(bool(world.get("loot_spawned")), "The Hollowborn should create its one-time story cache.")
	assert(str(world.get("objective")).contains("memory seal"), "Combat should reveal the Memory Seal objective.")
	var expansion := world.get_node("V40OpenWorldExpansion")
	player.global_position = Vector3(0.0, float(world.call("_terrain_height", 0.0, 28.0)) + 0.08, 28.0)
	player.global_rotation.y = PI
	player.set("yaw", PI)
	player.set_physics_process(true)
	for _frame in range(40):
		await physics_frame
	player.set_physics_process(false)
	assert(str(expansion.get("current_interior")) == "Valdris Mill", "Defeating the Hollowborn should open a physical route into the mill.")
	assert(not world.get_node("Memory Seal").visible, "The exterior seal should move out of sight while its interior scene is active.")
	player.global_position = Vector3(0.0, -999.95, 0.0)
	player.global_rotation.y = PI
	player.set("yaw", PI)
	await physics_frame
	var seal_target := player.call("_interaction_target_for_camera", camera) as Area3D
	assert(seal_target != null and str(seal_target.get_meta("npc_name", "")) == "Memory Seal", "The post-fight Memory Seal should be targetable inside the mill.")
	player.call("_interact")
	assert(int(world.get("quest_stage")) == 3 and str(world.get("objective")).contains("Return to Mira"), "Inspecting the interior seal through E should reveal the memory and send Kael back.")
	player.set_physics_process(false)
	player.global_position = Vector3(0.0, -999.95, -2.3)
	player.set_physics_process(true)
	for _frame in range(6):
		await physics_frame
	player.set_physics_process(false)
	assert(bool(expansion.get("interior_exit_nearby")), "The mill interior should expose a marked physical return.")
	await expansion.call("_leave_interior")
	assert(str(expansion.get("current_interior")).is_empty(), "The opening route should safely leave the mill.")
	player.global_position = Vector3(3.0, float(world.call("_terrain_height", 3.0, -5.0)) + 0.08, -5.0)
	player.global_rotation.y = 0.0
	player.set("yaw", 0.0)
	await physics_frame
	player.call("_interact")
	assert(int(world.get("quest_stage")) == 4 and bool(world.get("dialogue_choice_active")), "Returning to Mira should complete the opening and offer the truth choice.")
	world.call("_resolve_dialogue_choice", "truth_exposed")
	assert(world.get("world_flags").has("choice_truth_exposed"), "The opening's truth choice should be recorded.")
	print("OPENING_SLICE_V142_PASS strikes=", strikes, " Mira interaction, combat, Memory Seal, return, truth choice")
	world.queue_free()
	await process_frame
	if FileAccess.file_exists(TEST_RECOVERY_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_RECOVERY_PATH))
	quit(0)

func _hostile_alive(hostile: Area3D) -> bool:
	return not bool(hostile.get_meta("defeated", false)) and int(hostile.get_meta("health", 0)) > 0
