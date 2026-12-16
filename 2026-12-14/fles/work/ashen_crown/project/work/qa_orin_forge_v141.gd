extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	assert(packed != null, "main scene should load")
	var world := packed.instantiate()
	world.set("save_path", "user://ashen_crown_orin_forge_v141_probe.cfg")
	root.add_child(world)
	current_scene = world
	await process_frame
	var player := world.get("player") as Node
	assert(is_instance_valid(player), "world should build a player")
	world.set("iron_debt_state", 2)
	world.set("world_flags", ["cinder_debt_choice_made", "cinderwatch_debt_paid", "cinder_guild_vote"])

	var offer := str(world.call("advance_quest", "Orin"))
	assert(offer.contains("forge allotment"), "resolved Cinderwatch debt should open Orin's forge")
	assert(bool(world.get("dialogue_choice_active")), "Orin should present forge patterns")
	world.call("_resolve_dialogue_choice", "orin_forge_vanguard")
	assert(not (world.get("world_flags") as Array).has("owned_weapon_weapon_cinderfall_maul_ashenwake"), "missing materials must not grant the weapon")
	assert(int((player.get("item_stacks") as Dictionary).get("material_01", 0)) == 0, "failed forge must not alter inventory")

	player.call("grant_catalog_item", "material_01", 2, false)
	player.call("grant_catalog_item", "material_24", 1, false)
	offer = str(world.call("advance_quest", "Orin"))
	assert(bool(world.get("dialogue_choice_active")), "eligible forge pattern should be offered again")
	world.call("_resolve_dialogue_choice", "orin_forge_vanguard")
	var flags: Array = world.get("world_flags")
	assert(flags.has("owned_weapon_weapon_cinderfall_maul_ashenwake"), "successful forge must record weapon ownership")
	assert(str(player.get("equipped_weapon_id")) == "weapon_cinderfall_maul_ashenwake", "current-discipline forge should equip the crafted weapon")
	var stacks: Dictionary = player.get("item_stacks")
	assert(not stacks.has("material_01") and not stacks.has("material_24"), "successful forge must consume its exact recipe")
	assert((world.get("codex_entries") as Array).any(func(entry): return str(entry).contains("ORIN'S ROAD FORGE")), "forge should add a Chronicle entry")
	world.call("save_progress_silent")
	var config := ConfigFile.new()
	assert(config.load("user://ashen_crown_orin_forge_v141_probe.cfg") == OK, "forge result should save")
	var saved_flags: Array = config.get_value("world", "world_flags", [])
	assert(saved_flags.has("owned_weapon_weapon_cinderfall_maul_ashenwake"), "saved state should retain the weapon")
	world.queue_free()
	await process_frame
	var save_path := ProjectSettings.globalize_path("user://ashen_crown_orin_forge_v141_probe.cfg")
	DirAccess.remove_absolute(save_path)
	print("ORIN_FORGE_V141_PASS: unlock gate, failed-cost safety, material consumption, weapon equip, Chronicle, and save persistence")
	quit(0)
