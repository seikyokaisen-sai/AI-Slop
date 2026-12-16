extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world: Node3D = load("res://work/qa_ground_recovery_stub.gd").new()
	root.add_child(world)
	current_scene = world
	var expansion: Node = load("res://work/qa_ground_recovery_expansion.gd").new()
	expansion.name = "V40OpenWorldExpansion"
	world.add_child(expansion)
	var player: CharacterBody3D = load("res://scripts/player.gd").new()
	world.add_child(player)

	world.recovering_sublevel = true
	player.global_position = Vector3(12.0, -24.0, 8.0)
	player.velocity = Vector3(0.0, -4.0, 0.0)
	player.call("_recover_if_below_world")
	assert(is_equal_approx(player.global_position.y, -24.0), "Authored sublevel position must not be snapped to outdoor terrain.")
	assert(world.update_hud_calls == 0, "Skipping sublevel recovery must not trigger recovery HUD updates.")

	world.recovering_sublevel = false
	player.global_position = Vector3(12.0, 1.5, 8.0)
	player.velocity = Vector3(0.0, -6.0, 0.0)
	player.call("_recover_if_below_world")
	assert(is_equal_approx(player.global_position.y, 3.035), "Outdoor recovery should place capsule base just above sampled terrain.")
	assert(player.velocity == Vector3.ZERO, "Recovery should clear downward velocity.")
	assert(world.update_hud_calls == 1, "Successful recovery should refresh the HUD.")
	assert(world.message_calls == 0, "Non-edge recovery should not emit a broken-road message.")

	player.set("ground_recovery_cooldown", 0.0)
	expansion.current_interior = "Tidewatch Inn"
	player.global_position.y = -12.0
	player.call("_recover_if_below_world")
	assert(is_equal_approx(player.global_position.y, -12.0), "Interior traversal must not use outdoor height recovery.")
	player.set("ground_recovery_cooldown", 0.0)
	expansion.current_interior = ""
	world.final_arena_active = true
	player.global_position.y = -12.0
	player.call("_recover_if_below_world")
	assert(is_equal_approx(player.global_position.y, -12.0), "Final arena must not use outdoor height recovery.")

	player.set("ground_recovery_cooldown", 0.0)
	world.final_arena_active = false
	world.edge_factor = 2.0
	player.global_position = Vector3(55.0, 0.0, 55.0)
	player.velocity = Vector3(0.0, -12.0, 0.0)
	player.call("_recover_if_below_world")
	assert(player.global_position.distance_to(Vector3(0.0, 3.035, 15.0)) < 0.001, "Off-island recovery should return to the authored Valdris spawn.")
	assert(world.message_calls == 1, "Off-island recovery should announce the broken-road return.")

	print("PASS: sublevel, outdoor recovery, interior, finale, edge spawn, velocity, and HUD/message cases.")
	quit(0)
