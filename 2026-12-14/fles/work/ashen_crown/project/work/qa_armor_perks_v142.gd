extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const TEST_SAVE := "user://qa_v142_armor_perks.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := MainScene.instantiate()
	world.set("recovery_save_path", TEST_SAVE)
	root.add_child(world)
	current_scene = world
	for _frame in range(5):
		await process_frame
	world.get_node("RetroUI").call("hide_title_screen")
	world.set("opening_cinematic_running", false)
	var player := world.get("player") as CharacterBody3D
	player.set_physics_process(false)
	player.global_position = Vector3(0.0, float(world.call("_terrain_height", 0.0, 15.0)) + 0.08, 15.0)
	player.set("invulnerability_timer", 0.0)
	player.set("guarding", false)

	# Ashguard's temporary rested protection reduces one hit, then is consumed.
	player.set("equipped_armor_id", "ashguard_mantle")
	player.set("ashguard_rest_ready", false)
	player.call("mark_safe_recovery_completed")
	player.set("health", 100)
	player.call("take_damage", 20)
	assert(int(player.get("health")) == 87, "Ashguard should reduce its first post-rest hit by 35%.")
	player.set("invulnerability_timer", 0.0)
	player.call("take_damage", 20)
	assert(int(player.get("health")) == 67, "Ashguard protection must be consumed by the first hit only.")
	print("ARMOR 1/6 PASS Ashguard rested hit reduction")

	# Reedweaver grants +1 Aether per normal recovery tick only in water regions.
	player.global_position = Vector3(-100.0, float(world.call("_terrain_height", -100.0, 0.0)) + 0.08, 0.0)
	player.set("mana", 0)
	player.set("mana_regen_timer", 0.0)
	player.set("equipped_armor_id", "traveler_coat")
	player.call("_physics_process", 1.0)
	var dry_recovery := int(player.get("mana"))
	player.set("mana", 0)
	player.set("mana_regen_timer", 0.0)
	player.set("equipped_armor_id", "reedweaver_mantle")
	player.call("_physics_process", 1.0)
	assert(dry_recovery == 2 and int(player.get("mana")) == 3, "Reedweaver should add one Aether to the normal tick in Greyfen water country.")
	print("ARMOR 2/6 PASS Reedweaver Aether recovery near water")

	var foe := Area3D.new()
	foe.name = "ArmorPerkTarget"
	foe.add_to_group("hostiles")
	foe.set_meta("hostile", true)
	foe.set_meta("health", 100)
	foe.set_meta("defeated", false)
	foe.position = player.global_position + Vector3(0.0, 0.0, -2.0)
	world.add_child(foe)
	var foe_id := foe.get_instance_id()

	# Oath-Forged uses a deterministic heavy-hit interrupt and recovery beat.
	player.set("equipped_armor_id", "oath_forged_brigandine")
	foe.set_meta("attack_winding_up", true)
	world.enemy_windup_timers[foe_id] = 0.4
	world.enemy_attack_timers[foe_id] = 0.0
	player.call("_apply_heavy_armor_stagger", foe)
	assert(not bool(foe.get_meta("attack_winding_up")) and is_zero_approx(float(world.enemy_windup_timers[foe_id])), "Oath-Forged heavy stagger should interrupt the current wind-up.")
	assert(float(world.enemy_attack_timers[foe_id]) >= 0.7, "Oath-Forged should grant a readable normal-enemy recovery beat.")
	print("ARMOR 3/6 PASS Oath-Forged heavy stagger")

	# Salt Mother's Scale increases melee displacement and strengthens interrupts.
	player.global_position = Vector3(0.0, float(world.call("_terrain_height", 0.0, 15.0)) + 0.08, 15.0)
	player.global_rotation.y = 0.0
	foe.global_position = player.global_position + Vector3(0.0, 0.0, -2.0)
	foe.set_meta("health", 100)
	foe.set_meta("defeated", false)
	player.set("equipped_armor_id", "saltmothers_scale")
	var before_push := foe.global_position
	player.call("_damage_hostile", foe, 3)
	var scaled_push := before_push.distance_to(foe.global_position)
	assert(scaled_push >= 0.44, "Salt Mother's Scale should strengthen the standard hit displacement.")
	foe.set_meta("attack_winding_up", true)
	world.enemy_windup_timers[foe_id] = 0.4
	player.call("_interrupt_target", foe, 0.95)
	assert(not bool(foe.get_meta("attack_winding_up")) and float(world.enemy_attack_timers[foe_id]) >= 0.95, "Salt Mother's Scale interrupt should keep the attacker staggered longer.")
	print("ARMOR 4/6 PASS Salt Mother's Scale knockback and interruption")

	# Saltglass arms one discount on leaving a settlement and consumes it on cast.
	player.set("equipped_armor_id", "saltglass_wayfarer_wrap")
	player.global_position = Vector3(42.0, 0.08, 15.0)
	assert(bool(player.call("_is_near_settlement")), "Settlement radius should include its exact 42-unit boundary.")
	player.global_position = Vector3(42.01, 0.08, 15.0)
	assert(not bool(player.call("_is_near_settlement")), "Settlement radius should exclude positions beyond 42 units.")
	player.global_position = Vector3(0.0, 0.08, 15.0)
	player.set("settlement_context_initialized", false)
	player.set("saltglass_departure_ready", false)
	player.call("_update_settlement_departure_state")
	player.global_position = Vector3(0.0, 0.08, 80.0)
	player.call("_update_settlement_departure_state")
	assert(bool(player.get("saltglass_departure_ready")), "Leaving Valdris should arm the Saltglass discount.")
	var discounted_spell_cost := int(player.call("_spell_cast_cost", 0))
	player.set("saltglass_departure_ready", false)
	var normal_spell_cost := int(player.call("_spell_cast_cost", 0))
	assert(normal_spell_cost - discounted_spell_cost == 4, "Saltglass should reduce the first post-departure spell by four Aether.")
	player.set("saltglass_departure_ready", true)
	player.call("_consume_saltglass_departure")
	assert(not bool(player.get("saltglass_departure_ready")), "Saltglass discount should be consumed once.")
	print("ARMOR 5/6 PASS Saltglass first-spell departure discount")

	# Vaelor's Shard Mantle converts a bounded share of spell damage into ward.
	player.set("equipped_armor_id", "vaelors_shard_mantle")
	player.set("health_ward", 0)
	player.call("_store_spell_damage_as_ward", 8)
	assert(int(player.get("health_ward")) == 2 and float(player.get("health_ward_timer")) == 4.0, "Eight spell damage should store two ward points for four seconds.")
	player.set("health_ward", 11)
	player.call("_store_spell_damage_as_ward", 40)
	assert(int(player.get("health_ward")) == 12, "Stored ward should have a strict 12-point cap.")
	player.set("health", 100)
	player.set("invulnerability_timer", 0.0)
	player.set("health_ward", 2)
	player.call("take_damage", 2)
	assert(int(player.get("health")) == 100 and int(player.get("health_ward")) == 0, "Stored ward should absorb incoming damage before health.")
	print("ARMOR 6/6 PASS Vaelor's Shard Mantle spell ward")

	foe.remove_from_group("hostiles")
	foe.queue_free()
	world.queue_free()
	await process_frame
	if FileAccess.file_exists(TEST_SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	print("ARMOR_PERKS_V142_PASS all six effects")
	quit(0)
