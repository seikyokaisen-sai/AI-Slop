extends SceneTree

const TEMP_MANUAL := "user://flora_recipe_v142_manual.cfg"
const TEMP_RECOVERY := "user://flora_recipe_v142_recovery.cfg"
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("FLORA QA: " + message)

func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	_check(packed != null, "main scene loads")
	if packed == null:
		quit(1)
		return
	var world := packed.instantiate()
	root.add_child(world)
	current_scene = world
	await process_frame
	await process_frame
	world.set("save_path", TEMP_MANUAL)
	world.set("recovery_save_path", TEMP_RECOVERY)
	world.set("active_save_slot", 0)
	world.set("autosave_suspended", false)
	var player := world.get("player") as Node
	_check(is_instance_valid(player), "player is active")
	if not is_instance_valid(player):
		quit(1)
		return

	# Story can start and advance without harvesting or crafting.
	var no_gather_reply: String = world.call("advance_quest", "Mira")
	_check(int(world.get("quest_stage")) > 0, "Mira's critical opening route advances without gathering")
	_check(not no_gather_reply.to_lower().contains("gather"), "critical opening reply does not impose a gathering gate")

	var ash := world.get_node_or_null("Flora_ash_thyme") as Area3D
	var fen := world.get_node_or_null("Flora_fen_saffron") as Area3D
	var mint := world.get_node_or_null("Flora_blackpine_wintermint") as Area3D
	_check(ash != null and fen != null and mint != null, "all three authored regional flora nodes exist")
	if ash == null or fen == null or mint == null:
		world.queue_free()
		quit(1)
		return
	_check(str(ash.get_meta("flora_region")) == "Valdris / Ashen Vale", "ash-thyme is authored in Valdris")
	_check(str(fen.get_meta("flora_region")) == "Greyfen / Reedwater", "saffron is authored in Greyfen")
	_check(str(mint.get_meta("flora_region")) == "Blackpine / Firshadow", "winter mint is authored in Blackpine")
	var ash_stacks: Dictionary = player.get("item_stacks")
	var before_ash := int(ash_stacks.get("ash_thyme", 0))
	world.call("gather_flora", ash)
	ash_stacks = player.get("item_stacks")
	_check(int(ash_stacks.get("ash_thyme", 0)) == before_ash + 1, "gather adds a non-equipment material stack")
	_check(not bool(ash.get_node("HarvestableGrowth").visible), "plant visibly changes after gathering")
	world.call("gather_flora", ash)
	ash_stacks = player.get("item_stacks")
	_check(int(ash_stacks.get("ash_thyme", 0)) == before_ash + 1, "same patch cannot be harvested twice")
	_check(world.get("world_flags").has("flora_harvested_ash_thyme"), "harvest state uses stable saved ID")

	var hearth := world.get_node_or_null("Nessa's Hearth") as Area3D
	_check(hearth != null, "Nessa's authored hearth exists")
	if hearth != null:
		var teach_line: String = world.call("interact_with", hearth)
		_check(teach_line.contains("Fen Saffron") and world.get("world_flags").has("recipe_ash_thyme_broth"), "hearth teaches recipe and records it")
		# Temporarily provision the second authored ingredient only in this test.
		player.call("grant_catalog_item", "fen_saffron", 1, false)
		var before_broth := int((player.get("item_stacks") as Dictionary).get("warming_broth", 0))
		var craft_line: String = world.call("interact_with", hearth)
		var after_craft: Dictionary = player.get("item_stacks")
		_check(craft_line.contains("Hearthside Broth") and int(after_craft.get("warming_broth", 0)) == before_broth + 1, "recipe consumes ingredients and adds useful supply")
		world.call("gather_flora", mint)
		player.call("grant_catalog_item", "clean_water_flask", 1, false)
		var before_potions := int(player.get("health_potions"))
		var tonic_line: String = world.call("interact_with", hearth)
		_check(tonic_line.contains("Wintermint Tonic") and int(player.get("health_potions")) == before_potions + 1, "second recipe produces an existing usable potion")
		player.set("health", 20)
		player.call("use_health_potion")
		_check(int(player.get("health")) > 20 and int(player.get("health_potions")) == before_potions, "crafted tonic is consumed through the existing potion action")
		_check(str(player.get("equipped_weapon_id")) == "worn_sword", "gathering and cooking do not auto-equip gear")

	# Recovery and manual Chronicle both retain harvested plant state and stacks.
	var save_ok: bool = world.call("save_game")
	var recovery_ok: bool = world.call("save_progress_silent")
	_check(save_ok and recovery_ok, "isolated manual and recovery saves succeed")
	var expected_flags: Array = world.get("world_flags").duplicate()
	var expected_stacks: Dictionary = (player.get("item_stacks") as Dictionary).duplicate(true)
	var expected_potions := int(player.get("health_potions"))
	world.call("load_game")
	await process_frame
	var reload_flags: Array = world.get("world_flags")
	var reload_stacks: Dictionary = player.get("item_stacks")
	_check(reload_flags.has("flora_harvested_ash_thyme"), "manual load retains one-time harvest state")
	_check(not bool(ash.get_node("HarvestableGrowth").visible), "manual load restores picked plant appearance")
	_check(int(reload_stacks.get("ash_thyme", 0)) == int(expected_stacks.get("ash_thyme", 0)), "manual load retains gathered material")
	_check(int(reload_stacks.get("warming_broth", 0)) == int(expected_stacks.get("warming_broth", 0)), "manual load retains crafted meal")
	_check(int(player.get("health_potions")) == expected_potions, "manual load retains potion pouch state")
	_check(reload_flags.has("recipe_ash_thyme_broth"), "manual load retains learned recipe")

	# Also inspect the recovery file independently to ensure it serialized current flags and stacks.
	var recovery := ConfigFile.new()
	_check(recovery.load(TEMP_RECOVERY) == OK, "recovery checkpoint is readable")
	var recovery_flags: Array = recovery.get_value("world", "world_flags", [])
	var recovery_stacks: Dictionary = recovery.get_value("inventory", "item_stacks", {})
	_check(int(recovery.get_value("inventory", "health_potions", -1)) == expected_potions, "recovery retains potion pouch state")
	_check(recovery_flags.has("flora_harvested_ash_thyme"), "recovery retains one-time harvest")
	_check(int(recovery_stacks.get("warming_broth", 0)) == int(expected_stacks.get("warming_broth", 0)), "recovery retains crafted item")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEMP_MANUAL))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEMP_RECOVERY))
	world.queue_free()
	await process_frame
	if failures.is_empty():
		print("FLORA_RECIPE_LOOP_V142_PASS three regional plants, one-time harvest, learned recipes, optional craft, manual/recovery persistence, no-gather story progress")
		quit(0)
	else:
		quit(1)
