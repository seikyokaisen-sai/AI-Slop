extends SceneTree

const TestScene := preload("res://scenes/main.tscn")
const TEST_PREFIX := "user://qa_v142_growth_manual_"
const TEST_STATE := "user://qa_v142_growth_slots.cfg"
const TEST_RECOVERY := "user://qa_v142_growth_recovery.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := TestScene.instantiate()
	# Redirect all save destinations before the production scene enters _ready().
	world.set("save_slot_prefix", TEST_PREFIX)
	world.set("save_slot_state_path", TEST_STATE)
	world.set("recovery_save_path", TEST_RECOVERY)
	root.add_child(world)
	current_scene = world
	for _frame in range(4):
		await process_frame
	var player: Node = world.get("player")
	var flags: Array = world.get("world_flags")
	if (player.call("get_available_classes") as Array) != ["Vanguard"]:
		_fail(world, "New journey should begin with only Vanguard.")
		return
	if player.call("get_unlocked_spell_names").size() != 3:
		_fail(world, "Only the three foundational Aether arts should be available at the start.")
		return

	# Chapter I completion gates Aldric's testimony, two disciplines, and a skill point.
	world.set("quest_stage", 4)
	world.call("advance_quest", "Sir Aldric")
	if not flags.has("crown_witness_started") or int(player.get("skill_points")) != 1:
		_fail(world, "Aldric should open the regional chapter and grant its first training point.")
		return
	if not player.call("get_available_classes").has("Spellweaver") or not player.call("get_available_classes").has("Wayfarer"):
		_fail(world, "Aldric's regional chapter should unlock Spellweaver and Wayfarer.")
		return
	world.call("_resolve_dialogue_choice", "discipline_spellweaver")
	await process_frame
	if str(player.get("archetype")) != "Spellweaver":
		_fail(world, "The discipline choice should actually change Kael's active class.")
		return
	if not player.call("can_learn_skill", "spellweaver_quick_incantation"):
		_fail(world, "The first Spellweaver skill should be available with Aldric's point.")
		return
	world.call("_resolve_dialogue_choice", "learn_skill_spellweaver_quick_incantation")
	if not player.call("has_skill", "spellweaver_quick_incantation") or int(player.get("skill_points")) != 0:
		_fail(world, "Training should consume one point and activate the learned skill.")
		return
	if int(player.call("_spell_cast_cost", 0)) != 11:
		_fail(world, "Spellweaver's Quick Incantation should reduce Heartfire Bolt's cast cost.")
		return
	if not player.call("grant_catalog_item", "emberglass_staff", 1, false) or not player.call("equip_weapon", "emberglass_staff", false):
		_fail(world, "Class-appropriate staff should be grantable and equippable.")
		return
	if str(player.get("equipped_weapon_id")) != "emberglass_staff" or int(player.get("weapon_bonus")) != 1:
		_fail(world, "Equipping the Spellweaver staff should update the weapon bonus.")
		return
	if not player.call("equip_armor", "starless_archivist_coat") or int(player.get("armor_defense")) != 2:
		_fail(world, "Armor equipment should update defense and remain usable with the new discipline.")
		return
	print("GROWTH 1/3 PASS: Chapter I gate, class choice, skill point/effect, and class gear.")

	# Four of seven regional testimonies should open Crownscar and Oathkeeper once.
	for testimony_id in ["greyfen_silt_cathedral", "cinderwatch_underfurnace", "blackpine_root_hollow"]:
		flags.append("regional_testimony_shared_" + testimony_id)
	world.call("_refresh_crownscar_gate")
	if bool(world.get("crownscar_unlocked")):
		_fail(world, "Crownscar must remain sealed below four testimonies.")
		return
	flags.append("regional_testimony_shared_highcrown_starless_vault")
	world.call("_refresh_crownscar_gate")
	if not bool(world.get("crownscar_unlocked")) or not player.call("get_available_classes").has("Oathkeeper"):
		_fail(world, "The fourth testimony should open Crownscar and unlock Oathkeeper.")
		return
	print("GROWTH 2/3 PASS: fourth regional testimony opens Crownscar and Oathkeeper.")

	# Tavin's route story is the natural existing mobility-art reward milestone.
	var expansion := world.get_node("V40OpenWorldExpansion")
	flags.append("tavin_arc_started")
	flags.append("tavin_route_confirmed")
	flags.append("tavin_watermark_read")
	var response := str(expansion.call("handle_npc_interaction", "Tavin"))
	if not flags.has("tavin_arc_complete") or response.is_empty():
		_fail(world, "Tavin's revealed docket should complete the route story. response=%s quest=%d flags=%s" % [response, int(world.get("quest_stage")), str(flags)])
		return
	if not player.call("get_unlocked_spell_names").has("Ashen Step"):
		_fail(world, "Completing Tavin's route story should unlock Ashen Step.")
		return
	if not flags.has("spell_unlocked_ashen_step"):
		_fail(world, "Ashen Step unlock should be recorded in the character's world flags.")
		return
	print("GROWTH 3/3 PASS: Tavin's route resolution unlocks Ashen Step.")

	_cleanup()
	world.queue_free()
	await process_frame
	print("PROGRESSION_GROWTH_V142_PASS: class, skill, equipment, regional gate, and beyond-prologue spell reward.")
	quit(0)

func _fail(world: Node, reason: String) -> void:
	_cleanup()
	world.queue_free()
	printerr("PROGRESSION_GROWTH_V142_FAIL: " + reason)
	quit(1)

func _cleanup() -> void:
	for path in [TEST_PREFIX + "1.cfg", TEST_PREFIX + "2.cfg", TEST_PREFIX + "3.cfg", TEST_PREFIX + "4.cfg", TEST_PREFIX + "5.cfg", TEST_PREFIX + "6.cfg", TEST_PREFIX + "7.cfg", TEST_PREFIX + "8.cfg", TEST_STATE, TEST_RECOVERY]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
