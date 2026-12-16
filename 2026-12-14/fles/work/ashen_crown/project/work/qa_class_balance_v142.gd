extends SceneTree

const MAIN := preload("res://scenes/main.tscn")
const TEST_SAVE := "user://qa_v142_class_balance.cfg"

const CLASS_CASES := [
	{"name":"Vanguard", "weapon":"millwarden_blade", "type":"sword", "bonus":1, "light":4, "heavy":7, "light_cost":6.0, "heavy_cost":22.0, "spell_cost":16, "guard":0.30},
	{"name":"Spellweaver", "weapon":"emberglass_staff", "type":"staff", "bonus":1, "light":3, "heavy":6, "light_cost":8.0, "heavy_cost":28.0, "spell_cost":14, "guard":0.30},
	{"name":"Wayfarer", "weapon":"gullwing_bow", "type":"bow", "bonus":2, "light":4, "heavy":7, "light_cost":8.0, "heavy_cost":28.0, "spell_cost":16, "guard":0.30, "bow_light":6, "bow_heavy":7},
	{"name":"Oathkeeper", "weapon":"watchkeepers_spear", "type":"spear", "bonus":2, "light":4, "heavy":7, "light_cost":8.0, "heavy_cost":28.0, "spell_cost":16, "guard":0.24},
	{"name":"Rune Knight", "weapon":"deepbell_hammer", "type":"mace", "bonus":3, "light":5, "heavy":8, "light_cost":8.0, "heavy_cost":22.0, "spell_cost":16, "guard":0.30},
	{"name":"Veil Dancer", "weapon":"mothglass_twinblade", "type":"dagger", "bonus":2, "light":4, "heavy":7, "light_cost":8.0, "heavy_cost":28.0, "spell_cost":16, "guard":0.30}
]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := MAIN.instantiate()
	world.set("recovery_save_path", TEST_SAVE)
	root.add_child(world)
	current_scene = world
	for _frame in range(5):
		await process_frame
	var player := world.get("player") as CharacterBody3D
	player.set_physics_process(false)
	var flags: Array = world.get("world_flags")
	for class_case in CLASS_CASES:
		var class_name_value := str(class_case["name"])
		if class_name_value != "Vanguard":
			flags.append("class_unlocked_" + class_name_value.to_snake_case())
	for class_case in CLASS_CASES:
		var class_name_value := str(class_case["name"])
		player.call("select_archetype", class_name_value, false)
		assert(str(player.get("archetype")) == class_name_value, class_name_value + " should be selectable after its unlock.")
		assert(bool(player.call("equip_weapon", str(class_case["weapon"]), false)), class_name_value + " should equip its authored class weapon.")
		assert(str(player.get("equipped_weapon_type")) == str(class_case["type"]), class_name_value + " should retain its intended weapon type.")
		assert(int(player.get("weapon_bonus")) == int(class_case["bonus"]), class_name_value + " should apply its catalog weapon bonus.")
		assert(int(player.call("_calculate_melee_hit_damage", false, 1)) == int(class_case["light"]), class_name_value + " light-combo opener damage should match the class/weapon profile.")
		assert(int(player.call("_calculate_melee_hit_damage", true, 3)) == int(class_case["heavy"]), class_name_value + " heavy damage should match the class/weapon profile.")
		assert(is_equal_approx(float(player.call("_light_attack_stamina_cost")), float(class_case["light_cost"])), class_name_value + " light stamina cost should match the profile.")
		assert(is_equal_approx(float(player.call("_heavy_attack_stamina_cost")), float(class_case["heavy_cost"])), class_name_value + " heavy stamina cost should match the profile.")
		assert(int(player.call("_spell_cast_cost", 0)) == int(class_case["spell_cost"]), class_name_value + " should preserve its Aether cost profile.")
		assert(is_equal_approx(float(player.call("_guard_multiplier")), float(class_case["guard"])), class_name_value + " should preserve its guard profile.")
		if class_case.has("bow_light"):
			assert(int(player.call("_calculate_bow_hit_damage", false)) == int(class_case["bow_light"]), "Wayfarer bow light shot should receive its class damage bonus.")
			assert(int(player.call("_calculate_bow_hit_damage", true)) == int(class_case["bow_heavy"]), "Wayfarer bow heavy shot should receive its class damage bonus.")
		print("CLASS_PROFILE_PASS ", class_name_value, " light/heavy=", class_case["light"], "/", class_case["heavy"], " stamina=", class_case["light_cost"], "/", class_case["heavy_cost"], " bolt_cost=", class_case["spell_cost"])
	# Spellweaver's identity bonus must alter actual spell damage, not only the catalog math.
	var target := Area3D.new()
	target.name = "ClassBalanceSpellTarget"
	target.add_to_group("hostiles")
	target.set_meta("hostile", true)
	target.set_meta("health", 100)
	target.set_meta("defeated", false)
	world.add_child(target)
	player.call("select_archetype", "Vanguard", false)
	player.call("_damage_hostile", target, 4, true, true)
	var non_caster_spell_damage := 100 - int(target.get_meta("health"))
	target.set_meta("health", 100)
	player.call("select_archetype", "Spellweaver", false)
	player.call("_damage_hostile", target, 4, true, true)
	var caster_spell_damage := 100 - int(target.get_meta("health"))
	assert(non_caster_spell_damage == 4 and caster_spell_damage == 5, "Spellweaver's passive should add one damage on the real spell-hit damage path.")
	target.remove_from_group("hostiles")
	target.queue_free()
	world.queue_free()
	await process_frame
	if FileAccess.file_exists(TEST_SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	print("CLASS_BALANCE_V142_PASS: six class profiles, class weapons, real spell damage, costs and guard")
	quit(0)
