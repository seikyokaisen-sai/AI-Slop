extends SceneTree

const TestWorldScene := preload("res://scenes/main.tscn")
const TEST_RECOVERY_PATH := "user://qa_v142_hollowborn_parry.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := TestWorldScene.instantiate()
	root.add_child(world)
	current_scene = world
	for _frame in range(5):
		await process_frame
	world.set("recovery_save_path", TEST_RECOVERY_PATH)
	world.get_node("RetroUI").call("hide_title_screen")
	world.set("opening_cinematic_running", false)
	world.set("quest_stage", 1)
	world.set("objective", "Follow the road east and defeat the Hollowborn near the old mill.")
	var player := world.get("player") as CharacterBody3D
	var hollowborn := world.get_node("Hollowborn") as Area3D
	player.global_position = Vector3(4.0, float(world.call("_terrain_height", 4.0, 24.0)) + 0.08, 24.0)
	player.global_rotation.y = PI
	player.set("yaw", PI)
	player.set("health", 100)
	player.set("stamina", 60.0)
	player.set("invulnerability_timer", 0.0)
	hollowborn.global_position = Vector3(4.0, float(world.call("_terrain_height", 4.0, 27.0)), 27.0)
	var warning := hollowborn.get_node("CharacterModel/AttackWarning") as VisualInstance3D
	player.set_physics_process(true)
	var saw_telegraph := false
	# The opening spawn is three metres from the enemy, so let its pursuit AI
	# close naturally and permit several attack intervals rather than racing a
	# single wind-up window in a frame-sensitive headless run.
	for _frame in range(120):
		await physics_frame
		if bool(hollowborn.get_meta("attack_winding_up", false)) and warning.visible:
			saw_telegraph = true
			break
	if not saw_telegraph:
		print("AI_PROBE paused=", paused, " quest=", world.get("quest_stage"), " hostile=", hollowborn.is_in_group("hostiles"), " dist=", player.global_position.distance_to(hollowborn.global_position), " profile=", hollowborn.get_meta("creature_profile"), " winding=", hollowborn.get_meta("attack_winding_up", false), " timers=", world.get("enemy_windup_timers"), " ai_timer=", world.get("enemy_ai_timer"), " warning=", warning.visible, " player_physics=", player.is_physics_processing())
	assert(saw_telegraph, "The Hollowborn should show its visible warning while winding up.")
	var enemy_id := hollowborn.get_instance_id()
	var parry_started := false
	for _frame in range(180):
		var remaining := float(world.enemy_windup_timers.get(enemy_id, 0.0))
		if bool(hollowborn.get_meta("attack_winding_up", false)) and warning.visible and remaining > 0.0 and remaining <= 0.16:
			Input.action_press("guard")
			parry_started = true
			for _parry_frame in range(12):
				await physics_frame
				if not bool(hollowborn.get_meta("attack_winding_up", false)) and float(world.enemy_attack_timers.get(enemy_id, 0.0)) >= 0.6:
					break
			Input.action_release("guard")
			break
		await physics_frame
	assert(parry_started, "The visible wind-up should leave a readable guard/parry response window.")
	assert(int(player.get("health")) == 100, "A correctly timed frontal parry should prevent the telegraphed hit.")
	assert(float(player.get("stamina")) > 60.0, "A perfect parry should return stamina after its guard cost.")
	assert(not bool(hollowborn.get_meta("attack_winding_up", false)) and not warning.visible, "A successful parry should immediately clear the enemy tell.")
	assert(float(world.enemy_windup_timers.get(enemy_id, -1.0)) == 0.0, "A successful parry must discard the interrupted wind-up timer.")
	assert(float(world.enemy_attack_timers.get(enemy_id, 0.0)) > 0.0, "A parry must leave a short, readable recovery beat.")	
	for _frame in range(12):
		await physics_frame
		assert(not bool(hollowborn.get_meta("attack_winding_up", false)) and not warning.visible, "A parried enemy must not relight its tell during recovery.")
	print("HOLLOWBORN_PARRY_V142_PASS: visible warning, timed guard, no damage, cleared timer, recovery beat")
	player.set_physics_process(false)
	world.queue_free()
	await process_frame
	if FileAccess.file_exists(TEST_RECOVERY_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_RECOVERY_PATH))
	quit(0)
