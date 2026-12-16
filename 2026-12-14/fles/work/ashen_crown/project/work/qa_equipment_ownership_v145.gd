extends SceneTree

const MAIN := preload("res://scenes/main.tscn")
const TEST_SAVE := "user://qa_equipment_ownership_v145.cfg"
const TEST_RECOVERY := "user://qa_equipment_ownership_v145.recovery.cfg"
const SLOT_PREFIX := "user://qa_equipment_ownership_v145_slot_"
const TEST_SLOT := 8

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("EQUIPMENT OWNERSHIP QA: " + message)

func _run() -> void:
	_remove_file(TEST_SAVE)
	_remove_file(TEST_RECOVERY)
	_remove_file(_slot_path())
	var world := MAIN.instantiate() as Node3D
	world.set("save_path", TEST_SAVE)
	world.set("recovery_save_path", TEST_RECOVERY)
	world.set("save_slot_prefix", SLOT_PREFIX)
	root.add_child(world)
	current_scene = world
	for _frame in range(12): await process_frame
	world.get_node("RetroUI").call("hide_title_screen")
	var player := world.get("player") as CharacterBody3D
	_expect(is_instance_valid(player), "main scene installs the player equipment controller")
	if not is_instance_valid(player):
		await _finish(world)
		return
	player.call("reset_for_new_journey")

	var baseline_weapon := str(player.get("equipped_weapon_id"))
	var baseline_armor := str(player.get("equipped_armor_id"))
	var baseline_relics: Array = player.get("equipped_relics").duplicate()
	var flags: Array = world.get("world_flags")
	for flag in ["owned_weapon_oath_forged_edge", "owned_weapon_deepbell_hammer", "owned_armor_underfurnace_plate", "owned_relic_briar_reed_knot"]:
		flags.erase(flag)
	world.set("world_flags", flags)

	_expect(not bool(player.call("owns_weapon", "oath_forged_edge")), "test weapon starts unowned")
	_expect(not bool(player.call("equip_weapon", "oath_forged_edge")), "equip API rejects a known but unowned weapon")
	_expect(not bool(player.call("owns_weapon", "oath_forged_edge")), "failed equip does not silently grant weapon ownership")
	_expect(str(player.get("equipped_weapon_id")) == baseline_weapon, "failed unowned weapon equip leaves current weapon unchanged")
	_expect(bool(player.call("grant_catalog_item", "oath_forged_edge", 1, false)), "weapon acquisition grants inventory ownership")
	_expect(str(player.get("equipped_weapon_id")) == baseline_weapon, "weapon acquisition leaves current weapon equipped")
	_expect(bool(player.call("equip_weapon", "oath_forged_edge")), "explicit weapon equip succeeds after acquisition")
	_expect(str(player.get("equipped_weapon_id")) == "oath_forged_edge", "explicit weapon equip changes the equipped ID")

	_expect(not bool(player.call("equip_armor", "underfurnace_plate")), "equip API rejects a known but unowned armor piece")
	_expect(not (world.get("world_flags") as Array).has("owned_armor_underfurnace_plate"), "failed armor equip does not silently grant ownership")
	_expect(bool(player.call("grant_catalog_item", "underfurnace_plate", 1, false)), "armor acquisition grants inventory ownership")
	_expect(str(player.get("equipped_armor_id")) == baseline_armor, "armor acquisition leaves current armor equipped")
	_expect(bool(player.call("equip_armor", "underfurnace_plate")), "explicit armor equip succeeds after acquisition")
	_expect(str(player.get("equipped_armor_id")) == "underfurnace_plate", "explicit armor equip changes the equipped ID")

	_expect(not bool(player.call("equip_relic", 0, "briar_reed_knot")), "relic slot rejects an unowned accessory")
	_expect(bool(player.call("grant_catalog_item", "briar_reed_knot", 1, false)), "accessory acquisition grants inventory ownership")
	_expect((player.get("equipped_relics") as Array) == baseline_relics, "accessory acquisition leaves both loadout slots unchanged")
	_expect(bool(player.call("equip_relic", 0, "briar_reed_knot")), "explicit relic-slot equip succeeds after acquisition")
	_expect(str((player.get("equipped_relics") as Array)[0]) == "briar_reed_knot", "explicit relic equip changes only the selected slot")
	_expect(not bool(player.call("equip_relic", 2, "briar_reed_knot")), "relic equip rejects an invalid slot index")

	# A normal manual Chronicle must restore the complete owned and equipped set.
	_expect(bool(world.call("save_game_to_slot", TEST_SLOT, true)), "manual test Chronicle saves equipped catalog gear")
	var save_probe := ConfigFile.new()
	if save_probe.load(_slot_path()) == OK:
		var saved_relic_probe: Variant = save_probe.get_value("inventory", "equipped_relics", [])
		print("EQUIPMENT_SAVE_PROBE saved_weapon=%s saved_armor=%s saved_relics=%s relic_type=%s is_array=%s is_packed=%s" % [str(save_probe.get_value("inventory", "weapon_id", "")), str(save_probe.get_value("inventory", "armor_id", "")), str(saved_relic_probe), str(typeof(saved_relic_probe)), str(saved_relic_probe is Array), str(saved_relic_probe is PackedStringArray)])
	player.call("equip_weapon", baseline_weapon)
	player.call("equip_armor", baseline_armor)
	player.call("equip_relic", 0, "")
	world.call("load_game", TEST_SLOT)
	print("EQUIPMENT_LOAD_IMMEDIATE path=%s slot=%s relics=%s flags=%s" % [str(world.get("save_path")), str(world.get("active_save_slot")), str(player.get("equipped_relics")), str((world.get("world_flags") as Array).filter(func(flag): return str(flag).begins_with("owned_relic_")))])
	await process_frame
	print("EQUIPMENT_LOAD_PROBE manual_weapon=%s manual_armor=%s manual_relics=%s" % [str(player.get("equipped_weapon_id")), str(player.get("equipped_armor_id")), str(player.get("equipped_relics"))])
	_expect(str(player.get("equipped_weapon_id")) == "oath_forged_edge", "manual save restores the equipped weapon")
	_expect(str(player.get("equipped_armor_id")) == "underfurnace_plate", "manual save restores the equipped armor")
	_expect(str((player.get("equipped_relics") as Array)[0]) == "briar_reed_knot", "manual save restores the equipped relic slot")
	_expect(bool(player.call("owns_weapon", "oath_forged_edge")) and (world.get("world_flags") as Array).has("owned_armor_underfurnace_plate") and (world.get("world_flags") as Array).has("owned_relic_briar_reed_knot"), "manual save restores weapon, armor, and relic ownership")

	# Emulate an older valid save where equipped IDs were saved but their
	# ownership markers were not. Restoration should preserve the equipped gear
	# and repair ownership rather than letting the newer equip guard drop it.
	var legacy_config := ConfigFile.new()
	var slot_error := legacy_config.load(_slot_path())
	_expect(slot_error == OK, "saved equipment Chronicle can be prepared as a legacy fixture")
	if slot_error == OK:
		legacy_config.set_value("meta", "save_version", 17)
		var legacy_flags: Array = legacy_config.get_value("world", "world_flags", [])
		for flag in ["owned_weapon_oath_forged_edge", "owned_armor_underfurnace_plate", "owned_relic_briar_reed_knot"]:
			legacy_flags.erase(flag)
		legacy_config.set_value("world", "world_flags", legacy_flags)
		_expect(legacy_config.save(_slot_path()) == OK, "legacy ownership-marker omission fixture is written")
	player.call("equip_weapon", baseline_weapon)
	player.call("equip_armor", baseline_armor)
	player.call("equip_relic", 0, "")
	world.call("load_game", TEST_SLOT)
	await process_frame
	_expect(str(player.get("equipped_weapon_id")) == "oath_forged_edge", "legacy save preserves the previously equipped weapon")
	_expect(str(player.get("equipped_armor_id")) == "underfurnace_plate", "legacy save preserves the previously equipped armor")
	_expect(str((player.get("equipped_relics") as Array)[0]) == "briar_reed_knot", "legacy save preserves the previously equipped relic")
	_expect(bool(player.call("owns_weapon", "oath_forged_edge")) and (world.get("world_flags") as Array).has("owned_armor_underfurnace_plate") and (world.get("world_flags") as Array).has("owned_relic_briar_reed_knot"), "legacy load migrates equipped IDs into ownership markers")

	# Recovery uses the same equipment contract as manual Chronicles.
	_expect(bool(world.call("save_progress_silent")), "equipped catalog gear is written to the recovery checkpoint")
	var recovery_probe := ConfigFile.new()
	if recovery_probe.load(TEST_RECOVERY) == OK:
		print("EQUIPMENT_RECOVERY_SAVE_PROBE weapon=%s armor=%s relics=%s slot_flags=%s" % [str(recovery_probe.get_value("inventory", "weapon_id", "")), str(recovery_probe.get_value("inventory", "armor_id", "")), str(recovery_probe.get_value("inventory", "equipped_relics", [])), str(recovery_probe.get_value("world", "world_flags", []))])
	# Dirty only the live fields: calling the public equip APIs would correctly
	# write a newer recovery checkpoint and erase the restore target.
	player.set("equipped_weapon_id", baseline_weapon)
	player.set("equipped_weapon", "Worn Sword")
	player.set("equipped_weapon_type", "sword")
	player.set("weapon_bonus", 0)
	player.set("equipped_armor_id", baseline_armor)
	player.set("equipped_armor", "Traveler's Coat")
	player.set("armor_defense", 0)
	player.set("equipped_relics", ["", ""] as Array[String])
	world.call("load_game", -2)
	await process_frame
	var recovery_message: Control = world.get("message")
	print("EQUIPMENT_RECOVERY_PROBE weapon=%s armor=%s relics=%s path=%s flags=%s preview=%s message=%s" % [str(player.get("equipped_weapon_id")), str(player.get("equipped_armor_id")), str(player.get("equipped_relics")), str(world.get("save_path")), str((world.get("world_flags") as Array).filter(func(flag): return str(flag).begins_with("owned_"))), str(world.call("get_recovery_preview")), str(recovery_message.text if recovery_message is Label else "")])
	_expect(str(player.get("equipped_weapon_id")) == "oath_forged_edge" and str(player.get("equipped_armor_id")) == "underfurnace_plate" and str((player.get("equipped_relics") as Array)[0]) == "briar_reed_knot", "recovery checkpoint restores all equipped catalog IDs")
	_expect(bool(player.call("owns_weapon", "oath_forged_edge")) and (world.get("world_flags") as Array).has("owned_armor_underfurnace_plate") and (world.get("world_flags") as Array).has("owned_relic_briar_reed_knot"), "recovery checkpoint restores gear ownership markers")

	# Exercise the actual world pickup handler for its starter blade and armor.
	player.call("equip_weapon", baseline_weapon)
	var restored_baseline_armor := bool(player.call("equip_armor", baseline_armor))
	_expect(restored_baseline_armor, "baseline armor can be re-equipped before testing a pickup")
	var blade_pickup := _synthetic_pickup(world, "QA_Blade", "iron_sword")
	player.call("_collect_pickup", blade_pickup)
	_expect(bool(player.call("owns_weapon", "millwarden_blade")), "starter blade pickup records the weapon")
	_expect(str(player.get("equipped_weapon_id")) == baseline_weapon, "starter blade pickup does not auto-equip")
	var armor_pickup := _synthetic_pickup(world, "QA_Mantle", "ashguard")
	var armor_before_pickup := str(player.get("equipped_armor_id"))
	player.call("_collect_pickup", armor_pickup)
	_expect((world.get("world_flags") as Array).has("owned_armor_ashguard_mantle"), "starter armor pickup records armor ownership")
	_expect(str(player.get("equipped_armor_id")) == armor_before_pickup, "starter armor pickup does not auto-equip")

	await _finish(world)

func _synthetic_pickup(parent: Node, pickup_name: String, pickup_type: String) -> Area3D:
	var pickup := Area3D.new()
	pickup.name = pickup_name
	pickup.set_meta("pickup_type", pickup_type)
	pickup.set_meta("npc_name", pickup_name)
	parent.add_child(pickup)
	return pickup

func _remove_file(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _slot_path() -> String:
	return "%s%d.cfg" % [SLOT_PREFIX, TEST_SLOT]

func _finish(world: Node) -> void:
	if is_instance_valid(world):
		world.queue_free()
	await process_frame
	_remove_file(TEST_SAVE)
	_remove_file(TEST_RECOVERY)
	_remove_file(_slot_path())
	if failures.is_empty():
		print("EQUIPMENT_OWNERSHIP_V145_PASS acquisition_separate_from_equip, unowned_rejected, explicit_equip, pickup_no_auto_equip, manual_slot_roundtrip, legacy_equipped_gear_migration, recovery_roundtrip")
		quit(0)
	else:
		push_error("EQUIPMENT_OWNERSHIP_V145_FAIL count=%d" % failures.size())
		quit(1)
