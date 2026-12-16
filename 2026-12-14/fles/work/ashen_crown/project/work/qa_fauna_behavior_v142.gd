extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const TEST_RECOVERY_PATH := "user://qa_v142_fauna_behavior.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := MainScene.instantiate()
	world.set("recovery_save_path", TEST_RECOVERY_PATH)
	root.add_child(world)
	current_scene = world
	for _frame in range(5):
		await process_frame
	world.get_node("RetroUI").call("hide_title_screen")
	world.set("opening_cinematic_running", false)
	world.set("quest_stage", 1)
	var player := world.get("player") as CharacterBody3D
	player.set_physics_process(false)
	var prey := world.get_node("BlackpineForestDeer") as Area3D
	var defensive := world.get_node("CinderwatchAshGoat") as Area3D
	var predator := world.get_node("ValdrisOrchardBoar") as Area3D
	assert(is_instance_valid(prey) and is_instance_valid(defensive) and is_instance_valid(predator), "The regional fauna actors should all be present.")
	var legacy_drop_rows := 0
	for catalog_entry in world.get("fauna_catalog"):
		if catalog_entry.has("drop"):
			continue
		legacy_drop_rows += 1
		var actor_name := str(catalog_entry.get("name", "")).replace(" ", "")
		var legacy_actor := world.get_node(actor_name) as Area3D
		var expected_drop := str(world.call("_fauna_default_drop", catalog_entry))
		assert(is_instance_valid(legacy_actor) and str(legacy_actor.get_meta("fauna_drop_id", "")) == expected_drop, "Legacy fauna must carry the deterministic regional drop in its actor metadata.")
		assert(str(player.call("get_item_record", expected_drop).get("category", "")) == "material", "Every regional fauna default must resolve to an actual material record.")
	assert(legacy_drop_rows == 10, "The audit expected all ten legacy fauna rows without explicit drops.")
	print("FAUNA DATA PASS %d legacy species resolve to valid regional materials" % legacy_drop_rows)
	# Test the ambient prey's actual close-range flight response.
	player.global_position = prey.global_position + Vector3(0.0, 0.0, 5.0)
	world.call("_update_ambient_ecology", 0.05)
	var prey_target: Vector3 = prey.get_meta("roam_target")
	assert(prey_target.distance_to(player.global_position) > prey.global_position.distance_to(player.global_position), "Passive deer should flee from a nearby player.")
	assert(not prey.is_in_group("hostiles"), "Passive deer should not initiate combat.")
	print("FAUNA 1/3 PASS passive prey flees without attacking")
	# A territorial herbivore warns and joins the combat AI only after intrusion.
	player.global_position = defensive.global_position + Vector3(0.0, 0.0, 6.0)
	world.call("_update_ambient_ecology", 0.05)
	assert(defensive.is_in_group("hostiles") and defensive.is_in_group("fauna_combatants"), "Defensive goat should become hostile after the player enters its warning radius.")
	assert(defensive.get_node("AttackWarning") is VisualInstance3D, "Defensive wildlife should carry a readable attack tell.")
	assert(str(defensive.get_meta("fauna_telegraph", "")).contains("cornered"), "Defensive wildlife should communicate why it attacks.")
	print("FAUNA 2/3 PASS defensive animal warns and commits when crowded")
	# The boar starts as a dangerous predator; it must be in the live enemy loop.
	assert(predator.is_in_group("hostiles") and predator.is_in_group("fauna_combatants"), "Aggressive boar should be an active combat encounter.")
	assert(bool(predator.get_meta("fauna_alerted")), "Aggressive boar should begin alert, not behave like prey.")
	print("FAUNA 3/3 PASS aggressive boar starts alerted")
	# A passive animal is still a deliberate hunt target; defeat pays its regional
	# field material and experience through the combat path, not a pickup shortcut.
	var deer_drop := str(prey.get_meta("fauna_drop_id", ""))
	assert(deer_drop == "material_02", "A Blackpine deer without an explicit drop should inherit Blackpine Resin, not Greyfen Mireglass.")
	var xp_before := int(player.get("experience"))
	var material_before := int(player.get("item_stacks").get(deer_drop, 0))
	var mireglass_before := int(player.get("item_stacks").get("material_00", 0))
	player.call("_damage_hostile", prey, 20, true)
	for _frame in range(70):
		await physics_frame
		if world.get("world_flags").has("fauna_hunted_blackpine_forest_deer"):
			break
	assert(world.get("world_flags").has("fauna_hunted_blackpine_forest_deer"), "Defeating hunted wildlife should persist its species harvest flag.")
	assert(int(player.get("item_stacks").get(deer_drop, 0)) == material_before + 1, "Hunted deer should yield its home-region field material.")
	assert(int(player.get("item_stacks").get("material_00", 0)) == mireglass_before, "Hunting a Blackpine deer must not yield Greyfen Mireglass.")
	assert(int(player.get("experience")) > xp_before, "Field hunting should award its modest fieldcraft experience.")
	print("FAUNA 4/4 PASS hunt defeat yields a persistent regional harvest and XP")
	world.queue_free()
	await process_frame
	if FileAccess.file_exists(TEST_RECOVERY_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_RECOVERY_PATH))
	print("FAUNA_BEHAVIOR_V142_PASS: prey flight, territorial defense, aggressive predator, harvest")
	quit(0)
