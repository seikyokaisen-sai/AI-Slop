extends SceneTree

func _initialize() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	var world_script := load("res://work/qa_world_stub.gd")
	var world: Node = world_script.new()
	root.add_child(world)
	current_scene = world
	world.set("world_flags", ["skill_learned_vanguard_follow_through"])
	var player_script := load("res://scripts/player.gd")
	var player: Variant = player_script.new()
	world.add_child(player)
	player.archetype = "Vanguard"
	player.equipped_weapon_type = "sword"
	player.weapon_bonus = 0
	player.health = 100
	var third_light: int = int(player.call("_calculate_melee_hit_damage", false, 3))
	var heavy: int = int(player.call("_calculate_melee_hit_damage", true, 3))
	assert(third_light == 6, "Vanguard third light should retain affinity/class + follow-through bonus: got %s" % third_light)
	assert(heavy == 6, "Vanguard heavy should not get Follow Through; base + affinity + Vanguard bonus expected 6, got %s" % heavy)
	print("PASS: Follow Through applies to third light only (third light=%d, heavy=%d)." % [third_light, heavy])
	quit(0)
