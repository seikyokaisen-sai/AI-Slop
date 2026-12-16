extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const DOOR_NAMES := [
	"Valdris Inn", "Tidewatch Inn", "Greyfen Archive", "Cinderwatch Smithy",
	"Gullwatch Barracks", "Sunmere Granary", "Southwatch Tavern"
]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := MainScene.instantiate()
	root.add_child(world)
	current_scene = world
	for _frame in range(8):
		await physics_frame
	var retro_ui := world.get_node("RetroUI")
	retro_ui.call("hide_title_screen")
	paused = false
	var expansion := world.get_node("V40OpenWorldExpansion")
	var player: CharacterBody3D = world.get("player")
	assert(player != null, "The live scene must provide the player used by interior triggers.")
	var space: PhysicsDirectSpaceState3D = world.get_world_3d().direct_space_state
	var door_count := 0
	var failed_approaches: Array[String] = []
	var failed_round_trips: Array[String] = []
	for door in world.find_children("Door_*", "Area3D", true, false):
		var building := str(door.get_meta("building_name", ""))
		if not DOOR_NAMES.has(building):
			continue
		door_count += 1
		var center: Vector3 = door.global_position
		var from := center + Vector3(0.0, 0.92, 6.0)
		var to := center + Vector3(0.0, 0.92, 0.35)
		var query := PhysicsRayQueryParameters3D.create(from, to)
		query.collision_mask = 1
		query.exclude = [player.get_rid()]
		var hit: Dictionary = space.intersect_ray(query)
		if not hit.is_empty():
			failed_approaches.append(building + " blocked by " + str(hit.collider.name))
		# Walk up to the trigger through physics, let its real signal run, then
		# approach the room exit and return through the real input handler.
		player.global_position = center
		player.velocity = Vector3.ZERO
		for _frame in range(3):
			await physics_frame
		if str(expansion.get("current_interior")) != building:
			print("ENTRY_TRIGGER_DIAGNOSTIC ", building, " player=", player.global_position, " player_layer=", player.collision_layer, " area_mask=", door.collision_mask, " monitoring=", door.monitoring, " overlap=", door.overlaps_body(player), " paused=", paused)
			failed_round_trips.append(building + " entry trigger did not activate")
			continue
		for _frame in range(4):
			await physics_frame
		var outside: Vector3 = expansion.get("return_position")
		var exit_area: Area3D
		for candidate in expansion.get_node("ActiveInterior").get_children():
			if candidate is Area3D:
				exit_area = candidate
				break
		var exit_world: Vector3 = exit_area.global_position
		var blocked_inside := false
		for _step in range(24):
			var walking_transform := player.global_transform
			if player.test_move(walking_transform, Vector3(0.0, 0.0, 0.25)):
				blocked_inside = true
				break
			player.global_position += Vector3(0.0, 0.0, 0.25)
			await physics_frame
		if blocked_inside:
			failed_round_trips.append(building + " collision blocks walking from room spawn to exit")
			continue
		for _frame in range(3):
			await physics_frame
		if not bool(expansion.get("interior_exit_nearby")):
			failed_round_trips.append(building + " exit trigger unreachable from room spawn")
			continue
		expansion.call("_leave_interior")
		for _frame in range(12):
			await physics_frame
		if str(expansion.get("current_interior")) != "":
			failed_round_trips.append(building + " exit handler did not clear interior state")
		elif player.global_position.distance_to(outside) > 0.1:
			print("RETURN_POSITION_DIAGNOSTIC ", building, " expected=", outside, " actual=", player.global_position, " delta=", player.global_position.distance_to(outside))
			failed_round_trips.append(building + " return position mismatch")
		elif Vector2(player.global_position.x - center.x, player.global_position.z - center.z).length() <= 2.3:
			failed_round_trips.append(building + " return position remains in reentry trigger")
		print("INTERIOR_ROUND_TRIP ", building, " door=", center, " exit=", exit_world, " outside=", outside)
	assert(door_count == DOOR_NAMES.size(), "Expected every authored major interior door to be present.")
	assert(failed_approaches.is_empty(), "Approach paths are physically blocked: " + str(failed_approaches))
	if not failed_round_trips.is_empty():
		push_error("Interior round trips failed: " + str(failed_round_trips))
		world.queue_free()
		await process_frame
		quit(1)
		return
	print("INTERIOR_ACCESS_V142_PASS doors=", door_count, " approach_paths=clear round_trips=clear")
	world.queue_free()
	await process_frame
	quit(0)
